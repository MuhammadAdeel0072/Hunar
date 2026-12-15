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

/// Confirmation before converting a customer account into a worker
/// ("Convert into worker" / "Become a worker"), so an accidental tap
/// does not add the worker role or jump to the worker side instantly.
/// Returns true only when the user taps Convert.
Future<bool> confirmConvertToWorker(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Convert into worker?'),
      content: const Text(
          'Do you want to convert this account into a worker and go to '
          'worker side?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Convert'),
        ),
      ],
    ),
  );
  return result ?? false;
}
