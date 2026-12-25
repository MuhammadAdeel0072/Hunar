import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_config.dart';
import 'data/providers.dart' show authStateProvider, firebaseReady;
import 'widgets/states.dart';

List<int>? _parts(String? version) {
  final parts = [
    for (final p in (version ?? '').trim().split('+').first.split('.'))
      int.tryParse(p)
  ];
  return parts.contains(null) ? null : parts.cast<int>();
}

/// True when [installed] is older than [minimum]. An empty or unreadable
/// setting never locks people out.
bool versionBelow(String installed, String? minimum) {
  final a = _parts(installed), b = _parts(minimum);
  if (a == null || b == null) return false;
  for (var i = 0; i < b.length || i < a.length; i++) {
    final x = i < a.length ? a[i] : 0, y = i < b.length ? b[i] : 0;
    if (x != y) return x < y;
  }
  return false;
}

/// `settings/system.minAppVersion`, set in the Admin system settings.
/// Only signed-in people can read it.
final minAppVersionProvider = StreamProvider<String?>((ref) {
  if (!firebaseReady || ref.watch(authStateProvider).valueOrNull == null) {
    return Stream.value(null);
  }
  return FirebaseFirestore.instance
      .doc('settings/system')
      .snapshots()
      .map((d) => d.data()?['minAppVersion'] as String?);
});

/// Stops versions that the current rules no longer support from failing
/// one action at a time.
class UpdateGate extends ConsumerWidget {
  const UpdateGate({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final minimum = ref.watch(minAppVersionProvider).valueOrNull;
    if (!versionBelow(AppConfig.appVersion, minimum)) return child;
    return const Scaffold(
      body: SafeArea(
        child: FriendlyEmpty(
          icon: Icons.system_update_outlined,
          title: 'Please update Hunar',
          subtitle: 'This version is no longer supported. Install the latest '
              'version to continue. Your account and bookings are safe.',
        ),
      ),
    );
  }
}
