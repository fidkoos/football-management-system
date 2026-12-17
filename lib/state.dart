import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'data.dart';
import 'models.dart';

const formations = <String, List<int>>{
  '4-3-3': [4, 3, 3],
  '4-4-2': [4, 4, 2],
  '3-5-2': [3, 5, 2],
  '5-3-2': [5, 3, 2],
};

const playStyles = ['Attack', 'Balanced', 'Defend'];

const posOrder = [Position.gk, Position.def, Position.mid, Position.fwd];

const _minByPos = {
  Position.gk: 2,
  Position.def: 5,
  Position.mid: 5,
  Position.fwd: 3,
};

// Best lineup of a squad for a formation, grouped by position
Map<Position, List<Player>> bestLineup(List<Player> squad, String formation, {double Function(Player)? score}) {
  final f = formations[formation]!;
  final need = {Position.gk: 1, Position.def: f[0], Position.mid: f[1], Position.fwd: f[2]};
  double sc(Player p) => score != null ? score(p) : p.rating.toDouble();
  final out = {for (final pos in Position.values) pos: <Player>[]};
  final used = <Player>{};
  for (final pos in Position.values) {
    final list = squad.where((p) => p.position == pos).toList()..sort((a, b) => sc(b).compareTo(sc(a)));
    for (final p in list.take(need[pos]!)) {
      out[pos]!.add(p);
      used.add(p);
    }
  }
  final rest = squad.where((p) => !used.contains(p)).toList()..sort((a, b) => sc(b).compareTo(sc(a)));
  for (final pos in Position.values) {
    while (out[pos]!.length < need[pos]! && rest.isNotEmpty) {
      out[pos]!.add(rest.removeAt(0));
    }
  }
  return out;
}

class MatchReport {
  final Fixture fixture;
  final List<MatchEvent> events;
  MatchReport(this.fixture, this.events);
}

class ClubState extends ChangeNotifier {
  String clubName = clubNameDefault; // the club this player manages
  bool clubChosen = true; // false for a brand-new player who has not picked a club yet
  double budget = 400.0;
  String formation = '4-3-3';
  int style = 1;

  final Random _rng = Random();
  Map<String, List<Player>> squads = buildSquads();
  final List<Fixture> fixtures = [];
  final List<List<(String, String)>> _others = [];
  final Map<String, StandingRow> _table = {};
  List<Player> lineup = [];

  // ----- cloud sync (Firestore) -----
  String? _uid;
  String? _email;
  bool _loading = false; // true while the saved game is being loaded
  bool _canSave = true; // false if loading failed, so we never overwrite a real save
  Timer? _saveTimer;
  String syncStatus = '';

  bool get ready => !_loading;

  ClubState() {
    _init();
  }

  void _init() {
    squads = buildSquads();
    budget = 400.0;
    formation = '4-3-3';
    style = 1;
    fixtures.clear();
    _others.clear();
    _table.clear();
    for (final c in clubInfos) {
      _table[c.name] = StandingRow(c.name);
    }
    _buildSchedule();
    autoPick(notify: false);
    for (int i = 0; i < 3; i++) {
      _playRound(i);
    }
  }

  // Start a new season with another club.
  void selectClub(String name) {
    if (!clubInfos.any((c) => c.name == name)) return;
    clubName = name;
    clubChosen = true;
    _init();
    notifyListeners();
  }

  // ---------- Schedule (38 matchdays, everyone plays everyone home & away) ----------
  void _buildSchedule() {
    final teams = clubInfos.map((c) => c.name).toList();
    final n = teams.length;
    var arr = [...teams];
    final first = <List<(String, String)>>[];
    for (int r = 0; r < n - 1; r++) {
      final round = <(String, String)>[];
      for (int i = 0; i < n ~/ 2; i++) {
        final a = arr[i];
        final b = arr[n - 1 - i];
        round.add(((r + i) % 2 == 0) ? (a, b) : (b, a));
      }
      first.add(round);
      arr = [arr[0], arr.last, ...arr.sublist(1, n - 1)];
    }
    final all = <List<(String, String)>>[
      ...first,
      ...first.map((rd) => [for (final m in rd) (m.$2, m.$1)]),
    ];
    for (int r = 0; r < all.length; r++) {
      final others = <(String, String)>[];
      for (final m in all[r]) {
        if (m.$1 == clubName) {
          fixtures.add(Fixture(matchday: r + 1, opponent: m.$2, home: true));
        } else if (m.$2 == clubName) {
          fixtures.add(Fixture(matchday: r + 1, opponent: m.$1, home: false));
        } else {
          others.add(m);
        }
      }
      _others.add(others);
    }
  }

