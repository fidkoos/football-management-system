import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'match.dart';

class MatchesScreen extends StatelessWidget {
  const MatchesScreen({super.key});

  Widget _teamLabel(String club) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ClubCrest(club, size: 20),
          const SizedBox(width: 6),
          Flexible(
            child: Text(club, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11)),
          ),
        ],
      ),
    );
  }

  Widget _tile(Fixture f) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: AppCard(
        padding: 8,
        child: Row(
          children: [
            f.played
                ? FormChip(f.letter)
                : Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: AppColors.pale, borderRadius: BorderRadius.circular(9)),
                    child: Text('${f.matchday}',
                        style: const TextStyle(color: AppColors.blue, fontWeight: FontWeight.w800, fontSize: 11)),
                  ),
            const SizedBox(width: 8),
            ClubCrest(f.opponent, size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(f.opponent, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11.5)),
                  Text('Matchday ${f.matchday} · ${f.home ? 'Home' : 'Away'}',
                      style: const TextStyle(color: AppColors.textDim, fontSize: 9.5)),
                ],
              ),
            ),
            Text(f.played ? '${f.gf} - ${f.ga}' : 'vs',
                style: GoogleFonts.poppins(
                    fontSize: 15, fontWeight: FontWeight.w800, color: f.played ? AppColors.ink : AppColors.textDim)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ClubState>();
    final next = s.nextFixture;
    final upcoming = s.fixtures.where((f) => !f.played).skip(1).take(5).toList();
    final results = s.fixtures.where((f) => f.played).toList().reversed.take(5).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(10, 12, 14, 24),
      children: [
        Text('Matches', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800)),
        const Text('Your next opponent and their best player', style: TextStyle(color: AppColors.textDim, fontSize: 10.5)),
        const SizedBox(height: 12),
        if (next == null)
          AppCard(
            padding: 18,
            child: Column(
              children: [
                const UclLogo(size: 48),
                const SizedBox(height: 8),
                Text('Season complete', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700)),
                Text('Final position: #${s.tablePosition}', style: const TextStyle(color: AppColors.textDim)),
              ],
            ),
          )
        else ...[
          // Matchday banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(gradient: AppColors.blueGradient, borderRadius: BorderRadius.circular(20)),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('MATCHDAY', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.5)),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('${next.matchday}', style: GoogleFonts.poppins(fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white, height: 1.1)),
                        const Text(' / 38', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(12)),
                  child: Text(next.home ? 'HOME' : 'AWAY',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11)),
                ),
                const SizedBox(width: 10),
                const UclLogo(size: 34),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Player vs player
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: [
                    PlayerCard(player: s.starOf(s.clubName), mine: true, pose: 4),
                    _teamLabel(s.clubName),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 70, 6, 0),
                child: Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                    boxShadow: [BoxShadow(color: AppColors.blue.withValues(alpha: 0.2), blurRadius: 10)],
                  ),
                  child: const Text('VS', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: AppColors.navy)),
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    PlayerCard(player: s.starOf(next.opponent), mine: false, pose: 0),
                    _teamLabel(next.opponent),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Strength comparison
          Builder(builder: (context) {
            final my = s.teamRating;
            final opp = s.strengthOf(next.opponent);
            return AppCard(
              padding: 12,
              child: Column(
                children: [
                  Row(
                    children: [
                      Text('Your XI ${my.toStringAsFixed(1)}',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5, color: AppColors.blue)),
                      const Spacer(),
                      Text('${opp.toStringAsFixed(1)} Opponent',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5, color: AppColors.red)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: (my / (my + opp)).clamp(0.0, 1.0).toDouble(),
                      minHeight: 8,
                      backgroundColor: AppColors.red.withValues(alpha: 0.35),
                      valueColor: const AlwaysStoppedAnimation(AppColors.blue),
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: () {
                final r = context.read<ClubState>().playNextMatch();
                if (r != null) {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => MatchScreen(report: r, clubName: s.clubName)),
                  );
                }
              },
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Play Match', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
        ],
        if (upcoming.isNotEmpty) ...[
          const SectionTitle('Upcoming matches'),
          for (final f in upcoming) _tile(f),
        ],
        if (results.isNotEmpty) ...[
          const SectionTitle('Recent results'),
          for (final f in results) _tile(f),
        ],
      ],
    );
  }
}