import 'dart:async' show unawaited;
import 'dart:typed_data' show Uint8List;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'profile_photo.dart' show decodePhotoData;
import 'theme/app_colors.dart';

/// App branding: logo (v5.1.7) and in-app name (v5.1.9).
///
/// The SuperAdmin can set any in-app logo and app name from the
/// private Admin build (Admin > More > App logo / Branding).
/// Firebase Storage needs the Blaze plan, so on the free Spark
/// pilot the logo travels inside Firestore itself: the picked
/// image is compressed to a capped (150 KB) base64 JPEG data URI
/// (`logoData`, same cap/validation as profile photos) and written
/// with the app name to `appConfig/branding`
/// (`{logoData, logoUrl, appName, updatedAt, updatedBy}`, public
/// read, SuperAdmin write). `logoUrl` is the legacy Storage field:
/// still honoured on read when no valid `logoData` is set, and
/// cleared on every save/reset. Every install streams that
/// document, so the in-app logo and name update for all users
/// immediately. The home-screen launcher icon and label are part
/// of the installed package and only change with a new app release.
///
/// There is no on-device/demo branding substitution: a logo or name
/// that cannot be written to Firestore is NOT saved locally and NOT
/// shown as if applied — the save reports failure so the admin can
/// retry. Any legacy on-device copy from earlier builds is ignored
/// (and cleared by [brandingProvider]).
///
/// Resolution order everywhere: remote (Firestore) > bundled default
/// asset / [kDefaultAppName]. Any load error or offline state shows
/// the default, never a broken image or an empty name.

/// Bundled default logo, shown whenever no remote logo is set.
const String kDefaultLogoAsset = 'assets/logo/hunar_logo.png';

/// Default in-app name, shown whenever no remote name is set (and
/// the value a reset returns to).
const String kDefaultAppName = 'Hunar';

/// App-name length limits, enforced in the admin screen, here, and
/// in the Firestore rules.
const int kMinAppNameLength = 2;
const int kMaxAppNameLength = 40;

/// Firestore document that carries the live logo and app name.
const String kBrandingCollection = 'appConfig';
const String kBrandingDoc = 'branding';

enum BrandingLogoSource { remote, defaultAsset }

enum BrandingNameSource { remote, defaultName }

/// Trims [raw] and returns it when it is a usable app name
/// ([kMinAppNameLength]-[kMaxAppNameLength] characters), else null.
/// Pure and unit-testable; used for admin input and the Firestore
/// `appName` field, so a bad value falls back instead of breaking
/// the UI.
String? normalizeAppName(Object? raw) {
  if (raw is! String) return null;
  final name = raw.trim();
  if (name.length < kMinAppNameLength || name.length > kMaxAppNameLength) {
    return null;
  }
  // The project name is only "Hunar" (owner decision 2026-12-16):
  // a legacy live value with the old suffix resolves to "Hunar" so
  // the old name can never resurface on the customer side.
  if (name.toLowerCase() == 'hunar near me') return kDefaultAppName;
  return name;
}

/// Plain-English validation message for the admin name field, or
/// null when [raw] is a usable app name.
String? appNameError(String raw) => normalizeAppName(raw) == null
    ? 'App name must be $kMinAppNameLength to $kMaxAppNameLength characters.'
    : null;

/// The resolved logo and app name for the whole app.
class BrandingConfig {
  const BrandingConfig._({
    this.logoData,
    this.logoBytes,
    this.logoUrl,
    this.appName = kDefaultAppName,
    this.appNameSource = BrandingNameSource.defaultName,
  });

  /// Capped base64 JPEG data URI from `appConfig/branding`
  /// (`logoData`), when set and valid. This is the Spark-safe logo:
  /// no Firebase Storage involved.
  final String? logoData;

  /// [logoData] decoded once at resolution time (null when unset
  /// or invalid), so [imageProvider] never re-decodes on rebuild.
  final Uint8List? logoBytes;

  /// Legacy remote logo URL from `appConfig/branding`, when set.
  /// Only used when there is no valid [logoData].
  final String? logoUrl;

  /// Resolved in-app name: remote `appName` > [kDefaultAppName].
  /// Never empty.
  final String appName;

  /// Where [appName] came from.
  final BrandingNameSource appNameSource;

  static const BrandingConfig defaultConfig = BrandingConfig._();

