import 'package:flutter/material.dart';

/// Confirmation before switching actor side (customer <-> worker),
/// so an accidental tap on "Switch to worker" does not switch
/// instantly. Returns true only when the user taps Switch.
Future<bool> confirmSideSwitch(BuildContext context, String side) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text('Switch to $side?'),
      content: Text('Do you want to go to $side side?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Switch'),
        ),
      ],
    ),
  );
  return result ?? false;
}
