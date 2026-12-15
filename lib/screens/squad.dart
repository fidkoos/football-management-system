import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class SquadScreen extends StatefulWidget {
  const SquadScreen({super.key});

  @override
  State<SquadScreen> createState() => _SquadScreenState();
}

class _SquadScreenState extends State<SquadScreen> {
  Position? _filter;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ClubState>();
    final list = s.players.where((p) => _filter == null || p.position == _filter).toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 12, 14, 2),
          child: Text('Squad', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text('${s.players.length} players · Budget ${money(s.budget)} · ⭐ = in lineup',
              style: const TextStyle(color: AppColors.textDim, fontSize: 10.5)),
        ),
        const SizedBox(height: 8),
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
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(10, 6, 14, 20),
            itemCount: list.length,
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: _PlayerTile(player: list[i]),
            ),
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

class _PlayerTile extends StatelessWidget {
  final Player player;
  const _PlayerTile({required this.player});

  @override
  Widget build(BuildContext context) {
    final s = context.read<ClubState>();
    final p = player;
    final fitColor = p.fitness > 0.7 ? AppColors.green : (p.fitness > 0.4 ? AppColors.gold : AppColors.red);

    return AppCard(
      padding: 8,
      onTap: () => showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (_) => _PlayerSheet(player: p),
      ),
      child: Row(
        children: [
          RatingBadge(p.rating),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(p.name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                    ),
                    if (p.starter) ...[
                      const SizedBox(width: 4),
                      const Icon(Icons.star_rounded, size: 12, color: AppColors.gold),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    PositionTag(p.position),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text('${p.age}y · ${money(p.value)} · ${p.goals}G ${p.assists}A',
                          overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textDim, fontSize: 9.5)),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: p.fitness,
                    minHeight: 4,
                    backgroundColor: AppColors.pale,
                    valueColor: AlwaysStoppedAnimation(fitColor),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Train (€0.5M)',
            onPressed: () => s.train(p),
            icon: const Icon(Icons.fitness_center_rounded, size: 17, color: AppColors.blue),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Rest',
            onPressed: () => s.rest(p),
            icon: const Icon(Icons.bedtime_rounded, size: 17, color: AppColors.textDim),
          ),
        ],
      ),
    );
  }
}

class _PlayerSheet extends StatelessWidget {
  final Player player;
  const _PlayerSheet({required this.player});

  Widget _bar(String label, double value, Color color, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(width: 54, child: Text(label, style: const TextStyle(color: AppColors.textDim, fontSize: 11))),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: value.clamp(0.0, 1.0).toDouble(),
                minHeight: 7,
                backgroundColor: AppColors.pale,
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(width: 36, child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11))),
        ],
      ),
    );
  }

  Widget _info(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: GoogleFonts.poppins(fontWeight: FontWeight.w800, fontSize: 13)),
          ),
          Text(label, style: const TextStyle(color: AppColors.textDim, fontSize: 9)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ClubState>();
    final p = player;
    final fitColor = p.fitness > 0.7 ? AppColors.green : (p.fitness > 0.4 ? AppColors.gold : AppColors.red);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(4)),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              RatingBadge(p.rating, size: 54),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        PositionTag(p.position),
                        const SizedBox(width: 6),
                        Text(p.position.label, style: const TextStyle(color: AppColors.textDim, fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _bar('Rating', p.rating / 100, AppColors.blue, '${p.rating}'),
          _bar('Fitness', p.fitness, fitColor, '${(p.fitness * 100).round()}%'),
          const SizedBox(height: 4),
          Row(
            children: [
              _info('Age', '${p.age}'),
              _info('No.', '#${p.number}'),
              _info('Goals', '${p.goals}'),
              _info('Assists', '${p.assists}'),
              _info('Value', money(p.value)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => s.train(p),
                  icon: const Icon(Icons.fitness_center_rounded, size: 16),
                  label: const Text('Train', style: TextStyle(fontSize: 12)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => s.rest(p),
                  icon: const Icon(Icons.bedtime_rounded, size: 16),
                  label: const Text('Rest', style: TextStyle(fontSize: 12)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: () {
                final err = s.sell(p);
                showSnack(context, err ?? '${p.lastName} has been sold.', error: err != null);
                if (err == null) Navigator.of(context).pop();
              },
              child: Text('Sell · ${money(p.value * 0.9)}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }
}