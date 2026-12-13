import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/models.dart';

final profileRepositoryProvider =
    Provider<ProfileRepository>((ref) => FirebaseProfileRepository());

class ProfileData {
  const ProfileData({
    required this.uid,
    required this.name,
    required this.phone,
    required this.email,
    required this.photoUrl,
    required this.language,
    required this.isWorker,
    required this.mainTrade,
    required this.areaLabel,
    required this.bio,
    required this.experienceYears,
    this.baseLocation,
    this.available = false,
    this.workerStatus = 'draft',
    this.radiusKm = 10,
  });

  final String uid;
  final String name;
  final String phone;
  final String email;
  final String photoUrl;
  final String language;
  final bool isWorker;
  final String mainTrade;
  final String areaLabel;
  final String bio;
  final int experienceYears;
  final LocationPoint? baseLocation;
  final bool available;
  final String workerStatus;
  final double radiusKm;

  ProfileData copyWith({
    String? name,
    String? photoUrl,
    String? language,
    String? mainTrade,
    String? areaLabel,
    String? bio,
    int? experienceYears,
    LocationPoint? baseLocation,
    bool? available,
    String? workerStatus,
    double? radiusKm,
  }) =>
      ProfileData(
        uid: uid,
        name: name ?? this.name,
        phone: phone,
        email: email,
        photoUrl: photoUrl ?? this.photoUrl,
        language: language ?? this.language,
        isWorker: isWorker,
        mainTrade: mainTrade ?? this.mainTrade,
        areaLabel: areaLabel ?? this.areaLabel,
        bio: bio ?? this.bio,
        experienceYears: experienceYears ?? this.experienceYears,
        baseLocation: baseLocation ?? this.baseLocation,
        available: available ?? this.available,
        workerStatus: workerStatus ?? this.workerStatus,
        radiusKm: radiusKm ?? this.radiusKm,
      );
}

abstract interface class ProfileRepository {
  Future<ProfileData> loadCurrentProfile();

  Future<ProfileData> saveProfile(ProfileData profile);

  Future<String> uploadPhoto(
    ProfileData profile,
    Uint8List imageBytes,
    String contentType,
  );
}

class ProfileException implements Exception {
  const ProfileException(this.message, {this.requiresSignIn = false});

  final String message;
  final bool requiresSignIn;

  @override
  String toString() => message;
}

class FirebaseProfileRepository implements ProfileRepository {
  FirebaseProfileRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  User _requireUser() {
    final user = _auth.currentUser;
    if (user == null) {
      throw const ProfileException(
        'Sign in to view and edit your profile.',
        requiresSignIn: true,
      );
    }
    return user;
  }

  @override
  Future<ProfileData> loadCurrentProfile() async {
    final user = _requireUser();
    final userSnapshot =
        await _firestore.collection('users').doc(user.uid).get();
    final userData = userSnapshot.data();
    if (!userSnapshot.exists || userData == null) {
      throw const ProfileException(
          'Your profile could not be found. Please sign in again.');
    }

    final roles =
        (userData['roles'] as List?)?.whereType<String>().toSet() ?? <String>{};
    final isWorker = roles.contains('worker');
    final workerSnapshot = isWorker
        ? await _firestore.collection('workers').doc(user.uid).get()
        : null;
    final workerData = workerSnapshot?.data() ?? const <String, dynamic>{};
    final rawBase = workerData['base'];
    final baseLocation = rawBase is GeoPoint
        ? LocationPoint(
            lat: rawBase.latitude,
            lng: rawBase.longitude,
            areaLabel: workerData['areaLabel'] as String? ?? '',
          )
        : null;
    final mobile = userData['mobile'] as String? ?? user.phoneNumber ?? '';

    return ProfileData(
      uid: user.uid,
      name: userData['name'] as String? ?? user.displayName ?? '',
      phone: mobile,
      email: userData['email'] as String? ?? user.email ?? '',
      photoUrl: userData['photoUrl'] as String? ??
          workerData['photoUrl'] as String? ??
          '',
      language: userData['language'] as String? ?? 'en',
      isWorker: isWorker,
      mainTrade: workerData['mainTrade'] as String? ?? '',
      areaLabel: workerData['areaLabel'] as String? ?? '',
      bio: workerData['bio'] as String? ?? '',
      experienceYears: (workerData['experienceYears'] as num?)?.toInt() ?? 0,
      baseLocation: baseLocation,
      available: workerData['available'] == true,
      workerStatus: workerData['status'] as String? ?? 'draft',
      radiusKm: (workerData['radiusKm'] as num?)?.toDouble() ?? 10,
    );
  }