  // ====================== Firestore: load / save ======================
  // Called by the provider whenever the signed-in user changes.
  void attachUser(String? uid, String? email) {
    if (uid == _uid) return;
    _uid = uid;
    if (uid != null) _loading = true; // block saving until the cloud copy is loaded
    Future.microtask(() => _switchUser(uid, email));
  }

  Future<void> _switchUser(String? uid, String? email) async {
    _saveTimer?.cancel();
    _email = email;
    _canSave = true;
    clubName = clubNameDefault;
    clubChosen = true;
    _init(); // fresh defaults first
    if (uid == null) {
      _loading = false;
      syncStatus = '';
      super.notifyListeners();
      return;
    }
    try {
      final snap = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (_uid != uid) return; // the user changed while we were loading
      final data = snap.data();
      if (data != null) {
        final saved = data['club'];
        // Old saves without a club field keep the original default club.
        if (saved is String && clubInfos.any((c) => c.name == saved)) clubName = saved;
        clubChosen = true;
        _init();
        _applySaved(data);
        syncStatus = 'Progress loaded ☁️';
        _loading = false;
        await _saveNow(); // keeps the document up to date
      } else {
        clubChosen = false; // new player: must choose a club first (saved after choosing)
        syncStatus = '';
        _loading = false;
      }
    } catch (e) {
      debugPrint('Firestore load failed: $e');
      _loading = false;
      _canSave = false;
      syncStatus = 'Cloud unavailable – progress not saved';
    }
    super.notifyListeners();
  }

  Map<String, dynamic> _encode() => {
        'club': clubName,
        'budget': budget,
        'formation': formation,
        'style': style,
        'players': {
          for (final e in squads.entries)
            for (final p in e.value)
              '${p.id}': {
                'c': e.key,
                'r': p.rating,
                'f': double.parse(p.fitness.toStringAsFixed(3)),
                'g': p.goals,
                'a': p.assists,
              },
        },
        'lineup': lineup.map((p) => p.id).toList(),
        'fixtures': [
          for (final f in fixtures) {'p': f.played, 'gf': f.gf, 'ga': f.ga},
        ],
        'table': [
          for (final r in _table.values)
            {'t': r.team, 'p': r.p, 'w': r.w, 'd': r.d, 'l': r.l, 'gf': r.gf, 'ga': r.ga},
        ],
      };

