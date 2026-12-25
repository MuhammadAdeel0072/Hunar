import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../location/free_map.dart';
import '../models/models.dart';
import 'category_icons.dart';
import 'request_options.dart';
import 'support_contact.dart';

export 'support_contact.dart';

bool get firebaseReady => Firebase.apps.isNotEmpty;

final authStateProvider = StreamProvider<User?>((ref) => firebaseReady
    ? FirebaseAuth.instance.authStateChanges()
    : Stream.value(null));

/// The location the customer picked on the map (SRS FR-LOC).
final selectedLocationProvider = StateProvider<LocationPoint?>((ref) => null);
final requestDraftProvider =
    StateProvider<RequestDraft>((ref) => const RequestDraft());
final selectedCategoryProvider = StateProvider<String>((ref) => 'All');

// ---------------------------------------------------------------------------
// Live connection status (v5.1.8)
//
// Empty collections, query errors, rules refusals and plain offline must
// never collapse into one another (and never into sample/demo content).
// This probe makes one small server-only Firestore read (`categories`,
// readable signed-out) so the UI can honestly say "Connected to live
// server" only when the server actually answered, and show an
// offline/error state with retry when it did not.

enum ConnectionKind { connected, offline }

class ConnectionStatus {
  const ConnectionStatus({
    required this.kind,
    required this.signedIn,
    this.detail = '',
  });

  const ConnectionStatus.connected({required bool signedIn, String detail = ''})
      : this(
            kind: ConnectionKind.connected, signedIn: signedIn, detail: detail);

  const ConnectionStatus.offline({required bool signedIn, String detail = ''})
      : this(kind: ConnectionKind.offline, signedIn: signedIn, detail: detail);

  final ConnectionKind kind;
  final bool signedIn;

  /// Short machine-readable reason, e.g. an error code. Shown as a
  /// secondary line so a failure is never hidden behind one generic text.
  final String detail;

  bool get isConnected => kind == ConnectionKind.connected;

  String get headline => isConnected
      ? 'Connected to live server'
      : 'Offline — live data unavailable';

  String get subtitle {
    if (isConnected) {
      return signedIn
          ? 'Live workers, requests and chats come from the server.'
          : 'The server is reachable. Sign in to send requests and chat.';
    }
    return 'The live server could not be reached, so live data cannot '
        'be shown right now. Check your internet connection, then retry.';
  }
}

/// Runs the reachability probe. [ping] is injectable for tests; when it is
/// null Firebase never started, which is offline by definition. A
/// permission/unauthenticated answer still proves the server responded, so
/// it counts as connected (the failing screen shows its own named error).
Future<ConnectionStatus> probeConnection({
  required bool signedIn,
  required Future<void> Function()? ping,
}) async {
  if (ping == null) {
    return ConnectionStatus.offline(
        signedIn: signedIn, detail: 'Firebase is not started');
  }
  try {
    await ping();
    return ConnectionStatus.connected(signedIn: signedIn);
  } on FirebaseException catch (e) {
    if (e.code == 'permission-denied' || e.code == 'unauthenticated') {
      return ConnectionStatus.connected(
          signedIn: signedIn, detail: 'Server answered: ${e.code}');
    }
    return ConnectionStatus.offline(signedIn: signedIn, detail: e.code);
  } on TimeoutException {
    return ConnectionStatus.offline(signedIn: signedIn, detail: 'timeout');
  } catch (e) {
    return ConnectionStatus.offline(signedIn: signedIn, detail: '$e');
  }
}

/// Actual Firestore reachability + auth state. Re-probes when the signed-in
/// user changes; invalidate it (Retry buttons do) to probe again.
final connectionStatusProvider = FutureProvider<ConnectionStatus>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  final signedIn = user != null ||
      (firebaseReady && FirebaseAuth.instance.currentUser != null);
  return probeConnection(
    signedIn: signedIn,
    ping: firebaseReady
        ? () async {
            await FirebaseFirestore.instance
                .collection('categories')
                .limit(1)
                .get(const GetOptions(source: Source.server))
                .timeout(const Duration(seconds: 6));
          }
        : null,
  );
});

