import 'package:flutter/material.dart';

import '../data/lifecycle.dart' show otherReason;
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// What the user chose in [askReason].
typedef ReasonAnswer = ({String reason, bool option});

/// Asks for a required reason: pick one, or "Other" with a few words.
/// [optionLabel] adds a switch, for example "I still need this work
/// done". Null when the user goes back.
Future<ReasonAnswer?> askReason(
  BuildContext context, {
  required String title,
  required List<String> reasons,
  required String confirmLabel,
  required String cancelLabel,
  String? message,
  String? optionLabel,
  bool optionDefault = false,
}) =>
    showDialog<ReasonAnswer>(
      context: context,
      builder: (_) => _ReasonDialog(
          title: title,
          reasons: reasons,
          confirmLabel: confirmLabel,
          cancelLabel: cancelLabel,
          message: message,
          optionLabel: optionLabel,
          optionDefault: optionDefault),
    );

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog({
    required this.title,
    required this.reasons,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.message,
    required this.optionLabel,
    required this.optionDefault,
  });
  final String title, confirmLabel, cancelLabel;
  final List<String> reasons;
  final String? message, optionLabel;
  final bool optionDefault;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _other = TextEditingController();
  String? _picked;
  late bool _option = widget.optionDefault;

  @override
  void dispose() {
    _other.dispose();
    super.dispose();
  }

  String get _reason =>
      _picked == otherReason ? _other.text.trim() : _picked ?? '';

  @override
  Widget build(BuildContext context) => AlertDialog(
        scrollable: true,
        title: Text(widget.title),
        content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.message != null) ...[
                Text(widget.message!),
                const SizedBox(height: AppSpace.md),
              ],
              for (final r in widget.reasons)
                InkWell(
                  onTap: () => setState(() => _picked = r),
                  child: Semantics(
                    selected: _picked == r,
                    button: true,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(children: [
                        Icon(
                            _picked == r
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                            color: AppColors.primary,
                            size: 22),
                        const SizedBox(width: AppSpace.md),
                        Expanded(child: Text(r)),
                      ]),
                    ),
                  ),
                ),
              if (_picked == otherReason)
                TextField(
                    controller: _other,
                    autofocus: true,
                    maxLength: 300,
                    decoration: const InputDecoration(labelText: 'Your reason'),
                    onChanged: (_) => setState(() {})),
              if (widget.optionLabel != null)
                SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(widget.optionLabel!),
                    value: _option,
                    onChanged: (v) => setState(() => _option = v)),
            ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(widget.cancelLabel)),
          FilledButton(
              onPressed: _reason.isEmpty
                  ? null
                  : () => Navigator.pop(
                      context, (reason: _reason, option: _option)),
              child: Text(widget.confirmLabel)),
        ],
      );
}
