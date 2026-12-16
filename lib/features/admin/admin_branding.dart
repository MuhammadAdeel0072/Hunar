import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/branding.dart';
import '../../core/profile_photo.dart' show compressProfilePhoto, photoDataUri;
import '../../core/theme/app_colors.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/widgets.dart';
import 'admin_core.dart';

/// App logo / branding module (v5.1.7 logo, v5.1.9 app name,
/// private Admin build only, SuperAdmin). Pick any image from
/// gallery or camera and apply it as the in-app logo for all users.
/// Firebase Storage needs the Blaze plan, so on the free Spark
/// pilot the image is compressed on-device to a capped (150 KB)
/// base64 JPEG data URI and stored as `logoData` in Firestore
/// `appConfig/branding` (public read; the legacy Storage
/// `logoUrl` is cleared in the same write), which every install
/// streams through [brandingProvider]. The app name is written to
/// the same document (`appName`, merge) and streams to every
/// install the same way.
///
/// Branding is live-or-error: with no backend, or when the
/// compression/write fails, nothing is saved anywhere and the
/// admin sees the real error with a chance to retry. There is no
/// on-device fallback copy.

class AdminBrandingScreen extends ConsumerStatefulWidget {
  const AdminBrandingScreen({super.key});
  @override
  ConsumerState<AdminBrandingScreen> createState() => _AdminBrandingState();
}

class _AdminBrandingState extends ConsumerState<AdminBrandingScreen> {
  Uint8List? _picked;
  bool _saving = false;
  bool _resetting = false;
  bool _savingName = false;
  bool _resettingName = false;

  /// App-name field. Starts at the default and follows the live
  /// branding value until the admin types; typing stops the sync so
  /// a streamed update never overwrites an edit in progress.
  final _nameController = TextEditingController(text: kDefaultAppName);
  bool _nameEdited = false;
  String? _nameError;

  /// Last problem, shown in a card with its real Code: line.
  String? _error;

  bool get _busy => _saving || _resetting || _savingName || _resettingName;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _refreshBranding() => ref.read(brandingRefreshProvider.notifier).state++;

