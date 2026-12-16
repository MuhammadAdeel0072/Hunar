import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Multi-profession picker (owner 2026-12-16): a worker may offer
/// several professions (Electrician + AC Repair + Carpenter...).
/// Options are the live admin-managed categories; selection order is
/// kept, the first pick is the primary trade (`mainTrade` mirror).
class ProfessionPicker extends StatelessWidget {
  const ProfessionPicker({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.maxSelected = 10,
  });
  final List<String> options;
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;
  final int maxSelected;

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text(
            'No professions are available yet. Please retry later.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final name in options)
          FilterChip(
            label: Text(name),
            selected: selected.contains(name),
            onSelected: (on) {
              final next = [...selected];
              if (on) {
                if (next.length >= maxSelected) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content:
                          Text('Pick at most $maxSelected professions.')));
                  return;
                }
                next.add(name);
              } else {
                next.remove(name);
              }
              onChanged(next);
            },
          ),
      ]),
      const SizedBox(height: 6),
      Text(
          selected.isEmpty
              ? 'Choose at least one profession. You can pick more than one.'
              : 'Selected: ${selected.join(', ')}',
          style: TextStyle(
              fontSize: 12,
              color: selected.isEmpty
                  ? AppColors.danger
                  : AppColors.textSecondary)),
    ]);
  }
}