// ---------------------------------------------------------------------------
// Live workers

/// Pure filtering/ranking for approved workers, split out for tests.
///
/// Approved workers are listed even when their availability toggle is off
/// (the card shows "Busy"): hiding them made a live server with real but
/// busy workers look exactly like an empty backend, because a worker
/// document starts `available: false` and stays that way until the worker
/// flips the toggle after approval. Available workers rank first, then
/// nearest, then best rated. Category matching ignores case and stray
/// spaces so an admin-typed category still matches the worker's trade.
/// Discovery radius: only professionals within 10 km of the
/// customer's location are shown (owner decision 2026-12-15).
const discoveryRadiusKm = 10.0;

List<Worker> filterWorkers(
  List<Worker> all, {
  required String category,
  LocationPoint? loc,
}) =>
    searchWorkers(all,
        category: category,
        loc: loc,
        maxDistanceKm: loc == null ? null : discoveryRadiusKm);

/// Phase 4 discovery search/filter (FR-CUST-004/005, FR-MAP-004).
/// Pure and client-side over the bounded approved-workers stream: no
/// extra Firestore reads per keystroke and no full-text claim — keyword
/// matches name, categories, services, bio and coarse area. Only
/// approved professionals are discoverable; filters combine (AND).
List<Worker> searchWorkers(
  List<Worker> all, {
  String category = 'All',
  String query = '',
  bool availableOnly = false,
  double? minRating,
  int? maxFee,
  LocationPoint? loc,
  double? maxDistanceKm,
}) {
  final wanted = category.trim().toLowerCase();
  final q = query.trim().toLowerCase();
  final list = all.where((w) {
    if (!w.isDiscoverable) return false;
    if (wanted != 'all' &&
        !w.allCategories.any((c) => c.trim().toLowerCase() == wanted)) {
      return false;
    }
    if (availableOnly && !w.available) return false;
    if (minRating != null && w.rating < minRating) return false;
    if (maxFee != null && w.baseFee > maxFee) return false;
    if (q.isNotEmpty) {
      final haystack = [
        w.name,
        w.service,
        w.areaLabel,
        w.bio,
        ...w.allCategories,
        ...w.services,
      ].join(' ').toLowerCase();
      if (!haystack.contains(q)) return false;
    }
    return true;
  }).toList();
  if (loc != null) {
    for (final w in list) {
      w.distanceKm = (w.lat == 0 && w.lng == 0)
          ? null
          : Geolocator.distanceBetween(loc.lat, loc.lng, w.lat, w.lng) / 1000;
    }
    // Worker's service radius must contain the point; the customer
    // 10 km cap applies on top. With a cap set, a worker with no
    // known base point cannot be proven inside it, so is excluded.
    list.removeWhere((w) =>
        (maxDistanceKm != null &&
            (w.distanceKm == null || w.distanceKm! > maxDistanceKm)) ||
        (w.distanceKm != null && w.distanceKm! > w.radiusKm));
  }
  list.sort((a, b) {
    // With a location, nearest first; availability/rating break ties.
    if (loc != null) {
      final byDistance = (a.distanceKm ?? 999).compareTo(b.distanceKm ?? 999);
      if (byDistance != 0) return byDistance;
    }
    if (a.available != b.available) return a.available ? -1 : 1;
    return b.rating.compareTo(a.rating);
  });
  return list;
}

/// Location-permission decision (FR-MAP-001), pure for tests. Location
/// is always optional: every non-granted outcome keeps manual search.
enum LocationAccess { granted, denied, deniedForever, serviceDisabled }

LocationAccess locationAccess({
  required bool serviceEnabled,
  required LocationPermission permission,
}) {
  return switch (currentLocationOutcome(
      serviceEnabled: serviceEnabled, permission: permission)) {
    CurrentLocationOutcome.serviceDisabled => LocationAccess.serviceDisabled,
    CurrentLocationOutcome.denied => LocationAccess.denied,
    CurrentLocationOutcome.deniedForever => LocationAccess.deniedForever,
    // Granted, and unable-to-determine (treated as failure by the map
    // screens' message logic; discovery simply proceeds without a fix).
    _ => LocationAccess.granted,
  };
}

