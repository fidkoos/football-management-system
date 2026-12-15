import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  Position? _filter;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ClubState>();
    final q = _query.trim().toLowerCase();
    final list = s.market.where((p) {
      if (_filter != null && p.position != _filter) return false;
      if (q.isEmpty) return true;
      return p.name.toLowerCase().contains(q) || p.club.toLowerCase().contains(q);
    }).toList()
      ..sort((a, b) {
        final c = b.rating.compareTo(a.rating);
        return c != 0 ? c : b.value.compareTo(a.value);
      });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 12, 14, 2),
          child: Text('Transfer Market', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w800)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text('Budget: ${money(s.budget)} · ${list.length} players · ranked by rating',
              style: const TextStyle(color: AppColors.blue, fontSize: 10.5, fontWeight: FontWeight.w700)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 14, 6),
          child: TextField(
            onChanged: (v) => setState(() => _query = v),
            style: const TextStyle(fontSize: 12),
            decoration: InputDecoration(
              isDense: true,
              hintText: 'Search player or club…',
              hintStyle: const TextStyle(fontSize: 12, color: AppColors.textDim),
              prefixIcon: const Icon(Icons.search_rounded, size: 18),
              filled: true,
              fillColor: Colors.white,
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.border)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.blue, width: 1.5)),
            ),
          ),
        ),
        SizedBox(
          height: 34,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            children: [
              _chip('All', _filter == null, () => setState(() => _filter = null)),
              for (final pos in Position.values) _chip(pos.short, _filter == pos, () => setState(() => _filter = pos)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: list.isEmpty
              ? const Center(child: Text('No players found', style: TextStyle(color: AppColors.textDim)))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(10, 6, 14, 20),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final p = list[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: AppCard(
                        padding: 8,
                        child: Row(
                          children: [
                            SizedBox(
                              width: 24,
                              child: Text('${i + 1}',
                                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: i == 0 ? AppColors.gold : AppColors.textDim)),
                            ),
                            RatingBadge(p.rating, size: 36),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(p.name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      PositionTag(p.position),
                                      const SizedBox(width: 5),
                                      ClubCrest(p.club, size: 14),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text('${p.club} · ${p.age}y',
                                            overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textDim, fontSize: 9)),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.blue,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                                minimumSize: const Size(0, 30),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: () {
                                final state = context.read<ClubState>();
                                final err = state.buy(p);
                                showSnack(context, err ?? '${p.name} joined ${state.clubName}! 🎉', error: err != null);
                              },
                              child: Text(money(p.value), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11)),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        labelStyle: TextStyle(color: selected ? Colors.white : AppColors.ink, fontWeight: FontWeight.w700, fontSize: 11),
        onSelected: (_) => onTap(),
      ),
    );
  }
}