  void _applySaved(Map<String, dynamic> d) {
    final byId = <int, Player>{
      for (final l in squads.values)
        for (final p in l) p.id: p,
    };
    final saved = (d['players'] as Map?) ?? const {};
    final next = <String, List<Player>>{for (final c in squads.keys) c: <Player>[]};
    for (final p in byId.values) {
      final m = saved['${p.id}'];
      if (m is Map) {
        p.rating = (m['r'] as num).toInt();
        p.fitness = (m['f'] as num).toDouble();
        p.goals = (m['g'] as num).toInt();
        p.assists = (m['a'] as num).toInt();
        final c = m['c'] as String;
        if (next.containsKey(c)) p.club = c;
      }
      p.starter = false;
      next[p.club]!.add(p);
    }
    squads = next;

    budget = (d['budget'] as num).toDouble();
    final f = d['formation'];
    formation = (f is String && formations.containsKey(f)) ? f : '4-3-3';
    style = (d['style'] as num).toInt().clamp(0, 2).toInt();

    final fx = (d['fixtures'] as List?) ?? const [];
    for (int i = 0; i < fx.length && i < fixtures.length; i++) {
      final m = fx[i] as Map;
      fixtures[i].played = m['p'] == true;
      fixtures[i].gf = (m['gf'] as num).toInt();
      fixtures[i].ga = (m['ga'] as num).toInt();
    }

    final tb = (d['table'] as List?) ?? const [];
    for (final raw in tb) {
      final m = raw as Map;
      final r = _table[m['t']];
      if (r == null) continue;
      r.p = (m['p'] as num).toInt();
      r.w = (m['w'] as num).toInt();
      r.d = (m['d'] as num).toInt();
      r.l = (m['l'] as num).toInt();
      r.gf = (m['gf'] as num).toInt();
      r.ga = (m['ga'] as num).toInt();
    }

    final ids = ((d['lineup'] as List?) ?? const []).map((e) => (e as num).toInt()).toList();
    final mine = {for (final p in players) p.id: p};
    final xi = [for (final id in ids) if (mine.containsKey(id)) mine[id]!];
    if (xi.length == 11) {
      lineup = xi;
      for (final p in xi) {
        p.starter = true;
      }
    } else {
      autoPick(notify: false);
    }
  }

