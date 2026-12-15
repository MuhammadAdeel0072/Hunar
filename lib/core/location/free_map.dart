import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// Free-map configuration: the single place to change tile providers.
///
/// Pilot/light use only: OpenStreetMap's standard tile layer
/// (tile.openstreetmap.org) is a community-funded service with no SLA and
/// access may be withdrawn for heavy use — it is NOT a production tile
/// backend. See docs/FREE_MAP_LOCATION.md for the provider research,
/// limits, and the future keyed-provider swap (e.g. CARTO with an API key:
/// change [freeMapTileUrlTemplate] and [freeMapAttribution] here only).
const freeMapTileUrlTemplate = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

/// Visible attribution required by the OSM tile usage policy. Shown on
/// every map surface; do not remove or hide it.
const freeMapAttribution = '© OpenStreetMap contributors';

/// Unique app identifier sent with tile requests, as the OSM tile usage
/// policy requires (no generic/library user agents).
const freeMapUserAgentPackageName = 'pk.hunarnearme.hunar_near_me';

/// OSM standard tiles are rendered up to zoom 19.
const freeMapMaxNativeZoom = 19;

/// Outcome of a one-shot current-location attempt. Location is always
/// optional: every non-granted outcome keeps the manual map fallback
/// (search / pan / move the pin). There is no background or continuous
/// location, and a fix is never uploaded by this code.
enum CurrentLocationOutcome {
  granted,
  serviceDisabled,
  denied,
  deniedForever,
  failure,
  timedOut,
}

/// Pure permission decision, testable without platform channels.
CurrentLocationOutcome currentLocationOutcome({
  required bool serviceEnabled,
  required LocationPermission permission,
}) {
  if (!serviceEnabled) return CurrentLocationOutcome.serviceDisabled;
  return switch (permission) {
    LocationPermission.denied => CurrentLocationOutcome.denied,
    LocationPermission.deniedForever => CurrentLocationOutcome.deniedForever,
    LocationPermission.unableToDetermine => CurrentLocationOutcome.failure,
    _ => CurrentLocationOutcome.granted,
  };
}

/// User-facing message for a non-granted [outcome], always ending with the
/// screen's manual fallback (e.g. 'Search for an area on the map instead.')
/// so the user is never dead-ended. Returns null for
/// [CurrentLocationOutcome.granted] (nothing to explain).
String? currentLocationMessage(
  CurrentLocationOutcome outcome, {
  required String manualFallback,
}) {
  return switch (outcome) {
    CurrentLocationOutcome.granted => null,
    CurrentLocationOutcome.serviceDisabled =>
      'Location services are off. $manualFallback',
    CurrentLocationOutcome.denied =>
      'Location permission is off. $manualFallback',
    CurrentLocationOutcome.deniedForever =>
      'Location permission is blocked. Enable it in Settings, or '
          '${manualFallback[0].toLowerCase()}${manualFallback.substring(1)}',
    CurrentLocationOutcome.failure =>
      'Current location not found. $manualFallback',
    CurrentLocationOutcome.timedOut =>
      'Finding your location timed out. Check location is on and '
          'allowed for this site, then try again. $manualFallback',
  };
}


/// Result of [fetchCurrentPosition]: a [position] only on
/// [CurrentLocationOutcome.granted].
class CurrentLocationResult {
  const CurrentLocationResult(this.outcome, [this.position]);
  final CurrentLocationOutcome outcome;
  final Position? position;
}

/// One-shot current position with enforced timeouts.
///
/// Regression fix: the screens previously awaited
/// `Geolocator.getCurrentPosition` (and, on web, `requestPermission`,
/// which itself requests a position) with NO time limit. When the
/// browser could not produce a fix — permission prompt ignored, desktop
/// with no GPS, high-accuracy fix never arriving — the future never
/// completed: the button spun/disabled forever and looked broken, with
/// no error ever shown. Every step here is bounded on the Dart side
/// (the web plugin's own timeout conversion cannot be relied on), a
/// high-accuracy timeout retries once at medium accuracy, and each
/// failure maps to a specific outcome for a clear message. The fix
/// stays on-device; nothing is uploaded or tracked continuously.
Future<CurrentLocationResult> fetchCurrentPosition({
  Future<bool> Function()? isServiceEnabled,
  Future<LocationPermission> Function()? checkPermission,
  Future<LocationPermission> Function()? requestPermission,
  Future<Position> Function(LocationAccuracy accuracy)? getPosition,
  Duration permissionTimeout = const Duration(seconds: 25),
  Duration fixTimeout = const Duration(seconds: 12),
}) async {
  final service = isServiceEnabled ?? Geolocator.isLocationServiceEnabled;
  final check = checkPermission ?? Geolocator.checkPermission;
  final request = requestPermission ?? Geolocator.requestPermission;
  final get = getPosition ??
      (accuracy) => Geolocator.getCurrentPosition(
          locationSettings:
              LocationSettings(accuracy: accuracy, timeLimit: fixTimeout));
  try {
    final serviceEnabled =
        await service().timeout(const Duration(seconds: 5));
    var perm = await check().timeout(const Duration(seconds: 5));
    if (serviceEnabled && perm == LocationPermission.denied) {
      perm = await request().timeout(permissionTimeout);
    }
    final outcome =
        currentLocationOutcome(serviceEnabled: serviceEnabled, permission: perm);
    if (outcome != CurrentLocationOutcome.granted) {
      return CurrentLocationResult(outcome);
    }
    try {
      final pos = await get(LocationAccuracy.high).timeout(fixTimeout);
      return CurrentLocationResult(CurrentLocationOutcome.granted, pos);
    } on TimeoutException {
      // Desktop browsers often never deliver a high-accuracy fix;
      // a medium-accuracy one usually arrives.
      final pos = await get(LocationAccuracy.medium).timeout(fixTimeout);
      return CurrentLocationResult(CurrentLocationOutcome.granted, pos);
    }
  } on TimeoutException {
    return const CurrentLocationResult(CurrentLocationOutcome.timedOut);
  } on PermissionDeniedException {
    return const CurrentLocationResult(CurrentLocationOutcome.deniedForever);
  } on LocationServiceDisabledException {
    return const CurrentLocationResult(CurrentLocationOutcome.serviceDisabled);
  } catch (_) {
    return const CurrentLocationResult(CurrentLocationOutcome.failure);
  }
}

/// The my-position marker is shown only after a successful fix — never at
/// the map centre or a default place, which would claim a position the
/// device never reported.
bool showCurrentLocationMarker(LatLng? myPosition) => myPosition != null;

/// Blue current-location dot with white ring and soft halo. Render this
/// only when [showCurrentLocationMarker] is true for a real fix.
class CurrentLocationMarker extends StatelessWidget {
  const CurrentLocationMarker({super.key});

  @override
  Widget build(BuildContext context) => Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [
                const Color(0xFF1A73E8).withValues(alpha: 0.28),
                const Color(0xFF1A73E8).withValues(alpha: 0.05),
              ]),
            ),
          ),
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: const Color(0xFF1A73E8),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: const [
                BoxShadow(blurRadius: 6, color: Color(0x44000000))
              ],
            ),
          ),
        ],
      );
}

/// Icon for the current-location button: a spinner while a one-shot fix is
/// in flight, otherwise the standard my-location glyph.
class CurrentLocationIcon extends StatelessWidget {
  const CurrentLocationIcon({super.key, required this.loading, this.color});

  final bool loading;
  final Color? color;

  @override
  Widget build(BuildContext context) => loading
      ? SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2.5, color: color),
        )
      : Icon(Icons.my_location, color: color);
}
