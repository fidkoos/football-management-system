import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../auth.dart';
import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

// Choose which club you manage.
// first = true  -> full screen shown to new players right after they log in
// first = false -> the "My Club" tab inside the app
class ClubPickerScreen extends StatelessWidget {
  final bool first;
  final VoidCallback? onChosen;
  const ClubPickerScreen({super.key, this.first = false, this.onChosen});

  Future<void> _choose(BuildContext context, String club) async {
    final s = context.read<ClubState>();
    if (!first && club == s.clubName) {
      onChosen?.call();
      return;
    }
    if (!first) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Text('Switch to $club?', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16)),
          content: const Text(
            'This starts a new season with a new squad and budget. Your current progress will be replaced.',
            style: TextStyle(fontSize: 12.5),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Cancel')),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.blue, foregroundColor: Colors.white),
              onPressed: () => Navigator.pop(d, true),
              child: const Text('Switch club'),
            ),
          ],
        ),
      );
      if (ok != true || !context.mounted) return;
    }
    s.selectClub(club);
    onChosen?.call();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ClubState>();
    final ovr = {for (final c in clubInfos) c.name: s.strengthOf(c.name)};
    final clubs = [...clubInfos]..sort((a, b) => ovr[b.name]!.compareTo(ovr[a.name]!));

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 14, 2),
          child: Row(
            children: [
              if (first) ...[const UclLogo(size: 40), const SizedBox(width: 10)],
              Expanded(
                child: Text(first ? 'Choose your club' : 'My Club',
                    style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800)),
              ),
              if (first)
                TextButton.icon(
                  onPressed: () => context.read<AuthState>().logout(),
                  icon: const Icon(Icons.logout_rounded, size: 16),
                  label: const Text('Log out', style: TextStyle(fontSize: 12)),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            first
                ? 'Pick the club you want to manage. You can switch later with the "My Club" button in the menu.'
                : 'Tap a club to start a new season with it. Your current club: ${s.clubName}.',
            style: const TextStyle(color: AppColors.textDim, fontSize: 10.5),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(12, 6, 14, 20),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 170,
              mainAxisExtent: 150,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: clubs.length,
            itemBuilder: (context, i) {
              final c = clubs[i];
              final mine = !first && c.name == s.clubName;
              final star = s.starOf(c.name);
              return AppCard(
                padding: 10,
                color: mine ? AppColors.pale : null,
                onTap: () => _choose(context, c.name),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ClubCrest(c.name, size: 46),
                    const SizedBox(height: 8),
                    Text(c.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5)),
                    const SizedBox(height: 3),
                    Text(mine ? 'YOUR CLUB · OVR ${ovr[c.name]!.toStringAsFixed(1)}' : 'OVR ${ovr[c.name]!.toStringAsFixed(1)}',
                        style: TextStyle(
                            color: mine ? AppColors.blue : AppColors.textDim,
                            fontSize: 9.5,
                            fontWeight: mine ? FontWeight.w800 : FontWeight.w500)),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.star_rounded, size: 11, color: AppColors.gold),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text('${star.lastName} ${star.rating}',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );

    if (first) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: AppBackground(child: SafeArea(child: content)),
      );
    }
    return content;
  }
}