/// What a request says about place, time and money (SRS 4.1.2,
/// BR-023, BR-035). The same limits are enforced in firestore.rules.
library;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/models.dart';
import '../widgets/widgets.dart' show pkr;

// ---- Place ---------------------------------------------------------

/// A shared point is rounded to 0.01 degree (about 1 km), so it never
/// identifies a house (NFR-PRI-008).
GeoPoint roundedPoint(double lat, double lng) =>
    GeoPoint((lat * 100).round() / 100, (lng * 100).round() / 100);

/// The part of a place that matched professionals may read.
Map<String, dynamic> sharedPlace(LocationPoint p) => {
      'location': {'areaLabel': p.areaLabel},
      'geo': roundedPoint(p.lat, p.lng),
    };

/// The exact place, stored in `requests/{id}/private/location`.
Map<String, dynamic> privatePlace(LocationPoint p, Object savedAt) => {
      'geo': GeoPoint(p.lat, p.lng),
      'address': p.address,
      'landmark': p.landmark,
      'areaLabel': p.areaLabel,
      'addressVerified': p.verified,
      'savedAt': savedAt,
    };

/// Opens the job in the phone's map application (FR-PRO-021).
Uri directionsUri(double lat, double lng) => Uri.https(
    'www.google.com', '/maps/dir/', {'api': '1', 'destination': '$lat,$lng'});

// ---- Time ----------------------------------------------------------

/// Lengths offered for an arrival window, in hours.
const scheduleWindowHours = [1, 2, 3, 4, 6];

/// [from] null means "as soon as possible".
Map<String, dynamic> scheduleFields(DateTime? from, int hours) => {
      'timing': from == null ? 'asap' : 'scheduled',
      'scheduledAt': from == null ? null : Timestamp.fromDate(from),
      'scheduledUntil': from == null
          ? null
          : Timestamp.fromDate(from.add(Duration(hours: hours))),
    };

String? scheduleError(DateTime? from, DateTime now) =>
    from != null && !from.isAfter(now)
        ? 'Choose a time that has not passed.'
        : null;

String _day(DateTime t) => '${t.day}/${t.month}/${t.year}';
String _time(DateTime t) =>
    '${t.hour % 12 == 0 ? 12 : t.hour % 12}:${t.minute.toString().padLeft(2, '0')} '
    '${t.hour < 12 ? 'AM' : 'PM'}';

String scheduleLabel(Map<String, dynamic> request) {
  final from = (request['scheduledAt'] as Timestamp?)?.toDate();
  if (from == null) return 'As soon as possible';
  final until = (request['scheduledUntil'] as Timestamp?)?.toDate();
  final start = '${_day(from)}, ${_time(from)}';
  if (until == null) return start;
  return _day(from) == _day(until)
      ? '$start to ${_time(until)}'
      : '$start to ${_day(until)}, ${_time(until)}';
}

// ---- Money ---------------------------------------------------------

String budgetLabel(Map<String, dynamic> request) {
  final v = request['proposedPrice'];
  return v is num && v > 0 ? pkr(v) : 'No budget given';
}

/// A blank budget is allowed; a stated one must be a whole amount.
({int? value, String? error}) parseBudget(String text) {
  if (text.trim().isEmpty) return (value: null, error: null);
  final v = int.tryParse(text.trim().replaceAll(',', ''));
  return v == null || v <= 0 || v > 100000000
      ? (
          value: null,
          error: 'Enter a whole amount in rupees, or leave it blank.'
        )
      : (value: v, error: null);
}

/// An indicative range that staff set for one service (FR-ADM-012).
class PriceGuide {
  const PriceGuide(this.min, this.max, this.unit);
  final int min, max;
  final String unit;
  String get label => '${pkr(min)} to ${pkr(max)} $unit'.trim();
}

/// The active guidance for [service], or null when none is configured:
/// the app then shows nothing (FR-CUS-017).
PriceGuide? priceGuideFor(
    Map<String, dynamic>? category, String service, DateTime now) {
  final guides = category?['priceGuides'];
  final g = guides is Map ? guides[service] : null;
  if (g is! Map) return null;
  final min = g['minPkr'], max = g['maxPkr'], from = g['from'];
  if (min is! num || max is! num || min <= 0 || max < min) return null;
  if (from is Timestamp && from.toDate().isAfter(now)) return null;
  return PriceGuide(min.toInt(), max.toInt(), '${g['unit'] ?? ''}');
}

String? priceGuideError(String min, String max, String unit) {
  final a = int.tryParse(min.trim()), b = int.tryParse(max.trim());
  if (a == null || b == null || a <= 0) return 'Enter both amounts in rupees.';
  if (b < a) return 'The highest price must not be below the lowest.';
  if (unit.trim().isEmpty)
    return 'Say what the price is for, such as per visit.';
  return null;
}

// ---- Form ----------------------------------------------------------

/// A message for each missing field; empty when the request is ready.
Map<String, String> requestDetailErrors({
  required String category,
  required String service,
  required String description,
  LocationPoint? location,
}) =>
    {
      if (category.isEmpty) 'category': 'Choose the trade you need.',
      if (service.isEmpty) 'service': 'Choose the service or problem.',
      if (description.trim().length < 5)
        'description': 'Describe the problem in at least 5 characters.',
      if (location == null) 'location': 'Choose where the work is.',
    };
