import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class TacticsScreen extends StatelessWidget {
  const TacticsScreen({super.key});

  void _pick(
    BuildContext context, {
    required String title,
    required String subtitle,
    required List<Player> options,
    required void Function(Player) onPick,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheet) => Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(sheet).size.height * 0.7),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(4)),
              ),
            ),
            const SizedBox(height: 10),
            Text(title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700)),
            Text(subtitle, style: const TextStyle(color: AppColors.textDim, fontSize: 10.5)),
            const SizedBox(height: 8),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: options.length,
                itemBuilder: (_, i) {
                  final p = options[i];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: AppCard(
                      padding: 8,
                      onTap: () {
                        Navigator.of(sheet).pop();
                        onPick(p);
                      },
                      child: Row(
                        children: [
                          RatingBadge(p.rating, size: 34),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                                const SizedBox(height: 3),
                                Row(children: [
                                  PositionTag(p.position),
                                  const SizedBox(width: 6),
                                  Text('${p.age}y', style: const TextStyle(color: AppColors.textDim, fontSize: 9.5)),
                                ]),
                              ],
                            ),
                          ),
                          Text('${(p.fitness * 100).round()}%', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700)),
                          const SizedBox(width: 6),
                          const Icon(Icons.swap_vert_rounded, size: 18, color: AppColors.blue),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Player> _benchFor(ClubState s, Position role) {
    final list = [...s.bench];
    list.sort((a, b) {
      final am = a.position == role ? 0 : 1;
      final bm = b.position == role ? 0 : 1;
      if (am != bm) return am.compareTo(bm);
      return b.rating.compareTo(a.rating);
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ClubState>();
    final roles = s.slotRoles;
    final bench = [...s.bench]..sort((a, b) => b.rating.compareTo(a.rating));

    List<PitchToken> tokens(Position role) => [
          for (int i = 0; i < s.lineup.length; i++)
            if (roles[i] == role)
              PitchToken(
                s.lineup[i],
                offPos: s.lineup[i].position != role,
                onTap: () {
                  final out = s.lineup[i];
                  _pick(
                    context,
                    title: 'Substitute ${out.lastName}',
                    subtitle: 'Choose a bench player to bring on (${role.label} first)',
                    options: _benchFor(s, role),
                    onPick: (p) {
                      s.substitute(i, p);
                      showSnack(context, '${p.lastName} on, ${out.lastName} off 🔁');
                    },
                  );
                },
              ),
        ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(10, 12, 14, 20),
      children: [
        Text('Lineup', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800)),
        Text('Formation ${s.formation} · XI rating ${s.teamRating.toStringAsFixed(1)}',
            style: const TextStyle(color: AppColors.textDim, fontSize: 10.5)),
        const SectionTitle('Formation'),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final f in formations.keys)
              ChoiceChip(
                label: Text(f),
                selected: s.formation == f,
                showCheckmark: false,
                labelStyle: TextStyle(color: s.formation == f ? Colors.white : AppColors.ink, fontWeight: FontWeight.w700, fontSize: 11),
                onSelected: (_) => s.setFormation(f),
              ),
          ],
        ),
        const SectionTitle('Play style'),
        Wrap(
          spacing: 6,
          children: [
            for (int i = 0; i < playStyles.length; i++)
              ChoiceChip(
                label: Text(playStyles[i]),
                selected: s.style == i,
                showCheckmark: false,
                labelStyle: TextStyle(color: s.style == i ? Colors.white : AppColors.ink, fontWeight: FontWeight.w700, fontSize: 11),
                onSelected: (_) => s.setStyle(i),
              ),
          ],
        ),
        const SizedBox(height: 14),
        PitchView(
          height: 470,
          rows: [tokens(Position.fwd), tokens(Position.mid), tokens(Position.def), tokens(Position.gk)],
        ),
        const SizedBox(height: 6),
        const Text('Tap a player on the pitch to substitute him. 🟠 = playing out of position (−8 rating).',
            style: TextStyle(color: AppColors.textDim, fontSize: 9.5)),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () => s.autoPick(),
            icon: const Icon(Icons.auto_awesome_rounded, size: 18),
            label: const Text('Pick best XI', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
          ),
        ),
        SectionTitle('Substitutes (${bench.length})'),
        for (final b in bench)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: AppCard(
              padding: 8,
              onTap: () {
                final xi = [...s.lineup];
                xi.sort((x, y) {
                  final xm = x.position == b.position ? 0 : 1;
                  final ym = y.position == b.position ? 0 : 1;
                  if (xm != ym) return xm.compareTo(ym);
                  return y.rating.compareTo(x.rating);
                });
                _pick(
                  context,
                  title: 'Bring on ${b.lastName}',
                  subtitle: 'Choose which lineup player he replaces',
                  options: xi,
                  onPick: (out) {
                    s.substitute(s.lineup.indexOf(out), b);
                    showSnack(context, '${b.lastName} on, ${out.lastName} off 🔁');
                  },
                );
              },
              child: Row(
                children: [
                  RatingBadge(b.rating, size: 34),
                  const SizedBox(width: 8),
                  Expanded(child: Text(b.name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                  PositionTag(b.position),
                  const SizedBox(width: 8),
                  Text('${(b.fitness * 100).round()}%', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700)),
                  const SizedBox(width: 6),
                  const Icon(Icons.swap_vert_rounded, size: 18, color: AppColors.blue),
                ],
              ),
            ),
          ),
      ],
    );
  }
}