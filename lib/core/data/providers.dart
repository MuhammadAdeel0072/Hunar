import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../models/models.dart';

bool get firebaseReady => Firebase.apps.isNotEmpty;

final authStateProvider = StreamProvider<User?>((ref) => firebaseReady
    ? FirebaseAuth.instance.authStateChanges()
    : Stream.value(null));

/// The location the customer picked on the map (SRS FR-LOC).
final selectedLocationProvider = StateProvider<LocationPoint?>((ref) => null);
final requestDraftProvider =
    StateProvider<RequestDraft>((ref) => const RequestDraft());
final selectedCategoryProvider = StateProvider<String>((ref) => 'All');

/// Eligibility first (approved + available + radius contains the point), distance second (Haversine),
/// ranking third (SRS FR-SRCH-01..03). For 10,000+ workers move this to a geohash query / Cloud Function.
final workersProvider =
    FutureProvider.family<List<Worker>, String>((ref, category) async {
  if (!firebaseReady) return const [];
  final loc = ref.watch(selectedLocationProvider);
  // Single-field query + client-side filtering/sort: no composite index is
  // required, so a freshly deployed backend does not fail this list with
  // FAILED_PRECONDITION (v5.1.1).
  final snap = await FirebaseFirestore.instance
      .collection('workers')
      .where('status', isEqualTo: 'approved')
      .limit(200)
      .get()
      .timeout(const Duration(seconds: 8));
  final list = snap.docs
      .map(Worker.fromDoc)
      .where((w) =>
          w.available && (category == 'All' || w.service == category))
      .toList();
  if (loc != null) {
    for (final w in list) {
      w.distanceKm = (w.lat == 0 && w.lng == 0)
          ? null
          : Geolocator.distanceBetween(loc.lat, loc.lng, w.lat, w.lng) / 1000;
    }
    list.removeWhere((w) => w.distanceKm != null && w.distanceKm! > w.radiusKm);
    list.sort((a, b) => (a.distanceKm ?? 999).compareTo(b.distanceKm ?? 999));
  }
  return list;
});

/// Live category names from Firestore `categories` (admin editable, SRS
/// FR-CAT-02); empty when none are seeded yet, callers fall back to the
/// bundled list.
final categoriesProvider = StreamProvider<List<String>>((ref) {
  if (!firebaseReady) return Stream.value(const []);
  return FirebaseFirestore.instance
      .collection('categories')
      .where('active', isEqualTo: true)
      .snapshots()
      .map((s) => s.docs
          .map((d) => (d.data()['name'] as String?) ?? '')
          .where((n) => n.isNotEmpty)
          .toList());
});

/// Signed-in user's profile document (`users/{uid}`), live.
final myProfileProvider = StreamProvider<Map<String, dynamic>?>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (!firebaseReady || user == null) return Stream.value(null);
  return FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .snapshots()
      .map((d) => d.data());
});

/// Admin role comes from a Firebase custom claim set by Cloud Functions, never from the client.
final adminClaimsProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  if (!firebaseReady) return null;
  final u = FirebaseAuth.instance.currentUser;
  if (u == null) return null;
  final t = await u.getIdTokenResult(true);
  return t.claims;
});
