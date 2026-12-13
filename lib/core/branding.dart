import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme/app_colors.dart';

/// App branding / logo (v5.1.7).
///
/// The SuperAdmin can set any in-app logo from the private Admin
/// build (Admin > More > App logo / Branding). The image is uploaded
/// to Firebase Storage (`branding/logo_<timestamp>.jpg`) and its URL
/// is written to Firestore `appConfig/branding`
/// (`{logoUrl, updatedAt, updatedBy}`, public read, SuperAdmin
/// write). Every install streams that document, so the in-app logo
/// updates for all users immediately. The home-screen launcher icon
/// is part of the installed package and only changes with a new app
/// release.
///
/// When no backend is available (demo preview / rules not deployed
/// yet) the admin screen saves the picked logo on this device only
/// (SharedPreferences, base64) and labels it "Demo / this device
/// only"; the app still shows it in-app on that phone.
///
/// Resolution order everywhere: remote logo (Firestore) > local demo
/// logo (this device) > bundled default asset. Any load error or
/// offline state falls back gracefully, never a broken image.

/// Bundled default logo. This is the fallback whenever no remote or
/// local demo logo is set.
const String kDefaultLogoAsset = 'assets/logo/hunar_logo.png';

/// Firestore document that carries the live logo URL.
const String kBrandingCollection = 'appConfig';
const String kBrandingDoc = 'branding';

enum BrandingLogoSource { remote, localDemo, defaultAsset }

/// The resolved logo for the whole app.
class BrandingConfig {
  const BrandingConfig._({this.logoUrl, this.localLogoBytes});

  /// Remote logo URL from `appConfig/branding`, when set.
  final String? logoUrl;

  /// Logo saved on this device only (demo fallback), when set.
  final Uint8List? localLogoBytes;

  static const BrandingConfig defaultConfig = BrandingConfig._();

  /// Pure resolution, unit-testable without Firebase.
  /// Empty strings / undecodable base64 count as "not set".
  factory BrandingConfig.resolve({String? remoteUrl, String? localBase64}) {
    final url = (remoteUrl ?? '').trim();
    Uint8List? bytes;
    final local = (localBase64 ?? '').trim();
    if (local.isNotEmpty) {
      try {
        final decoded = base64Decode(local);
        if (decoded.isNotEmpty) bytes = decoded;
      } catch (_) {
        bytes = null; // corrupt local copy: fall through to default
      }
    }
    return BrandingConfig._(
      logoUrl: url.isEmpty ? null : url,
      localLogoBytes: bytes,
    );
  }

  BrandingLogoSource get source => logoUrl != null
      ? BrandingLogoSource.remote
      : localLogoBytes != null
          ? BrandingLogoSource.localDemo
          : BrandingLogoSource.defaultAsset;

  bool get isRemote => source == BrandingLogoSource.remote;
  bool get isLocalDemo => source == BrandingLogoSource.localDemo;
  bool get isDefault => source == BrandingLogoSource.defaultAsset;

  /// Short English label for admin/status UI.
  String get sourceLabel => switch (source) {
        BrandingLogoSource.remote => 'Live logo (all users)',
        BrandingLogoSource.localDemo => 'Demo / this device only',
        BrandingLogoSource.defaultAsset => 'Default app logo',
      };

  ImageProvider get imageProvider => switch (source) {
        BrandingLogoSource.remote => NetworkImage(logoUrl!),
        BrandingLogoSource.localDemo => MemoryImage(localLogoBytes!),
        BrandingLogoSource.defaultAsset => const AssetImage(kDefaultLogoAsset),
      };
}

/// On-device demo logo storage. Small by design: the admin picker
/// downscales before saving, and oversized images are refused here
/// instead of bloating SharedPreferences.
class BrandingLocalStore {
  static const String prefsKey = 'branding_local_logo_base64';

  /// ~525 KB of image bytes once base64-encoded.
  static const int maxBase64Length = 700000;

  static Future<String?> loadBase64() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(prefsKey);
    } catch (_) {
      return null;
    }
  }

  /// Returns false when the image is too large to keep on-device.
  static Future<bool> saveBytes(Uint8List bytes) async {
    final encoded = base64Encode(bytes);
    if (encoded.length > maxBase64Length) return false;
    final prefs = await SharedPreferences.getInstance();
    return prefs.setString(prefsKey, encoded);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(prefsKey);
  }
}

/// Bump after a local demo save/reset so [brandingProvider] re-reads
/// SharedPreferences immediately (remote saves stream in by
/// themselves).
final brandingRefreshProvider = StateProvider<int>((_) => 0);

/// Live branding for the whole app. Emits the local/default logo
/// first (no blank flash, works offline and signed-out — the
/// Firestore document is public-read), then streams
/// `appConfig/branding` when Firebase is available. Stream errors
/// (offline, rules not deployed yet) keep the local/default logo.
final brandingProvider = StreamProvider<BrandingConfig>((ref) async* {
  ref.watch(brandingRefreshProvider);
  final local = await BrandingLocalStore.loadBase64();
  yield BrandingConfig.resolve(localBase64: local);
  if (Firebase.apps.isEmpty) return;
  try {
    await for (final snap in FirebaseFirestore.instance
        .collection(kBrandingCollection)
        .doc(kBrandingDoc)
        .snapshots()) {
      final data = snap.data();
      yield BrandingConfig.resolve(
        remoteUrl: data?['logoUrl'] as String?,
        localBase64: local,
      );
    }
  } catch (_) {
    // Offline / permission not deployed yet: keep local/default.
    yield BrandingConfig.resolve(localBase64: local);
  }
});

/// The app logo, wherever it is shown (welcome, login, home, about,
/// admin preview). Shows the admin-set logo when one exists, else
/// the bundled default asset. A network/asset failure falls back to
/// the default asset, then to a plain placeholder — never a broken
/// image icon.
///
/// Swap-in: replace `Image.asset('assets/logo/hunar_logo.png', ...)`
/// with `const BrandingLogo(size: ...)` (or width/height/fit).
class BrandingLogo extends ConsumerWidget {
  const BrandingLogo({
    super.key,
    this.size,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.borderRadius,
  });

  /// Square size shortcut; [width]/[height] win when given.
  final double? size;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  double? get _w => width ?? size;
  double? get _h => height ?? size;

  Widget _image(ImageProvider provider) => Image(
        // Decode near display size; the provider itself is cached by
        // Flutter's image cache, so repeat shows are instant.
        image: _w == null
            ? provider
            : ResizeImage(provider, width: (_w! * 3).round()),
        width: _w,
        height: _h,
        fit: fit,
        errorBuilder: (_, __, ___) => _fallback(),
      );

  Widget _fallback() => Image.asset(
        kDefaultLogoAsset,
        width: _w,
        height: _h,
        fit: fit,
        errorBuilder: (_, __, ___) => Container(
          width: _w,
          height: _h,
          decoration: BoxDecoration(
            color: AppColors.tint,
            borderRadius: borderRadius ?? BorderRadius.circular(12),
          ),
          child: Icon(Icons.eco_outlined,
              color: AppColors.primary, size: (_w ?? _h ?? 48) * 0.55),
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config =
        ref.watch(brandingProvider).valueOrNull ?? BrandingConfig.defaultConfig;
    final logo = config.isDefault ? _fallback() : _image(config.imageProvider);
    if (borderRadius == null) return logo;
    return ClipRRect(borderRadius: borderRadius!, child: logo);
  }
}
