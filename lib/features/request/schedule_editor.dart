import 'package:flutter/material.dart';

import '../../core/data/request_details.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';

/// "As soon as possible" or a future date with an arrival window
/// (FR-CUS-013). A time that has passed cannot be kept.
class ScheduleEditor extends StatefulWidget {
  const ScheduleEditor(
      {super.key, this.from, this.hours = 2, required this.onChanged});
  final DateTime? from;
  final int hours;
  final void Function(DateTime? from, int hours) onChanged;

  @override
  State<ScheduleEditor> createState() => _ScheduleEditorState();
}

class _ScheduleEditorState extends State<ScheduleEditor> {
  late DateTime? _from = widget.from;
  late int _hours =
      scheduleWindowHours.contains(widget.hours) ? widget.hours : 2;
  String? _error;

  void _set(DateTime? from, int hours) {
    setState(() {
      _error = null;
      _from = from;
      _hours = hours;
    });
    widget.onChanged(from, hours);
  }

  Future<void> _pick() async {
    final now = DateTime.now();
    final start = _from != null && _from!.isAfter(now)
        ? _from!
        : now.add(const Duration(hours: 1));
    final date = await showDatePicker(
        context: context,
        firstDate: now,
        lastDate: now.add(const Duration(days: 30)),
        initialDate: start);
    if (date == null || !mounted) return;
    final time = await showTimePicker(
        context: context, initialTime: TimeOfDay.fromDateTime(start));
    if (time == null || !mounted) return;
    final from =
        DateTime(date.year, date.month, date.day, time.hour, time.minute);
    final error = scheduleError(from, DateTime.now());
    error == null ? _set(from, _hours) : setState(() => _error = error);
  }

  @override
  Widget build(BuildContext context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(spacing: AppSpace.sm, runSpacing: AppSpace.xs, children: [
              ChoiceChip(
                  label: const Text('As soon as possible'),
                  selected: _from == null,
                  onSelected: (_) => _set(null, _hours)),
              ChoiceChip(
                  label: const Text('Choose a time'),
                  selected: _from != null,
                  onSelected: (_) => _pick()),
            ]),
            if (_from != null) ...[
              const SizedBox(height: AppSpace.sm),
              Text(scheduleLabel(scheduleFields(_from, _hours)),
                  style: AppType.bodyStrong),
              const SizedBox(height: AppSpace.sm),
              DropdownButtonFormField<int>(
                initialValue: _hours,
                decoration: const InputDecoration(labelText: 'Arrive within'),
                items: [
                  for (final h in scheduleWindowHours)
                    DropdownMenuItem(
                        value: h, child: Text(h == 1 ? '1 hour' : '$h hours')),
                ],
                onChanged: (h) => _set(_from, h ?? _hours),
              ),
            ],
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpace.xs),
                child: Text(_error!,
                    style: const TextStyle(color: AppColors.dangerText)),
              ),
          ]);
}
