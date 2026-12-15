# Free Map & Current Location

Branch `fix/hunar-lib-test-stabilization`. No paid maps, no API key, no
billing. Map surfaces: map search (`lib/features/home/map_search_screen.dart`),
location picker (`lib/features/location/location_picker.dart`), and the chat
shared-location map card (`lib/features/chat/chat_screens.dart`), all on
`flutter_map` 7 + `geolocator` 14 (unchanged versions).

## Provider research (why the tiles changed)

- **CARTO basemaps (previous tiles) now require an API key.** The old keyless
  `basemaps.cartocdn.com` Voyager URLs are no longer a sustainable free
  option. CARTO's free tier is generous (reported as ~5M tile requests/month
  non-commercial, ~1M commercial, with attribution), but it needs an account
  and a key, so it is a **future manual-config option**, not something to
  ship keyless or with a key pasted into the repo.
- **Esri World Imagery satellite layer removed.** Its free production terms
  for a commercial app were never verified (see `docs/SDA_HUNAR.md`), so the
  satellite layer and its toggles are gone rather than shipped on assumed
  terms. The rest of the map UI (search, chips, pins, zoom, sheet, centre
  pin) is preserved.
- **OpenStreetMap standard tiles (`tile.openstreetmap.org`) are the current
  free layer — pilot/light use only.** They are a community-funded service
  run for the OSM project, not a production tile backend:
  - Visible attribution **"© OpenStreetMap contributors"** is required and
    is shown on every map surface. Do not remove or hide it.
  - Requests must identify the app with a unique user agent; the app sends
    `userAgentPackageName: pk.hunarnearme.hunar_near_me` on every tile
    layer.
  - Light, normal in-app browsing only: **no bulk downloading, no offline
    tile packs, no pre-seeding/scraping, no heavy automated use.** Rely on
    `flutter_map`'s normal tile caching; do not add cache-busting.
  - **No SLA.** Tiles may be slow, unavailable, or access may be withdrawn
    (heavy users can be blocked) without notice. The app must keep working
    when tiles fail: search, worker list, pin selection and confirm do not
    depend on tiles loading.
  - Before any public/commercial-scale launch, move to a keyed or
    self-hosted provider (below). This is an owner decision, not a code
    blocker for the pilot.

## Single shared config (future provider swap)

All tile settings live in `lib/core/location/free_map.dart`:

| Constant | Current value |
|---|---|
| `freeMapTileUrlTemplate` | `https://tile.openstreetmap.org/{z}/{x}/{y}.png` |
| `freeMapAttribution` | `© OpenStreetMap contributors` |
| `freeMapUserAgentPackageName` | `pk.hunarnearme.hunar_near_me` |
| `freeMapMaxNativeZoom` | `19` |

To swap providers later (e.g. CARTO with a free-tier API key, another keyed
OSM tile host, or self-hosted tiles), change the URL template and
attribution in that one file, keep the unique user agent, and re-check the
new provider's attribution/usage terms. No screen code changes needed. Any
API key must come from the owner's provider account through the normal
secret/config route — never commit a real key to the repo.

## Current location behaviour

- Clear **Current location** button (`Icons.my_location`, tooltip
  "Current location") on map search and the location picker; a spinner
  replaces the icon while a fix is in flight and the button is disabled
  until it finishes.
- **One-shot only:** tapping calls `Geolocator.getCurrentPosition` once.
  No background location, no continuous stream, no location upload from
  these screens — the fix only recentres the map / moves the picker.
- The blue my-position marker (`CurrentLocationMarker`) is shown **only
  after a successful fix**, at the reported position. (Previously a dot was
  always drawn at the map centre, implying a position the device never
  reported.) In the picker the centre pin remains the chosen point; the
  blue dot is separate.
- Permission/service handling (pure logic in `free_map.dart`:
  `currentLocationOutcome` + `currentLocationMessage`, unit-tested):
  - Location services off → "Location services are off. …" + manual
    fallback.
  - Permission denied → "Location permission is off. …" + manual fallback.
  - Permission denied forever → "Location permission is blocked. Enable it
    in Settings, or …" + manual fallback.
  - Fix failure/timeout → "Current location not found. …" + manual
    fallback.
  - Manual fallback is always preserved: search for an area/place, pan and
    zoom, or move the pin. Location is never required to use the map.
- Platform declarations: Android already declares fine + coarse location
  (no background location). iOS now declares
  `NSLocationWhenInUseUsageDescription` in `ios/Runner/Info.plist`
  (when-in-use only; no always/background keys).

## Manual configuration / owner steps

1. Nothing to configure for the pilot: no key, no account, no billing.
2. Before public launch, choose a production tile provider (keyed CARTO
   free tier is one candidate) and swap the two constants above; verify
   attribution wording against that provider's terms.
3. On a real device, verify: permission prompt text, denied /
   denied-forever / services-off messages, spinner, marker appearing only
   after a fix, and attribution visible on all three map surfaces. (VM
   tests cover the logic and widgets; GPS itself needs hardware.)

## Tests

`test/free_map_location_test.dart` — shared tile config and single-source
URL, no CARTO/Esri/subdomain remnants, permission-state outcomes and
messages with manual fallback, marker-only-after-fix logic, button
icon/spinner/tooltip, attribution, no satellite toggle, iOS/Android
declarations, one-shot-only API guard. `test/phase4_discovery_test.dart`
regression updated for the shared helper. Map goldens were **not**
regenerated (button/marker/toggle changes will diff against the old
goldens until the owner approves regeneration).
