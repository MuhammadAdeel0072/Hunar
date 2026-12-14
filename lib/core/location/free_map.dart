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
  };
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