  void _scheduleSave() {
    if (_uid == null || _loading || !_canSave || !clubChosen) return;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 1500), _saveNow);
  }

  Future<void> _saveNow() async {
    final uid = _uid;
    if (uid == null || !_canSave || !clubChosen) return;
    syncStatus = 'Saving…';
    super.notifyListeners();
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'email': _email,
        'updatedAt': FieldValue.serverTimestamp(),
        ..._encode(),
      });
      syncStatus = 'Saved to cloud ☁️';
    } catch (e) {
      debugPrint('Firestore save failed: $e');
      syncStatus = 'Cloud save failed';
    }
    super.notifyListeners();
  }

  // Save right now (call before logging out).
  Future<void> flush() async {
    _saveTimer?.cancel();
    if (_uid != null && !_loading) await _saveNow();
  }

  // Every change to the game also schedules a save.
  @override
  void notifyListeners() {
    super.notifyListeners();
    _scheduleSave();
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    super.dispose();
  }

  // ---------- Getters ----------
  List<Player> get players => squads[clubName]!;
  List<Player> squadOf(String club) => squads[club]!;
  List<Player> get bench => players.where((p) => !p.starter).toList();

  Player starOf(String club) {
    final list = club == clubName ? lineup : squads[club]!;
    return list.reduce((a, b) => a.rating >= b.rating ? a : b);
  }

  List<Position> get slotRoles {
    final f = formations[formation]!;
    return [
      Position.gk,
      ...List.filled(f[0], Position.def),
      ...List.filled(f[1], Position.mid),
      ...List.filled(f[2], Position.fwd),
    ];
  }

  List<Player> get market => [
        for (final e in squads.entries)
          if (e.key != clubName) ...e.value,
      ];

  Fixture? get nextFixture {
    for (final f in fixtures) {
      if (!f.played) return f;
    }
    return null;
  }

  List<StandingRow> get table {
    final rows = _table.values.toList();
    rows.sort((a, b) {
      final c = b.points.compareTo(a.points);
      if (c != 0) return c;
      final g = b.gd.compareTo(a.gd);
      if (g != 0) return g;
      return b.gf.compareTo(a.gf);
    });
    return rows;
  }

  int positionOf(String club) => table.indexWhere((r) => r.team == club) + 1;
  int get tablePosition => positionOf(clubName);
  StandingRow rowOf(String club) => _table[club]!;

  double effRating(int slot) {
    final p = lineup[slot];
    final role = slotRoles[slot];
    return p.position == role ? p.rating.toDouble() : p.rating - 8.0;
  }

  double get teamRating {
    if (lineup.isEmpty) return 0;
    double s = 0;
    for (int i = 0; i < lineup.length; i++) {
      s += effRating(i);
    }
    return s / lineup.length;
  }

  double strengthOf(String club) {
    if (club == clubName) return teamRating;
    final rows = bestLineup(squads[club]!, '4-3-3');
    final xi = rows.values.expand((l) => l).toList();
    if (xi.isEmpty) return 70;
    return xi.map((p) => p.rating).reduce((a, b) => a + b) / xi.length;
  }

  List<Player> get topScorers {
    final list = [...players]..sort((a, b) => b.goals.compareTo(a.goals));
    return list.take(3).toList();
  }

  List<Player> byPosition(Position pos) => players.where((p) => p.position == pos).toList();

  List<int> get cumulativePoints {
    int total = 0;
    final out = <int>[0];
    for (final f in fixtures.where((f) => f.played)) {
      total += f.points;
      out.add(total);
    }
    return out;
  }

  // ---------- Lineup ----------
  void setFormation(String f) {
    formation = f;
    autoPick();
  }

  void setStyle(int i) {
    style = i;
    notifyListeners();
  }

  void autoPick({bool notify = true}) {
    final rows = bestLineup(players, formation, score: (p) => p.rating * (0.85 + 0.15 * p.fitness));
    lineup = [
      ...rows[Position.gk]!,
      ...rows[Position.def]!,
      ...rows[Position.mid]!,
      ...rows[Position.fwd]!,
    ];
    for (final p in players) {
      p.starter = false;
    }
    for (final p in lineup) {
      p.starter = true;
    }
    if (notify) notifyListeners();
  }

  void substitute(int slot, Player incoming) {
    final out = lineup[slot];
    lineup[slot] = incoming;
    out.starter = false;
    incoming.starter = true;
    notifyListeners();
  }

  // ---------- Training & transfers ----------
  void train(Player p) {
    if (budget < 0.5 || p.fitness < 0.3) return;
    budget -= 0.5;
    p.fitness = (p.fitness - 0.15).clamp(0.0, 1.0).toDouble();
    if (_rng.nextDouble() < 0.6 && p.rating < 99) p.rating += 1;
    notifyListeners();
  }

  void rest(Player p) {
    p.fitness = (p.fitness + 0.25).clamp(0.0, 1.0).toDouble();
    notifyListeners();
  }

  // Returns null on success, or an error message
  String? buy(Player p) {
    if (players.length >= 28) return 'Your squad is full (max 28 players).';
    if (budget < p.value) return 'Not enough budget for this transfer.';
    final from = squads[p.club]!;
    if (from.length <= 14) return '${p.club} cannot sell any more players.';
    budget -= p.value;
    from.remove(p);
    p.club = clubName;
    p.starter = false;
    players.add(p);
    notifyListeners();
    return null;
  }

  String? sell(Player p) {
    final min = _minByPos[p.position]!;
    if (byPosition(p.position).length <= min) {
      return 'You must keep at least $min ${p.position.label.toLowerCase()}s.';
    }
    if (p.starter) {
      final slot = lineup.indexOf(p);
      final b = bench;
      b.sort((x, y) => y.rating.compareTo(x.rating));
      final repl = b.firstWhere((x) => x.position == p.position, orElse: () => b.first);
      lineup[slot] = repl;
      repl.starter = true;
    }
    budget += p.value * 0.9;
    players.remove(p);
    p.starter = false;
    final others = squads.keys.where((c) => c != clubName).toList();
    final target = others[_rng.nextInt(others.length)];
    p.club = target;
    squads[target]!.add(p);
    notifyListeners();
    return null;
  }

  // ---------- Matches ----------
  int _poisson(double lambda) {
    final l = exp(-lambda);
    int k = 0;
    double p = 1;
    do {
      k++;
      p *= _rng.nextDouble();
    } while (p > l);
    return k - 1;
  }

  List<MatchEvent> _buildEvents(Fixture f, List<Player> xi) {
    final ev = <MatchEvent>[
      const MatchEvent(0, 'Kick-off! 🔔', EventType.whistle),
      const MatchEvent(45, 'Half-time ⏸️', EventType.whistle),
      const MatchEvent(90, 'Full-time 🏁', EventType.whistle),
    ];

    final attackers = xi.where((p) => p.position == Position.fwd).toList();
    final mids = xi.where((p) => p.position == Position.mid).toList();

    for (int i = 0; i < f.gf; i++) {
      var pool = (_rng.nextDouble() < 0.7 || mids.isEmpty) ? attackers : mids;
      if (pool.isEmpty) pool = xi;
      final scorer = pool[_rng.nextInt(pool.length)];
      scorer.goals++;
      if (_rng.nextDouble() < 0.6) {
        final others = xi.where((p) => p != scorer && p.position != Position.gk).toList();
        others[_rng.nextInt(others.length)].assists++;
      }
      ev.add(MatchEvent(3 + _rng.nextInt(86), 'GOOOAL! ${scorer.name} finds the net! ⚽', EventType.goal));
    }

    for (int i = 0; i < f.ga; i++) {
      ev.add(MatchEvent(3 + _rng.nextInt(86), 'Goal for ${f.opponent}… 😬', EventType.oppGoal));
    }

    for (int i = 0; i < _rng.nextInt(3) + 1; i++) {
      final p = xi[_rng.nextInt(xi.length)];
      ev.add(MatchEvent(10 + _rng.nextInt(75), 'Yellow card: ${p.name} 🟨', EventType.card));
    }

    final gk = xi.firstWhere((p) => p.position == Position.gk, orElse: () => xi.first);
    for (int i = 0; i < _rng.nextInt(3) + 1; i++) {
      ev.add(MatchEvent(5 + _rng.nextInt(80), 'Great save by ${gk.lastName}! 🧤', EventType.save));
    }

    ev.sort((a, b) => a.minute.compareTo(b.minute));
    return ev;
  }

  MatchReport _playOwn(Fixture f) {
    final xi = [...lineup];
    final avgFit = xi.map((p) => p.fitness).reduce((a, b) => a + b) / xi.length;
    final opp = strengthOf(f.opponent);
    final strength = teamRating * (0.8 + 0.2 * avgFit) + (f.home ? 2 : 0);
    final atk = style == 0 ? 1.15 : (style == 2 ? 0.85 : 1.0);
    final def = style == 0 ? 1.15 : (style == 2 ? 0.8 : 1.0);
    final myL = (1.35 * pow(strength / opp, 4) * atk).toDouble().clamp(0.2, 4.5).toDouble();
    final opL = (1.15 * pow(opp / strength, 4) * def).toDouble().clamp(0.2, 4.5).toDouble();

    f.gf = _poisson(myL);
    f.ga = _poisson(opL);
    f.played = true;

    final events = _buildEvents(f, xi);

    for (final p in players) {
      if (p.starter) {
        p.fitness = (p.fitness - (0.12 + _rng.nextDouble() * 0.08)).clamp(0.2, 1.0).toDouble();
      } else {
        p.fitness = (p.fitness + 0.1).clamp(0.0, 1.0).toDouble();
      }
    }

    budget += f.gf > f.ga ? 10.0 : (f.gf == f.ga ? 4.0 : 1.5);
    _table[clubName]!.add(f.gf, f.ga);
    _table[f.opponent]!.add(f.ga, f.gf);
    return MatchReport(f, events);
  }

  void _simOther(String h, String a) {
    final hs = strengthOf(h) + 2;
    final aw = strengthOf(a);
    final hl = (1.35 * pow(hs / aw, 4)).toDouble().clamp(0.2, 4.5).toDouble();
    final al = (1.15 * pow(aw / hs, 4)).toDouble().clamp(0.2, 4.5).toDouble();
    final hg = _poisson(hl);
    final ag = _poisson(al);
    _table[h]!.add(hg, ag);
    _table[a]!.add(ag, hg);
  }

  MatchReport _playRound(int idx) {
    final report = _playOwn(fixtures[idx]);
    for (final m in _others[idx]) {
      _simOther(m.$1, m.$2);
    }
    return report;
  }

  MatchReport? playNextMatch() {
    final idx = fixtures.indexWhere((f) => !f.played);
    if (idx < 0) return null;
    final r = _playRound(idx);
    notifyListeners();
    return r;
  }
}