  @override
  Future<ProfileData> saveProfile(ProfileData profile) async {
    final user = _requireUser();
    if (profile.uid != user.uid) {
      throw const ProfileException('You can only edit your own profile.');
    }

    final name = profile.name.trim();
    if (name.isEmpty || name.length > 80) {
      throw const ProfileException('Enter a name between 1 and 80 characters.');
    }
    if (profile.isWorker && profile.mainTrade.trim().isEmpty) {
      throw const ProfileException('Enter your main service.');
    }
    if (profile.isWorker &&
        profile.available &&
        profile.workerStatus != 'approved') {
      throw const ProfileException(
          'Your worker profile must be approved before you can be available.');
    }
    if (profile.isWorker && profile.available && profile.baseLocation == null) {
      throw const ProfileException(
          'Set your service base location before becoming available.');
    }

    final userRef = _firestore.collection('users').doc(user.uid);
    final batch = _firestore.batch()
      ..update(userRef, {
        'name': name,
        'language': profile.language,
      });

    if (profile.isWorker) {
      final workerRef = _firestore.collection('workers').doc(user.uid);
      final workerSnapshot = await workerRef.get();
      if (!workerSnapshot.exists) {
        throw const ProfileException(
            'Your worker profile could not be found. Please contact support.');
      }
      batch.update(workerRef, {
        'displayName': name,
        'mainTrade': profile.mainTrade.trim(),
        'areaLabel': profile.areaLabel.trim(),
        'bio': profile.bio.trim(),
        'experienceYears': profile.experienceYears,
        'available': profile.available,
        'radiusKm': profile.radiusKm,
        if (profile.baseLocation != null)
          'base': GeoPoint(
            profile.baseLocation!.lat,
            profile.baseLocation!.lng,
          ),
      });
    }

    await batch.commit();
    return profile.copyWith(name: name);
  }

  @override
  Future<String> uploadPhoto(
    ProfileData profile,
    Uint8List imageBytes,
    String contentType,
  ) async {
    final user = _requireUser();
    if (profile.uid != user.uid) {
      throw const ProfileException('You can only edit your own profile.');
    }
    if (imageBytes.isEmpty || imageBytes.length > 5 * 1024 * 1024) {
      throw const ProfileException('Choose an image smaller than 5 MB.');
    }
    if (!const {'image/jpeg', 'image/png', 'image/webp'}
        .contains(contentType)) {
      throw const ProfileException(
          'Choose a JPEG, PNG, or WebP profile photo.');
    }

    final workerRef = _firestore.collection('workers').doc(user.uid);
    if (profile.isWorker && !(await workerRef.get()).exists) {
      throw const ProfileException(
          'Your worker profile could not be found. Please contact support.');
    }

    final photoRef = _storage.ref('profilePhotos/${user.uid}/avatar');
    final snapshot = await photoRef.putData(
      imageBytes,
      SettableMetadata(contentType: contentType),
    );
    final photoUrl = await snapshot.ref.getDownloadURL();
    final batch = _firestore.batch()
      ..update(_firestore.collection('users').doc(user.uid), {
        'photoUrl': photoUrl,
      });
    if (profile.isWorker) {
      batch.update(workerRef, {'photoUrl': photoUrl});
    }
    await batch.commit();
    return photoUrl;
  }
}
