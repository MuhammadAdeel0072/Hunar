import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../models/models.dart';

final authStateProvider = StreamProvider<User?>((ref) => FirebaseAuth.instance.authStateChanges());

/// The location the customer picked on the map (SRS FR-LOC).
final selectedLocationProvider = StateProvider<LocationPoint?>((ref) => null);
final requestDraftProvider = StateProvider<RequestDraft>((ref) => const RequestDraft());
final selectedCategoryProvider = StateProvider<String>((ref) => 'Electrician');

/// Eligibility first (approved + available + radius contains the point), distance second (Haversine),
/// ranking third (SRS FR-SRCH-01..03). For 10,000+ workers move this to a geohash query / Cloud Function.
final workersProvider =
    FutureProvider.family<List<Worker>, String>((ref, category) async {
  final loc = ref.watch(selectedLocationProvider);
  final snap = await FirebaseFirestore.instance
      .collection('workers')
      .where('status', isEqualTo: 'approved')
      .where('mainTrade', isEqualTo: category)
      .where('available', isEqualTo: true)
      .limit(100)
      .get();
  final list = snap.docs
      .where((doc) => doc.data()['base'] is GeoPoint)
      .map(Worker.fromDoc)
      .where((worker) => worker.available)
      .toList();
  if (loc != null) {
    for (final w in list) {
      w.distanceKm =
          Geolocator.distanceBetween(loc.lat, loc.lng, w.lat, w.lng) / 1000;
    }
    list.removeWhere((w) => w.distanceKm! > w.radiusKm);
    list.sort((a, b) => a.distanceKm!.compareTo(b.distanceKm!));
  }
  return list;
});

/// Admin role comes from a Firebase custom claim set by Cloud Functions, never from the client.
final adminClaimsProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final u = FirebaseAuth.instance.currentUser;
  if (u == null) return null;
  final t = await u.getIdTokenResult(true);
  return t.claims;
});
