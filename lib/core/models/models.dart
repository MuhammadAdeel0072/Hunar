import 'package:cloud_firestore/cloud_firestore.dart';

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
      required this.verified});
  final String id, name, service, areaLabel;
  final double rating, lat, lng, radiusKm;
  final int reviewCount, baseFee;
  final bool available, verified;
  double? distanceKm; // filled by the client (Haversine, approximate)
  factory Worker.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data()!;
    final g = m['base'] as GeoPoint;
    return Worker(
        id: d.id,
        name: m['displayName'] ?? '',
        service: m['mainTrade'] ?? '',
        areaLabel: m['areaLabel'] ?? '',
        rating: (m['ratingAvg'] ?? 0).toDouble(),
        reviewCount: (m['reviewCount'] ?? 0).toInt(),
        baseFee: (m['baseFee'] ?? 0).toInt(),
        lat: g.latitude,
        lng: g.longitude,
        radiusKm: (m['radiusKm'] ?? 10).toDouble(),
        available: m['available'] ?? false,
        verified: m['verifiedId'] ?? false);
  }
}

class RequestDraft {
  const RequestDraft(
      {this.category = 'Electrician',
      this.subService = '',
      this.description = '',
      this.location,
      this.price = 400,
      this.scheduledAt});
  final String category, subService, description;
  final LocationPoint? location;
  final int price;
  final DateTime? scheduledAt;
  RequestDraft copyWith(
          {String? category,
          String? subService,
          String? description,
          LocationPoint? location,
          int? price,
          DateTime? scheduledAt}) =>
      RequestDraft(
          category: category ?? this.category,
          subService: subService ?? this.subService,
          description: description ?? this.description,
          location: location ?? this.location,
          price: price ?? this.price,
          scheduledAt: scheduledAt ?? this.scheduledAt);
}

enum SignupMethod { phone, email }

class SignupData {
  const SignupData({
    required this.role,
    required this.name,
    required this.phone,
    required this.password,
    this.email = '',
    this.method = SignupMethod.phone,
    this.trade,
  });

  final String role;
  final String name;
  final String phone;
  final String password;
  final String email;
  final SignupMethod method;
  final String? trade;
}