  Future<void> _pick(ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() {
        _picked = bytes;
        _error = null;
      });
    } catch (e) {
      logLoadError('admin branding pick', e);
      if (mounted) {
        setState(() => _error =
            'Could not open the image. Please check permission and try again.\n'
                'Please try again.');
      }
    }
  }

  Future<void> _save() async {
    final bytes = _picked;
    if (bytes == null || _busy) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (!adminBackendReady) {
        setState(() => _error =
            'Admin backend is not configured in this build, so the logo '
                'was not saved. Complete server setup and try again.\n'
                'Please try again.');
        return;
      }
      if (!await ensureStepUp(context) || !mounted) return;
      // Spark-safe logo: compress to the same capped base64 JPEG
      // data URI profile photos use (150 KB, firestore.rules
      // photoValueOk), never Firebase Storage (Blaze-only). An
      // unreadable/oversized image saves nothing.
      final jpeg = compressProfilePhoto(bytes);
      final logoData = jpeg == null ? null : photoDataUri(jpeg);
      if (logoData == null) {
        if (mounted) {
          setState(() =>
              _error = 'That image could not be prepared as a logo. Please '
                  'choose a different image and try again.\n'
                  'Please try again.');
        }
        return;
      }
      final user = FirebaseAuth.instance.currentUser;
      await FirebaseFirestore.instance
          .collection(kBrandingCollection)
          .doc(kBrandingDoc)
          .set({
        'logoData': logoData,
        // Clear any legacy Storage URL so logoData is the one
        // live logo everywhere.
        'logoUrl': '',
        'updatedAt': FieldValue.serverTimestamp(),
        'updatedBy': user?.email ?? user?.uid ?? 'admin',
      }, SetOptions(merge: true));
      await auditAdmin('branding_logo_change');
      // Drop any legacy on-device copy left by earlier builds so
      // this phone cannot keep showing a stale local logo later.
      await BrandingLocalStore.clear();
      _refreshBranding();
      if (mounted) {
        setState(() => _picked = null);
        adminSnack(context,
            'Logo applied. The in-app logo now updates for all users.');
      }
    } catch (e) {
      logLoadError('admin branding save', e);
      // Nothing was saved anywhere; keep the picked image so the
      // admin can retry, and show the real cause.
      if (mounted) {
        setState(() {
          _error = 'Could not save the logo for all users, so nothing was '
              'saved. Check the server setup (Firestore rules) and '
              'your connection, then try again.\n'
              'Please try again.';
        });
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _reset() async {
    if (_busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Reset to default logo?'),
        content: const Text(
            'The custom logo will be removed and the default app logo '
            'will show again for all users.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Reset logo')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _resetting = true;
      _error = null;
    });
    try {
      if (!adminBackendReady) {
        setState(() => _error =
            'Admin backend is not configured in this build, so the logo '
                'was not reset. Complete server setup and try again.\n'
                'Please try again.');
        return;
      }
      if (!await ensureStepUp(context) || !mounted) return;
      final user = FirebaseAuth.instance.currentUser;
      await FirebaseFirestore.instance
          .collection(kBrandingCollection)
          .doc(kBrandingDoc)
          .set({
        // Reset clears BOTH the Spark logoData and any legacy
        // Storage logoUrl, so the default shows for all users.
        'logoData': '',
        'logoUrl': '',
        'updatedAt': FieldValue.serverTimestamp(),
        'updatedBy': user?.email ?? user?.uid ?? 'admin',
      }, SetOptions(merge: true));
      await auditAdmin('branding_logo_reset');
      // Legacy on-device cleanup only; the live reset above is
      // what restores the default for all users.
      await BrandingLocalStore.clear();
      _refreshBranding();
      if (mounted) {
        setState(() => _picked = null);
        adminSnack(context, 'Default logo restored for all users.');
      }
    } catch (e) {
      logLoadError('admin branding reset', e);
      if (mounted) {
        setState(() =>
            _error = 'Could not reset the logo for all users, so nothing was '
                'changed. Check the server setup and your connection, '
                'then try again.\n'
                'Please try again.');
      }
    } finally {
      if (mounted) setState(() => _resetting = false);
    }
  }

  /// Live Firestore writer for the app name (merge, so the logo
  /// fields in the same document are untouched).
  Future<void> _writeNameRemote(String appName) async {
    final user = FirebaseAuth.instance.currentUser;
    await FirebaseFirestore.instance
        .collection(kBrandingCollection)
        .doc(kBrandingDoc)
        .set({
      'appName': appName,
      'updatedAt': FieldValue.serverTimestamp(),
      'updatedBy': user?.email ?? user?.uid ?? 'admin',
    }, SetOptions(merge: true));
  }

  Future<void> _saveName() async {
    if (_busy) return;
    final error = appNameError(_nameController.text);
    if (error != null) {
      setState(() => _nameError = error);
      return;
    }
    setState(() {
      _savingName = true;
      _error = null;
      _nameError = null;
    });
    try {
      if (adminBackendReady && (!await ensureStepUp(context) || !mounted)) {
        return;
      }
      final result = await saveBrandingAppName(
        rawName: _nameController.text,
        writeRemote: adminBackendReady ? _writeNameRemote : null,
      );
      if (result.isLive) await auditAdmin('branding_name_change');
      _refreshBranding();
      if (!mounted) return;
      if (result.isLive) {
        setState(() {
          _nameController.text = result.appName;
          _nameEdited = false;
        });
        adminSnack(context,
            'App name applied. The in-app name now updates for all users.');
      } else {
        // Nothing was saved anywhere; keep the typed name in the
        // field so the admin can retry without retyping.
        if (result.error != null) {
          logLoadError('admin branding name save', result.error!);
        }
        setState(() {
          _error = !adminBackendReady
              ? 'Admin backend is not configured in this build, so the '
                  'app name was not saved. Complete server setup and '
                  'try again.'
              : 'Could not save the app name for all users, so nothing '
                  'was saved. Check the server setup (Firestore rules) '
                  'and your connection, then try again.\n'
                  'Please try again.';
        });
      }
    } finally {
      if (mounted) setState(() => _savingName = false);
    }
  }

  Future<void> _resetName() async {
    if (_busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Reset to default app name?'),
        content: const Text('The custom app name will be removed and '
            '"$kDefaultAppName" will show again for all users.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Reset name')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _resettingName = true;
      _error = null;
      _nameError = null;
    });
    try {
      if (adminBackendReady && (!await ensureStepUp(context) || !mounted)) {
        return;
      }
      final result = await resetBrandingAppName(
        writeRemote: adminBackendReady ? _writeNameRemote : null,
      );
      if (result.isLive) await auditAdmin('branding_name_reset');
      _refreshBranding();
      if (!mounted) return;
      if (result.isLive) {
        setState(() {
          _nameController.text = kDefaultAppName;
          _nameEdited = false;
        });
        adminSnack(context, 'Default app name restored for all users.');
      } else {
        if (result.error != null) {
          logLoadError('admin branding name reset', result.error!);
        }
        setState(() {
          _error = !adminBackendReady
              ? 'Admin backend is not configured in this build, so the '
                  'app name was not reset. Complete server setup and '
                  'try again.'
              : 'Could not reset the app name for all users, so nothing '
                  'was changed. Check the server setup and your '
                  'connection, then try again.\n'
                  'Please try again.';
        });
      }
    } finally {
      if (mounted) setState(() => _resettingName = false);
    }
  }

  Widget _previewCard(BrandingConfig config) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            const Text('Current app logo',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 14),
            Container(
              width: 160,
              height: 160,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: const BrandingLogo(size: 136),
            ),
            const SizedBox(height: 12),
            Text(config.appName,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
            const SizedBox(height: 4),
            Text(config.appNameSourceLabel,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Flexible(
                child: Text(config.sourceLabel,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600)),
              ),
            ]),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    // Keep the name field on the live value until the admin types.
    ref.listen(brandingProvider, (_, next) {
      final name = next.valueOrNull?.appName;
      if (!_nameEdited && name != null && _nameController.text != name) {
        _nameController.text = name;
      }
    });
    final config =
        ref.watch(brandingProvider).valueOrNull ?? BrandingConfig.defaultConfig;
    final previewName = _nameEdited
        ? (normalizeAppName(_nameController.text) ??
            _nameController.text.trim())
        : config.appName;
    final backendUnavailable = !adminBackendReady;
    return AdminGate(
      module: 'settings',
      superAdminOnly: true,
      builder: (context) => Scaffold(
        appBar: adminBar(context, 'App logo / Branding',
            subtitle: 'SuperAdmin', showBack: true),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          if (backendUnavailable) ...[
            const InfoBanner(
              margin: EdgeInsets.zero,
              message: 'Admin backend is not configured in this build, '
                  'so branding cannot be changed. The live logo and app '
                  'name (or the defaults) are shown below. Complete '
                  'server setup to save changes for all users.',
            ),
            const SizedBox(height: 14),
          ],
          _previewCard(config),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFDECEA),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF2B8B2)),
              ),
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.error_outline,
                    size: 20, color: AppColors.danger),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(_error!,
                      style: const TextStyle(fontSize: 13, height: 1.4)),
                ),
                TextButton(
                  onPressed: () {
                    setState(() => _error = null);
                    _refreshBranding();
                  },
                  child: const Text('Retry'),
                ),
              ]),
            ),
          ],
          const SizedBox(height: 20),
          const Text('App name',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 6),
          const Text(
            'This name shows on the welcome, login, home and '
            'about/settings screens.',
            style: TextStyle(color: AppColors.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('brandingAppNameField'),
            controller: _nameController,
            enabled: !_busy,
            maxLength: kMaxAppNameLength,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: 'App name',
              hintText: kDefaultAppName,
              helperText:
                  '$kMinAppNameLength to $kMaxAppNameLength characters.',
              errorText: _nameError,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {
              _nameEdited = true;
              _nameError = null;
            }),
            onSubmitted: (_) => _saveName(),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                const Text('Live preview',
                    style:
                        TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 14),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const BrandingLogo(size: 48),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      previewName.isEmpty ? kDefaultAppName : previewName,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 20),
                    ),
                  ),
                ]),
                const SizedBox(height: 8),
                Text(
                  _nameEdited
                      ? 'Preview only. This is not saved yet.'
                      : config.appNameSourceLabel,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            key: const Key('brandingSaveAppName'),
            label: 'Save app name',
            trailing: Icons.check_circle_outline,
            loading: _savingName,
            onPressed: (_busy || backendUnavailable) ? null : _saveName,
          ),
          const SizedBox(height: 10),
          OutlineButtonX(
            key: const Key('brandingResetAppName'),
            label:
                _resettingName ? 'Resetting...' : 'Reset to default app name',
            icon: Icons.restart_alt_outlined,
            onPressed: (_busy || backendUnavailable) ? null : _resetName,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.tint,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 20, color: AppColors.primary),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'The in-app name changes instantly for all users '
                      'when the backend is live. The phone home-screen '
                      'label changes only with a new APK build.',
                      style: TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ),
                ]),
          ),
          const SizedBox(height: 20),
          const Text('Choose a new logo',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 6),
          const Text(
            'Pick any image. A square logo with a plain background '
            'looks best on the welcome, login and home screens.',
            style: TextStyle(color: AppColors.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 12),
          OutlineButtonX(
            label: 'Choose from gallery',
            icon: Icons.photo_library_outlined,
            onPressed: _busy ? null : () => _pick(ImageSource.gallery),
          ),
          const SizedBox(height: 10),
          OutlineButtonX(
            label: 'Take photo with camera',
            icon: Icons.camera_alt_outlined,
            onPressed: _busy ? null : () => _pick(ImageSource.camera),
          ),
          if (_picked != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  const Text('New logo preview',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  const SizedBox(height: 14),
                  Container(
                    width: 160,
                    height: 160,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Image.memory(_picked!, fit: BoxFit.contain),
                  ),
                  const SizedBox(height: 8),
                  const Text('This is not applied yet.',
                      style: TextStyle(color: AppColors.textSecondary)),
                ]),
              ),
            ),
          ],
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Save and apply logo',
            trailing: Icons.check_circle_outline,
            loading: _saving,
            onPressed:
                (_picked == null || _busy || backendUnavailable) ? null : _save,
          ),
          const SizedBox(height: 10),
          OutlineButtonX(
            label: _resetting ? 'Resetting...' : 'Reset to default logo',
            icon: Icons.restart_alt_outlined,
            onPressed: (_busy || backendUnavailable) ? null : _reset,
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.tint,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 20, color: AppColors.primary),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'The in-app logo updates for all users immediately. '
                      'The home-screen launcher icon changes only with a '
                      'new app release.',
                      style: TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ),
                ]),
          ),
        ]),
        bottomNavigationBar: const AdminNav(index: 4),
      ),
    );
  }
}
