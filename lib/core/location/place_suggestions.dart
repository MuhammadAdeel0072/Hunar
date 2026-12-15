import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Google-Maps-style location suggestions (v5.1.1), Nominatim-backed.
///
/// Usage-policy compliance (https://operations.osmfoundation.org/policies/nominatim/):
/// - Debounced ~450 ms, minimum 3 characters: no autocomplete hammering.
/// - In-memory cache per query+centre; stale responses are discarded via a
///   generation counter, so slow replies never overwrite newer typing.
/// - Valid User-Agent identifying the app; Pakistan-biased
///   (countrycodes=pk + viewbox around the map centre, bounded=0 so places
///   elsewhere in Pakistan still appear).
/// - Results are for place selection only; manual pin drop always remains
///   available offline (FR-LOC-06).

class PlaceSuggestion {
  const PlaceSuggestion({
    required this.name,
    required this.address,
    required this.point,
    this.type = '',
    this.distanceKm,
  });
  final String name, address, type;
  final LatLng point;
  final double? distanceKm;

  Map<String, dynamic> toJson() => {
        'name': name,
        'address': address,
        'lat': point.latitude,
        'lng': point.longitude,
        'type': type,
      };
  factory PlaceSuggestion.fromJson(Map<String, dynamic> j) => PlaceSuggestion(
        name: j['name'] as String? ?? '',
        address: j['address'] as String? ?? '',
        point:
            LatLng((j['lat'] as num).toDouble(), (j['lng'] as num).toDouble()),
        type: j['type'] as String? ?? '',
      );
}

typedef SuggestionFetcher = Future<String> Function(Uri uri);

Future<String> _defaultFetch(Uri uri) async {
  final res = await http.get(uri, headers: const {
    'User-Agent': 'HunarNearMe/5.1.1 (pk.hunarnearme.hunar_near_me)',
    'Accept-Language': 'en',
  }).timeout(const Duration(seconds: 8));
  if (res.statusCode != 200) {
    throw StateError('Nominatim HTTP ${res.statusCode}');
  }
  return res.body;
}

class PlaceSuggestionService {
  PlaceSuggestionService({SuggestionFetcher? fetcher})
      : _fetch = fetcher ?? _defaultFetch;
  final SuggestionFetcher _fetch;
  final Map<String, List<PlaceSuggestion>> _cache = {};

  Uri buildUri(String query, LatLng centre) {
    const d = 0.35; // ~35 km viewbox around the map centre (bias, not bound)
    return Uri.https('nominatim.openstreetmap.org', '/search', {
      'q': query,
      'format': 'jsonv2',
      'countrycodes': 'pk',
      'addressdetails': '1',
      'limit': '7',
      'viewbox':
          '${centre.longitude - d},${centre.latitude + d},${centre.longitude + d},${centre.latitude - d}',
      'bounded': '0',
    });
  }

  Future<List<PlaceSuggestion>> search(String query, LatLng centre) async {
    final q = query.trim();
    if (q.length < 3) return const [];
    final key =
        '${q.toLowerCase()}@${centre.latitude.toStringAsFixed(2)},${centre.longitude.toStringAsFixed(2)}';
    final cached = _cache[key];
    if (cached != null) return cached;
    final body = await _fetch(buildUri(q, centre));
    final raw = jsonDecode(body) as List;
    final results = <PlaceSuggestion>[];
    for (final item in raw.whereType<Map>()) {
      final m = item.cast<String, dynamic>();
      final lat = double.tryParse('${m['lat']}');
      final lng = double.tryParse('${m['lon']}');
      if (lat == null || lng == null) continue;
      final display = (m['display_name'] as String? ?? '').trim();
      final addr = (m['address'] as Map?)?.cast<String, dynamic>() ?? const {};
      final name = (m['name'] as String?)?.trim().isNotEmpty == true
          ? (m['name'] as String).trim()
          : display.split(',').first.trim();
      final rest = display.contains(',')
          ? display.substring(display.indexOf(',') + 1).trim()
          : '';
      results.add(PlaceSuggestion(
        name: name,
        address: rest.isNotEmpty
            ? rest
            : [addr['suburb'], addr['city'], addr['state']]
                .where((e) => e != null && '$e'.isNotEmpty)
                .join(', '),
        point: LatLng(lat, lng),
        type: (m['type'] as String?) ?? (m['class'] as String?) ?? '',
        distanceKm: Geolocator.distanceBetween(
                centre.latitude, centre.longitude, lat, lng) /
            1000,
      ));
    }
    _cache[key] = results;
    return results;
  }
}

/// Reverse geocode via Nominatim (works on web, unlike platform
/// geocoding). Returns null on any failure; coordinates are kept by
/// the caller and manual entry is offered — never fabricate.
Future<({String address, String area})?> reverseGeocode(
    LatLng point, {SuggestionFetcher? fetcher}) async {
  try {
    final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
      'lat': '${point.latitude}', 'lon': '${point.longitude}',
      'format': 'jsonv2', 'addressdetails': '1', 'zoom': '18',
    });
    final m = (jsonDecode(await (fetcher ?? _defaultFetch)(uri)) as Map)
        .cast<String, dynamic>();
    return parseReverseGeocode(m);
  } catch (_) { return null; }
}

({String address, String area})? parseReverseGeocode(Map<String,dynamic> m) {
  final display = (m['display_name'] as String? ?? '').trim();
  if (display.isEmpty) return null;
  final a = (m['address'] as Map?)?.cast<String,dynamic>() ?? const {};
  final area = [a['suburb'],a['neighbourhood'],a['city'],a['town'],a['village']]
      .where((e)=>e!=null && '$e'.isNotEmpty).map((e)=>'$e').firstOrNull ?? '';
  return (address: display, area: area);
}

/// Address saved for a pin: geocoded wins, else user's manual text,
/// else empty (coordinates still saved, unverified).
String resolveLocationAddress({required String geocoded, required String manual}) =>
    geocoded.trim().isNotEmpty ? geocoded.trim() : manual.trim();

/// Debounces typing and guarantees only the latest query's result is
/// delivered (stale responses are dropped).
class SuggestionDebouncer {
  SuggestionDebouncer({this.delay = const Duration(milliseconds: 450)});
  final Duration delay;
  Timer? _timer;
  int _generation = 0;

  void run(Future<void> Function(int generation) task) {
    _timer?.cancel();
    final gen = ++_generation;
    _timer = Timer(delay, () {
      if (gen == _generation) task(gen);
    });
  }

  bool isCurrent(int generation) => generation == _generation;
  void cancel() {
    _timer?.cancel();
    _generation++;
  }
}

/// Recent place searches, persisted on-phone (Google Maps "recent" rows).
class RecentPlaces {
  static const _key = 'hunar_recent_places_v1';
  static const _max = 5;

  static Future<List<PlaceSuggestion>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getStringList(_key) ?? const [];
      return raw
          .map((e) => PlaceSuggestion.fromJson(
              (jsonDecode(e) as Map).cast<String, dynamic>()))
          .toList();
    } catch (e) {
      debugPrint('RecentPlaces load failed: $e');
      return const [];
    }
  }

  static Future<void> add(PlaceSuggestion place) async {
    try {
      final existing = await load();
      final next = [
        place,
        ...existing.where((p) =>
            p.name != place.name ||
            (p.point.latitude - place.point.latitude).abs() > 0.001),
      ].take(_max).toList();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
          _key, next.map((p) => jsonEncode(p.toJson())).toList());
    } catch (e) {
      debugPrint('RecentPlaces save failed: $e');
    }
  }
}