  /// Pure resolution, unit-testable without Firebase.
  /// Only the remote values count: [localBase64]/[localAppName] are
  /// accepted for caller compatibility but ignored, so a stale
  /// on-device copy can never substitute for live branding. An app
  /// name outside the length limits counts as "not set".
  factory BrandingConfig.resolve({
    String? remoteUrl,
    String? remoteLogoData,
    Object? remoteAppName,
  }) {
    final url = (remoteUrl ?? '').trim();
    // logoData wins over the legacy logoUrl; an invalid/oversized
    // data URI counts as "not set" so a bad value can never break
    // the logo everywhere (falls through to logoUrl, then default).
    final bytes = decodePhotoData(remoteLogoData?.trim());
    final remoteName = normalizeAppName(remoteAppName);
    return BrandingConfig._(
      logoData: bytes == null ? null : remoteLogoData!.trim(),
      logoBytes: bytes,
      logoUrl: url.isEmpty ? null : url,
      appName: remoteName ?? kDefaultAppName,
      appNameSource: remoteName != null
          ? BrandingNameSource.remote
          : BrandingNameSource.defaultName,
    );
  }

  /// Parses one `appConfig/branding` snapshot (null when the
  /// document does not exist yet). Wrong-typed fields count as
  /// "not set". Legacy on-device values are ignored (see [resolve]).
  factory BrandingConfig.fromFirestore(Map<String, dynamic>? data) =>
      BrandingConfig.resolve(
        remoteUrl:
            data?['logoUrl'] is String ? data!['logoUrl'] as String : null,
        remoteLogoData:
            data?['logoData'] is String ? data!['logoData'] as String : null,
        remoteAppName: data?['appName'],
      );

  bool get isNameRemote => appNameSource == BrandingNameSource.remote;
  bool get isNameDefault => appNameSource == BrandingNameSource.defaultName;

  /// Short English label for the name source in admin/status UI.
  String get appNameSourceLabel => switch (appNameSource) {
        BrandingNameSource.remote => 'Live name (all users)',
        BrandingNameSource.defaultName => 'Default app name',
      };

  BrandingLogoSource get source => (logoBytes != null || logoUrl != null)
      ? BrandingLogoSource.remote
      : BrandingLogoSource.defaultAsset;

  bool get isRemote => source == BrandingLogoSource.remote;
  bool get isDefault => source == BrandingLogoSource.defaultAsset;

  /// Short English label for admin/status UI.
  String get sourceLabel => switch (source) {
        BrandingLogoSource.remote => 'Live logo (all users)',
        BrandingLogoSource.defaultAsset => 'Default app logo',
      };

  /// Spark `logoData` (decoded bytes) ahead of the legacy
  /// Storage `logoUrl`, ahead of the bundled default asset.
  ImageProvider get imageProvider => logoBytes != null
      ? MemoryImage(logoBytes!)
      : logoUrl != null
          ? NetworkImage(logoUrl!)
          : const AssetImage(kDefaultLogoAsset);
}

/// Legacy on-device branding cleanup. Branding is live-or-default
/// only; this only removes copies left by earlier builds.
class BrandingLocalStore {
  static const String prefsKey = 'branding_local_logo_base64';
  static const String namePrefsKey = 'branding_local_app_name';

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(prefsKey);
  }

  static Future<void> clearAppName() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(namePrefsKey);
  }
}

/// Where a save/reset of the app name actually landed.
enum BrandingNameSaveOutcome {
  /// Written to Firestore `appConfig/branding` for all users.
  live,

  /// The live write was unavailable or failed; nothing was saved
  /// anywhere and [BrandingNameSaveResult.error] says why (when the
  /// failure came from the writer). The admin must retry.
  failed,

  /// Rejected by validation; nothing was saved anywhere.
  invalid,
}

class BrandingNameSaveResult {
  const BrandingNameSaveResult(this.outcome, this.appName, {this.error});

  final BrandingNameSaveOutcome outcome;

  /// The resolved name after the save/reset (the default name after
  /// a reset; the trimmed input after a save).
  final String appName;

  /// The live-write failure, when the writer threw.
  final Object? error;

  bool get isLive => outcome == BrandingNameSaveOutcome.live;
  bool get isFailed => outcome == BrandingNameSaveOutcome.failed;

  bool get isInvalid => outcome == BrandingNameSaveOutcome.invalid;
}

