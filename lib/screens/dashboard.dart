import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../auth.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback onMatches;
  const DashboardScreen({super.key, required this.onMatches});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ClubState>();
    final email = context.watch<AuthState>().email ?? '';
    final pts = s.cumulativePoints;
    final spots = [for (int i = 0; i < pts.length; i++) FlSpot(i.toDouble(), pts[i].toDouble())];
    final played = s.fixtures.where((f) => f.played).toList();
    final form = played.length > 5 ? played.sublist(played.length - 5) : played;

    return ListView(
      padding: const EdgeInsets.fromLTRB(10, 12, 14, 24),
      children: [
        // Account bar (email)
        AppCard(
          padding: 8,
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: const BoxDecoration(gradient: AppColors.blueGradient, shape: BoxShape.circle),
                child: Text(email.isEmpty ? '?' : email[0].toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Signed in as', style: TextStyle(color: AppColors.textDim, fontSize: 9.5)),
                    Text(email, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                                        if (s.syncStatus.isNotEmpty)
                      Text(s.syncStatus, style: const TextStyle(color: AppColors.textDim, fontSize: 9)),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Log out',
                                onPressed: () async {
                  final club = context.read<ClubState>();
                  final auth = context.read<AuthState>();
                  await club.flush();
                  await auth.logout();
                },
                icon: const Icon(Icons.logout_rounded, size: 19, color: AppColors.blue),
              ),
            ],
          ),
        ).animate().fadeIn(duration: 350.ms),
        const SizedBox(height: 12),

        // Hero
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Container(
            decoration: const BoxDecoration(gradient: AppColors.blueGradient),
            child: Stack(
              children: [
                Positioned(
                  right: 46,
                  bottom: -10,
                  child: PlayerFigure(width: 84, pose: 0, color: Colors.white.withValues(alpha: 0.16)),
                ),
                Positioned(
                  right: -8,
                  bottom: -10,
                  child: PlayerFigure(width: 84, pose: 4, color: Colors.white.withValues(alpha: 0.22)),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ClubCrest(s.clubName, size: 46),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(s.clubName,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(fontSize: 19, fontWeight: FontWeight.w800, color: Colors.white)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                            child: const UclLogo(size: 20),
                          ),
                          const SizedBox(width: 8),
                          Text('Champions League · #${s.tablePosition}',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 11.5)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(12)),
                        child: Text('Budget ${money(s.budget)}',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11)),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ).animate().fadeIn(delay: 80.ms, duration: 450.ms),

        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: StatTile(icon: Icons.account_balance_wallet_rounded, label: 'Budget', value: money(s.budget), color: AppColors.gold)),
            const SizedBox(width: 8),
            Expanded(child: StatTile(icon: Icons.bolt_rounded, label: 'Team rating', value: s.teamRating.toStringAsFixed(1), color: AppColors.green)),
            const SizedBox(width: 8),
            Expanded(child: StatTile(icon: Icons.leaderboard_rounded, label: 'Position', value: '#${s.tablePosition}', color: AppColors.blue)),
          ],
        ),
        const SizedBox(height: 10),
        AppCard(
          onTap: onMatches,
          padding: 10,
          child: Row(
            children: [
              const Icon(Icons.calendar_month_rounded, color: AppColors.blue, size: 20),
              const SizedBox(width: 10),
              const Expanded(
                child: Text('Next match and matchday are in the Matches tab',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textDim),
            ],
          ),
        ),

        const SectionTitle('Recent form'),
        AppCard(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final f in form) FormChip(f.letter),
              if (form.isEmpty) const Text('No matches played yet', style: TextStyle(color: AppColors.textDim, fontSize: 11)),
            ],
          ),
        ),

        const SectionTitle('Points progression'),
        AppCard(
          child: SizedBox(
            height: 130,
            child: LineChart(
              LineChartData(
                minY: 0,
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: AppColors.blue,
                    barWidth: 3,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(show: true, color: AppColors.blue.withValues(alpha: 0.12)),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SectionTitle('Top scorers'),
        ...s.topScorers.map(
          (p) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: AppCard(
              padding: 8,
              child: Row(
                children: [
                  RatingBadge(p.rating, size: 36),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                        const SizedBox(height: 3),
                        PositionTag(p.position),
                      ],
                    ),
                  ),
                  Text('${p.goals}', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.blue)),
                  const SizedBox(width: 4),
                  const Text('goals', style: TextStyle(color: AppColors.textDim, fontSize: 9)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}