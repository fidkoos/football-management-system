import 'package:flutter/material.dart';

enum Position { gk, def, mid, fwd }

extension PositionX on Position {
  String get short => switch (this) {
        Position.gk => 'GK',
        Position.def => 'DEF',
        Position.mid => 'MID',
        Position.fwd => 'FWD',
      };

  String get label => switch (this) {
        Position.gk => 'Goalkeeper',
        Position.def => 'Defender',
        Position.mid => 'Midfielder',
        Position.fwd => 'Forward',
      };

  Color get color => switch (this) {
        Position.gk => const Color(0xFFFFC857),
        Position.def => const Color(0xFF8EC5FF),
        Position.mid => const Color(0xFF2DE2A6),
        Position.fwd => const Color(0xFFFF7A93),
      };
}

enum EventType { whistle, goal, oppGoal, card, save }

class MatchEvent {
  final int minute;
  final String text;
  final EventType type;
  const MatchEvent(this.minute, this.text, this.type);
}

class Player {
  final int id;
  final String name;
  final String? nick; // short name shown on the pitch
  final Position position;
  final int number;
  final int age;
  final double value; // millions of euro
  String club;
  int rating;
  double fitness; // 0..1
  int goals;
  int assists;
  bool starter;

  Player({
    required this.id,
    required this.name,
    this.nick,
    required this.position,
    required this.number,
    required this.age,
    required this.rating,
    required this.value,
    required this.club,
    this.fitness = 1.0,
    this.goals = 0,
    this.assists = 0,
    this.starter = false,
  });

  String get lastName => nick ?? name.split(' ').last;
}

// Our club's match (W = Win, D = Draw, L = Loss)
class Fixture {
  final int matchday;
  final String opponent;
  final bool home;
  bool played;
  int gf;
  int ga;

  Fixture({
    required this.matchday,
    required this.opponent,
    required this.home,
    this.played = false,
    this.gf = 0,
    this.ga = 0,
  });

  String get letter => !played ? '-' : (gf > ga ? 'W' : (gf == ga ? 'D' : 'L'));
  int get points => !played ? 0 : (gf > ga ? 3 : (gf == ga ? 1 : 0));
}

class StandingRow {
  final String team;
  int p = 0, w = 0, d = 0, l = 0, gf = 0, ga = 0;
  StandingRow(this.team);
  int get points => w * 3 + d;
  int get gd => gf - ga;

  void add(int scored, int conceded) {
    p++;
    gf += scored;
    ga += conceded;
    if (scored > conceded) {
      w++;
    } else if (scored == conceded) {
      d++;
    } else {
      l++;
    }
  }
}