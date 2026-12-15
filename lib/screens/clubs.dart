import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class ClubsScreen extends StatelessWidget {
  const ClubsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ClubState>();
    final rows = s.table;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 12, 14, 2),
          child: Text('Clubs', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800)),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Text('20 clubs · tap a club to see its formation and players',
              style: TextStyle(color: AppColors.textDim, fontSize: 10.5)),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(10, 6, 14, 20),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 170,
              mainAxisExtent: 116,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: rows.length,
            itemBuilder: (context, i) {
              final club = rows[i].team;
              final mine = club == s.clubName;
              return AppCard(
                padding: 10,
                color: mine ? AppColors.pale : null,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ClubDetailScreen(club: club)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ClubCrest(club, size: 44),
                    const SizedBox(height: 8),
                    Text(club, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5)),
                    const SizedBox(height: 3),
                    Text('#${i + 1} · OVR ${s.strengthOf(club).toStringAsFixed(1)}${mine ? ' · YOU' : ''}',
                        style: const TextStyle(color: AppColors.textDim, fontSize: 9.5)),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class ClubDetailScreen extends StatefulWidget {
  final String club;
  const ClubDetailScreen({super.key, required this.club});

  @override
  State<ClubDetailScreen> createState() => _ClubDetailScreenState();
}

class _ClubDetailScreenState extends State<ClubDetailScreen> {
  String _formation = '4-3-3';

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ClubState>();
    final mine = widget.club == s.clubName;
    final squad = s.squadOf(widget.club);

    List<List<PitchToken>> rows;
    if (mine) {
      final roles = s.slotRoles;
      List<PitchToken> t(Position role) => [
            for (int i = 0; i < s.lineup.length; i++)
              if (roles[i] == role) PitchToken(s.lineup[i], offPos: s.lineup[i].position != role),
          ];
      rows = [t(Position.fwd), t(Position.mid), t(Position.def), t(Position.gk)];
    } else {
      final m = bestLineup(squad, _formation);
      rows = [
        for (final pos in [Position.fwd, Position.mid, Position.def, Position.gk]) [for (final p in m[pos]!) PitchToken(p)],
      ];
    }

    final sorted = [...squad]
      ..sort((a, b) {
        final c = posOrder.indexOf(a.position).compareTo(posOrder.indexOf(b.position));
        return c != 0 ? c : b.rating.compareTo(a.rating);
      });
    final row = s.rowOf(widget.club);

    return Scaffold(
      backgroundColor: Colors.white,
      body: AppBackground(
        showPlayers: false,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 8, 14, 24),
            children: [
              Row(
                children: [
                  IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.arrow_back_rounded)),
                  ClubCrest(widget.club, size: 42),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.club, overflow: TextOverflow.ellipsis, style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w800)),
                        Text('#${s.positionOf(widget.club)} · ${row.points} pts · OVR ${s.strengthOf(widget.club).toStringAsFixed(1)}',
                            style: const TextStyle(color: AppColors.textDim, fontSize: 10.5)),
                      ],
                    ),
                  ),
                ],
              ),
              const SectionTitle('Formation'),
              if (mine)
                Text('Current formation: ${s.formation} (edit it in the Lineup tab)',
                    style: const TextStyle(color: AppColors.textDim, fontSize: 10.5))
              else
                Wrap(
                  spacing: 6,
                  children: [
                    for (final f in formations.keys)
                      ChoiceChip(
                        label: Text(f),
                        selected: _formation == f,
                        showCheckmark: false,
                        labelStyle: TextStyle(color: _formation == f ? Colors.white : AppColors.ink, fontWeight: FontWeight.w700, fontSize: 11),
                        onSelected: (_) => setState(() => _formation = f),
                      ),
                  ],
                ),
              const SizedBox(height: 12),
              PitchView(rows: rows, height: 430),
              SectionTitle('Players (${sorted.length})'),
              for (final p in sorted)
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: AppCard(
                    padding: 7,
                    child: Row(
                      children: [
                        RatingBadge(p.rating, size: 32),
                        const SizedBox(width: 8),
                        Expanded(child: Text(p.name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11.5))),
                        PositionTag(p.position),
                        const SizedBox(width: 8),
                        SizedBox(width: 34, child: Text('${p.age}y', textAlign: TextAlign.right, style: const TextStyle(color: AppColors.textDim, fontSize: 10))),
                        SizedBox(
                          width: 46,
                          child: Text(money(p.value),
                              textAlign: TextAlign.right,
                              style: const TextStyle(color: AppColors.gold, fontSize: 10.5, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}