/// Saves [rawName] as the in-app name via [writeRemote] (the admin
/// screen passes the Firestore merge write). Without a writer, or
/// when the live write fails, nothing is saved anywhere — there is
/// no on-device fallback — and the result is
/// [BrandingNameSaveOutcome.failed] so the caller shows an error
/// with retry. The writer is injected so this logic is
/// unit-testable with a fake, no Firebase needed.
Future<BrandingNameSaveResult> saveBrandingAppName({
  required String rawName,
  Future<void> Function(String appName)? writeRemote,
}) async {
  final name = normalizeAppName(rawName);
  if (name == null) {
    return const BrandingNameSaveResult(
        BrandingNameSaveOutcome.invalid, kDefaultAppName);
  }
  if (writeRemote == null) {
    return BrandingNameSaveResult(BrandingNameSaveOutcome.failed, name,
        error: StateError('Live branding writer unavailable'));
  }
  try {
    await writeRemote(name);
  } catch (e) {
    return BrandingNameSaveResult(BrandingNameSaveOutcome.failed, name,
        error: e);
  }
  await BrandingLocalStore.clearAppName();
  return BrandingNameSaveResult(BrandingNameSaveOutcome.live, name);
}

/// Resets the in-app name to [kDefaultAppName] via [writeRemote]
/// (writes `appName: ''`, which every install resolves back to the
/// default). Without a writer, or when the write fails, the result
/// is [BrandingNameSaveOutcome.failed]; legacy on-device copies are
/// cleared either way so this device cannot show a stale name.
Future<BrandingNameSaveResult> resetBrandingAppName({
  Future<void> Function(String appName)? writeRemote,
}) async {
  await BrandingLocalStore.clearAppName();
  if (writeRemote == null) {
    return BrandingNameSaveResult(
        BrandingNameSaveOutcome.failed, kDefaultAppName,
        error: StateError('Live branding writer unavailable'));
  }
  try {
    await writeRemote('');
  } catch (e) {
    return BrandingNameSaveResult(
        BrandingNameSaveOutcome.failed, kDefaultAppName,
        error: e);
  }
  return const BrandingNameSaveResult(
      BrandingNameSaveOutcome.live, kDefaultAppName);
}

/// Bump to re-read live branding (e.g. after Firebase starts, or
/// after an admin save) so [brandingProvider] restarts its stream.
final brandingRefreshProvider = StateProvider<int>((_) => 0);

/// Live branding for the whole app: bundled default first (no blank
/// flash, works offline and signed-out — the Firestore document is
/// public-read), then streams `appConfig/branding` when Firebase is
/// available. Stream errors (offline, rules not deployed yet) keep
/// the default. Legacy on-device copies are cleared and never read.
final brandingProvider = StreamProvider<BrandingConfig>((ref) async* {
  ref.watch(brandingRefreshProvider);
  // Migration cleanup: drop any demo-era on-device branding.
  unawaited(BrandingLocalStore.clear());
  unawaited(BrandingLocalStore.clearAppName());
  yield BrandingConfig.defaultConfig;
  if (Firebase.apps.isEmpty) return;
  try {
    await for (final snap in FirebaseFirestore.instance
        .collection(kBrandingCollection)
        .doc(kBrandingDoc)
        .snapshots()) {
      yield BrandingConfig.fromFirestore(snap.data());
    }
  } catch (_) {
    // Offline / permission not deployed yet: keep the default.
    yield BrandingConfig.defaultConfig;
  }
});

/// The resolved in-app name for the whole app. Updates live when
/// the SuperAdmin saves a new name (Firestore stream). Falls back
/// to [kDefaultAppName] until the first branding value arrives.
final appNameProvider = Provider<String>((ref) =>
    ref.watch(brandingProvider).valueOrNull?.appName ?? kDefaultAppName);

/// The in-app name as text, wherever it is shown (welcome, login,
/// home header, about/settings). [prefix]/[suffix] wrap the name in
/// the same [Text] so lines like "<name> support" or
/// "<name> · v5.1.9" stay one text run.
class BrandingAppName extends ConsumerWidget {
  const BrandingAppName({
    super.key,
    this.style,
    this.textAlign,
    this.prefix = '',
    this.suffix = '',
    this.maxLines,
    this.overflow,
  });

  final TextStyle? style;
  final TextAlign? textAlign;
  final String prefix;
  final String suffix;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Text(
        '$prefix${ref.watch(appNameProvider)}$suffix',
        style: style,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
      );
}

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
