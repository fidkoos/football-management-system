import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class MatchScreen extends StatefulWidget {
  final MatchReport report;
  final String clubName;
  const MatchScreen({super.key, required this.report, required this.clubName});

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen> {
  int _minute = 0;
  Timer? _timer;

  bool get _done => _minute >= 90;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 80), (t) {
      if (_minute >= 90) {
        t.cancel();
        return;
      }
      setState(() => _minute++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget _eventTile(MatchEvent e) {
    final (IconData icon, Color color) = switch (e.type) {
      EventType.goal => (Icons.sports_soccer, AppColors.green),
      EventType.oppGoal => (Icons.sports_soccer, AppColors.red),
      EventType.card => (Icons.style, AppColors.gold),
      EventType.save => (Icons.pan_tool_alt_rounded, AppColors.blue),
      EventType.whistle => (Icons.flag_rounded, AppColors.textDim),
    };
    return Padding(
      key: ValueKey('${e.minute}-${e.text}'),
      padding: const EdgeInsets.only(bottom: 8),
      child: AppCard(
        padding: 10,
        child: Row(
          children: [
            Container(
              width: 42,
              padding: const EdgeInsets.symmetric(vertical: 5),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(10)),
              child: Text("${e.minute}'",
                  textAlign: TextAlign.center, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 11.5)),
            ),
            const SizedBox(width: 10),
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(e.text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.report.fixture;
    final shown = widget.report.events.where((e) => e.minute <= _minute).toList().reversed.toList();
    final mine = shown.where((e) => e.type == EventType.goal).length;
    final opp = shown.where((e) => e.type == EventType.oppGoal).length;
    final homeName = f.home ? widget.clubName : f.opponent;
    final awayName = f.home ? f.opponent : widget.clubName;
    final homeScore = f.home ? mine : opp;
    final awayScore = f.home ? opp : mine;

    return Scaffold(
      backgroundColor: Colors.white,
      body: AppBackground(
        showPlayers: false,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(gradient: AppColors.blueGradient, borderRadius: BorderRadius.circular(24)),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                ClubCrest(homeName, size: 40),
                                const SizedBox(height: 6),
                                Text(homeName,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 11.5)),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text('$homeScore - $awayScore',
                                style: GoogleFonts.poppins(fontSize: 36, fontWeight: FontWeight.w800, color: Colors.white)),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                ClubCrest(awayName, size: 40),
                                const SizedBox(height: 6),
                                Text(awayName,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 11.5)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: _minute / 90,
                          minHeight: 6,
                          backgroundColor: Colors.white24,
                          valueColor: const AlwaysStoppedAnimation(Colors.white),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(_done ? 'Full-time' : "$_minute'",
                          style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600, fontSize: 12)),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: ListView.builder(
                    itemCount: shown.length,
                    itemBuilder: (context, i) => _eventTile(shown[i]),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(_done ? 'Finish' : 'Skip', style: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}