/// Live approved workers from Firestore (SRS FR-SRCH-01..03).
///
/// A stream, not a one-shot fetch: a worker approved while the app is open
/// appears without restarting or re-entering the screen. Single-field query
/// + client-side filtering/sort: no composite index is required, so a
/// freshly deployed backend does not fail this list with
/// FAILED_PRECONDITION. The rules allow reading approved workers, so this
/// query is permitted signed-in or signed-out.
///
/// An empty first snapshot from the local cache is held briefly for the
/// server snapshot, so a live list does not flash an empty state on every
/// cold start; if the server never answers (genuinely offline) the empty
/// list is emitted and the UI shows its empty/offline state with retry.
/// Cached real workers are emitted at once — they are real data. When
/// Firebase never started this is an error, not an empty list, so the UI
/// cannot mistake "not configured" for "no workers yet". No demo/seed
/// workers are ever substituted.
final workersProvider =
    StreamProvider.family<List<Worker>, String>((ref, category) {
  if (!firebaseReady) {
    return Stream.error(
        StateError('Live workers unavailable: Firebase is not started'));
  }
  final loc = ref.watch(selectedLocationProvider);
  final controller = StreamController<List<Worker>>();
  var serverConfirmed = false;
  Timer? holdEmpty;
  final sub = FirebaseFirestore.instance
      .collection('workers')
      .where('status', isEqualTo: 'approved')
      .limit(200)
      .snapshots(includeMetadataChanges: true)
      .listen(
    (snap) {
      final workers = filterWorkers(
          // Without an approved trade there is nothing to offer yet.
          snap.docs
              .map(Worker.fromDoc)
              .where((w) => w.service.isNotEmpty)
              .toList(),
          category: category,
          loc: loc);
      if (!snap.metadata.isFromCache) {
        serverConfirmed = true;
        holdEmpty?.cancel();
        if (!controller.isClosed) controller.add(workers);
      } else if (workers.isNotEmpty || serverConfirmed) {
        if (!controller.isClosed) controller.add(workers);
      } else {
        holdEmpty ??= Timer(const Duration(seconds: 5), () {
          if (!controller.isClosed) controller.add(const []);
        });
      }
    },
    onError: (Object e, StackTrace s) {
      holdEmpty?.cancel();
      if (!controller.isClosed) controller.addError(e, s);
    },
  );
  ref.onDispose(() {
    holdEmpty?.cancel();
    sub.cancel();
    controller.close();
  });
  return controller.stream;
});

/// Live category names from Firestore `categories` (admin editable, SRS
/// FR-CAT-001..004). Empty means none are configured yet and callers must
/// show an empty state — there is no bundled fallback list. When Firebase
/// never started this is an error, not an empty list. Ordered by the
/// admin `sortOrder` field when present.
final categoriesProvider = StreamProvider<List<String>>((ref) {
  if (!firebaseReady) {
    return Stream.error(
        StateError('Live categories unavailable: Firebase is not started'));
  }
  return FirebaseFirestore.instance
      .collection('categories')
      .where('active', isEqualTo: true)
      .limit(200) // bounded (Stage 4); catalogue is admin-curated
      .snapshots()
      .map((s) {
    final rows = s.docs
        .map((d) => (
              name: ((d.data()['name'] as String?) ?? '').trim(),
              order: (d.data()['sortOrder'] as num?)?.toInt() ?? 999,
            ))
        .where((r) => r.name.isNotEmpty)
        .toList()
      ..sort((a, b) {
        final byOrder = a.order.compareTo(b.order);
        return byOrder != 0 ? byOrder : a.name.compareTo(b.name);
      });
    return rows.map((r) => r.name).toList();
  });
});

