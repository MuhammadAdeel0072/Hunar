import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/trade_approval.dart';

/// A point on the map with an address (SRS FR-LOC-05). Not a fixed list.
class LocationPoint {
  const LocationPoint(
      {required this.lat,
      required this.lng,
      this.address = '',
      this.areaLabel = '',
      this.landmark = '',
      this.verified = true});
  final double lat, lng;
  final String address, areaLabel, landmark;
  final bool verified;
  LocationPoint copyWith(
          {String? address,
          String? areaLabel,
          String? landmark,
          bool? verified}) =>
      LocationPoint(
          lat: lat,
          lng: lng,
          address: address ?? this.address,
          areaLabel: areaLabel ?? this.areaLabel,
          landmark: landmark ?? this.landmark,
          verified: verified ?? this.verified);
  Map<String, dynamic> toMap() => {
        'geo': GeoPoint(lat, lng),
        'address': address,
        'areaLabel': areaLabel,
        'landmark': landmark,
        'addressVerified': verified,
        'savedAt': FieldValue.serverTimestamp(),
      };
}

class Worker {
  Worker(
      {required this.id,
      required this.name,
      required this.service,
      required this.areaLabel,
      required this.rating,
      required this.reviewCount,
      required this.baseFee,
      required this.lat,
      required this.lng,
      required this.radiusKm,
      required this.available,
      required this.verified,
      this.photoUrl,
      this.photoData,
      this.categories = const [],
      this.status = 'approved',
      this.experienceYears = 0,
      this.bio = '',
      this.services = const []});
  final String id, name, service, areaLabel;
  final double rating, lat, lng, radiusKm;
  final int reviewCount, baseFee;
  final bool available, verified;
  final String? photoUrl;

  /// Synced profile photo (base64 JPEG data URI, v5.1.11).
  final String? photoData;

  /// Phase 3 multi-category selection; [service] stays the primary trade.
  final List<String> categories;
  final String status;
  final int experienceYears;
  final String bio;
  final List<String> services;
  bool get isDiscoverable => status == 'approved';
  List<String> get allCategories => [
        ...categories,
        if (service.trim().isNotEmpty &&
            !categories.any(
                (c) => c.trim().toLowerCase() == service.trim().toLowerCase()))
          service,
      ];
  double? distanceKm; // filled by the client (Haversine, approximate)
  Worker copyWith({double? lat, double? lng, String? areaLabel}) => Worker(
      id: id,
      name: name,
      service: service,
      areaLabel: areaLabel ?? this.areaLabel,
      rating: rating,
      reviewCount: reviewCount,
      baseFee: baseFee,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      radiusKm: radiusKm,
      available: available,
      verified: verified,
      photoUrl: photoUrl,
      photoData: photoData,
      categories: categories,
      status: status,
      experienceYears: experienceYears,
      bio: bio,
      services: services);
  factory Worker.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? const <String, dynamic>{};
    final g =
        m['base'] is GeoPoint ? m['base'] as GeoPoint : const GeoPoint(0, 0);
    return Worker(
        id: d.id,
        name: m['displayName'] ?? '',
        service: shownTrade(m),
        areaLabel: m['areaLabel'] ?? '',
        rating: (m['ratingAvg'] ?? 0).toDouble(),
        reviewCount: (m['reviewCount'] ?? 0).toInt(),
        baseFee: (m['baseFee'] ?? 0).toInt(),
        // Discovery privacy (FR-MAP-003/005): coarsen the base point to a
        // ~1 km grid so pins/distances never reveal the exact base.
        lat: (g.latitude * 100).round() / 100,
        lng: (g.longitude * 100).round() / 100,
        radiusKm: (m['radiusKm'] ?? 10).toDouble(),
        available: m['available'] ?? false,
        verified: m['identityCheck'] != null,
        photoUrl: m['photoUrl'] as String?,
        photoData: m['photoData'] as String?,
        // Approved trades only: a waiting one is not shown or found.
        categories: approvedTradesOf(m).where((t) => worksInTrade(m, t)).toList(),
        status: m['status'] as String? ?? '',
        experienceYears: (m['experienceYears'] as num?)?.toInt() ?? 0,
        bio: m['bio'] as String? ?? '',
        services: ((m['services'] as List?) ?? const [])
            .map((e) => e is Map ? '${e['name'] ?? ''}' : '$e')
            .where((e) => e.trim().isNotEmpty)
            .toList());
  }
}

class RequestDraft {
  const RequestDraft(
      {this.category = '',
      this.subService = '',
      this.description = '',
      this.location,
      this.price,
      this.scheduledAt,
      this.windowHours = 2,
      this.targetWorkerId});
  final String category, subService, description;
  final LocationPoint? location;

  /// Null when the customer gave no budget (FR-CUS-017).
  final int? price;

  /// Start of the arrival window; null means as soon as possible.
  final DateTime? scheduledAt;
  final int windowHours;
  final String? targetWorkerId;
  RequestDraft copyWith(
          {String? category,
          String? subService,
          String? description,
          LocationPoint? location,
          int? price,
          DateTime? scheduledAt,
          int? windowHours,
          String? targetWorkerId,
          bool clearTargetWorker = false}) =>
      RequestDraft(
          category: category ?? this.category,
          subService: subService ?? this.subService,
          description: description ?? this.description,
          location: location ?? this.location,
          price: price ?? this.price,
          scheduledAt: scheduledAt ?? this.scheduledAt,
          windowHours: windowHours ?? this.windowHours,
          // Explicit clear: copyWith(targetWorkerId: null) alone
          // cannot distinguish "keep" from "clear", which is how a
          // targeted worker leaked into the next generic request.
          targetWorkerId: clearTargetWorker
              ? null
              : (targetWorkerId ?? this.targetWorkerId));

  /// Same draft with [price] set or cleared.
  RequestDraft withPrice(int? price) => RequestDraft(
      category: category,
      subService: subService,
      description: description,
      location: location,
      price: price,
      scheduledAt: scheduledAt,
      windowHours: windowHours,
      targetWorkerId: targetWorkerId);

  /// Same draft with no targeted worker (generic request).
  RequestDraft clearedTarget() => copyWith(clearTargetWorker: true);

  bool get isTargeted => targetWorkerId != null && targetWorkerId!.isNotEmpty;
}

class SignupData {
  const SignupData(
      {required this.role,
      required this.name,
      required this.phone,
      required this.password,
      this.trade,
      this.trades = const [],
      this.email});
  final String role, name, phone, password;
  final String? trade;

  /// All professions picked at worker sign-up (first = primary).
  /// Empty for legacy single-trade data; [allTrades] unifies both.
  final List<String> trades;
  List<String> get allTrades => trades.isNotEmpty
      ? trades
      : [if (trade != null && trade!.trim().isNotEmpty) trade!.trim()];

  /// Optional e-mail for verification mail / password reset. Null or
  /// empty means the user skipped it; registration never requires it.
  final String? email;
}
