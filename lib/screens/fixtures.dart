import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class FixturesScreen extends StatelessWidget {
  const FixturesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ClubState>();
    final rows = s.table;
    const head = TextStyle(color: AppColors.textDim, fontSize: 9.5, fontWeight: FontWeight.w700);

    Widget cell(String t, double w, {bool bold = false, Color? color}) => SizedBox(
          width: w,
          child: Text(t,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10.5, fontWeight: bold ? FontWeight.w800 : FontWeight.w500, color: color)),
        );

    Widget legend(Color c, String t) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
            const SizedBox(width: 4),
            Text(t, style: const TextStyle(fontSize: 9, color: AppColors.textDim)),
            const SizedBox(width: 10),
          ],
        );

    Color zone(int i) => i < 8 ? AppColors.blue : (i < 16 ? AppColors.sky.withValues(alpha: 0.45) : AppColors.red);

    return ListView(
      padding: const EdgeInsets.fromLTRB(10, 12, 14, 24),
      children: [
        // Header with Champions League emblem
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(gradient: AppColors.blueGradient, borderRadius: BorderRadius.circular(22)),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: const UclLogo(size: 52),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Champions League', style: GoogleFonts.poppins(fontSize: 19, fontWeight: FontWeight.w800, color: Colors.white)),
                    const Text('2026/27 · League phase · 38 matchdays', style: TextStyle(color: Colors.white70, fontSize: 10.5)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          children: [
            legend(AppColors.blue, 'Round of 16 (1-8)'),
            legend(AppColors.sky.withValues(alpha: 0.6), 'Play-offs (9-16)'),
            legend(AppColors.red, 'Eliminated (17-20)'),
          ],
        ),
        const SizedBox(height: 8),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              SizedBox(width: 24, child: Text('#', style: head)),
              SizedBox(width: 26),
              Expanded(child: Text('CLUB', style: head)),
              SizedBox(width: 22, child: Text('P', textAlign: TextAlign.center, style: head)),
              SizedBox(width: 20, child: Text('W', textAlign: TextAlign.center, style: head)),
              SizedBox(width: 20, child: Text('D', textAlign: TextAlign.center, style: head)),
              SizedBox(width: 20, child: Text('L', textAlign: TextAlign.center, style: head)),
              SizedBox(width: 26, child: Text('GD', textAlign: TextAlign.center, style: head)),
              SizedBox(width: 28, child: Text('PTS', textAlign: TextAlign.center, style: head)),
            ],
          ),
        ),
        const SizedBox(height: 4),
        for (int i = 0; i < rows.length; i++)
          Container(
            margin: const EdgeInsets.only(bottom: 4),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: rows[i].team == s.clubName ? AppColors.pale : Colors.white.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(12),
              border: Border(left: BorderSide(color: zone(i), width: 3)),
              boxShadow: [BoxShadow(color: AppColors.blue.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 3))],
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  child: Text('${i + 1}',
                      style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: i == 0 ? AppColors.gold : AppColors.ink)),
                ),
                ClubCrest(rows[i].team, size: 20),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(rows[i].team,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontWeight: rows[i].team == s.clubName ? FontWeight.w800 : FontWeight.w600, fontSize: 10.5)),
                ),
                cell('${rows[i].p}', 22),
                cell('${rows[i].w}', 20),
                cell('${rows[i].d}', 20),
                cell('${rows[i].l}', 20),
                cell('${rows[i].gd}', 26),
                cell('${rows[i].points}', 28, bold: true, color: AppColors.blue),
              ],
            ),
          ),
      ],
    );
  }
}