/// Live category documents by lower-cased name (price guidance).
final categoryDataProvider =
    StreamProvider<Map<String, Map<String, dynamic>>>((ref) {
  if (!firebaseReady) return Stream.value(const {});
  return FirebaseFirestore.instance
      .collection('categories')
      .where('active', isEqualTo: true)
      .limit(200)
      .snapshots()
      .map((s) => {
            for (final d in s.docs)
              '${d.data()['name'] ?? ''}'.trim().toLowerCase(): d.data(),
          });
});

/// Live admin-managed "What do you need?" sub-options per category
/// name (lower-cased key). A null value means the category doc has
/// no `subOptions` field yet (seeded default applies); an empty
/// list means Admin saved none (generic "Other" applies).
final categorySubOptionsProvider =
    StreamProvider<Map<String, List<String>?>>((ref) {
  if (!firebaseReady) return Stream.value(const {});
  return FirebaseFirestore.instance
      .collection('categories')
      .where('active', isEqualTo: true)
      .limit(200)
      .snapshots()
      .map((s) {
    final out = <String, List<String>?>{};
    for (final d in s.docs) {
      final data = d.data();
      final name = ((data['name'] as String?) ?? '').trim().toLowerCase();
      if (name.isEmpty || out.containsKey(name)) continue;
      out[name] = data.containsKey('subOptions')
          ? sanitizeSubOptions(data['subOptions'])
          : null;
    }
    return out;
  });
});

/// Live Admin-chosen category icons (name lower-cased -> stored icon
/// key). Empty/missing means keyword fallback via [categoryIconFor].
final categoryIconsProvider = StreamProvider<Map<String, String>>((ref) {
  if (!firebaseReady) return Stream.value(const {});
  return FirebaseFirestore.instance
      .collection('categories')
      .where('active', isEqualTo: true)
      .limit(200)
      .snapshots()
      .map((s) {
    final out = <String, String>{};
    for (final d in s.docs) {
      final data = d.data();
      final name = ((data['name'] as String?) ?? '').trim().toLowerCase();
      final icon = data['icon'];
      if (name.isEmpty || out.containsKey(name)) continue;
      if (icon is String && isValidCategoryIconKey(icon) && icon.isNotEmpty) {
        out[name] = icon;
      }
    }
    return out;
  });
});

/// Admin-configured popular areas (`settings/popularAreas`), live.
/// Empty means none configured; no hardcoded areas are substituted.
final popularAreasProvider = StreamProvider<Map<String, LatLng>>((ref) {
  if (!firebaseReady) {
    return Stream.error(
        StateError('Live areas unavailable: Firebase is not started'));
  }
  return FirebaseFirestore.instance
      .collection('settings')
      .doc('popularAreas')
      .snapshots()
      .map((doc) {
    final raw = doc.data()?['areas'];
    final rows = raw is List
        ? raw.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList()
        : <Map<String, dynamic>>[];
    rows.sort((a, b) => ((a['sortOrder'] as num?) ?? 999)
        .compareTo((b['sortOrder'] as num?) ?? 999));
    return {
      for (final r in rows)
        if ((r['name'] as String?)?.trim().isNotEmpty == true &&
            r['lat'] is num &&
            r['lng'] is num)
          (r['name'] as String).trim(): LatLng(
              (r['lat'] as num).toDouble(), (r['lng'] as num).toDouble()),
    };
  });
});

/// Admin-editable Help & support number (`settings/support`), live.
/// Missing doc / invalid data / Firebase not started -> built-in
/// fallback number, so Help never shows a blank contact.
final supportContactProvider = StreamProvider<SupportContact>((ref) {
  if (!firebaseReady) return Stream.value(SupportContact.fallback);
  return FirebaseFirestore.instance
      .collection('settings')
      .doc('support')
      .snapshots()
      .map((doc) => SupportContact.fromMap(doc.data()))
      .handleError((_) => SupportContact.fallback);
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
  // Re-resolve on every account switch: cached claims from a previous
  // Admin sign-in must never gate screens for a Worker/Customer token
  // (that mismatch surfaced as Firestore permission-denied in Admin).
  final u = ref.watch(authStateProvider).valueOrNull ??
      FirebaseAuth.instance.currentUser;
  if (u == null) return null;
  final t = await u.getIdTokenResult(true);
  return t.claims;
});
