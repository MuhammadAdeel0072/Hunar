import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/models/models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/customer_nav.dart';
import '../../core/widgets/widgets.dart';
import 'profile_repository.dart';

class ProfileOverviewScreen extends ConsumerStatefulWidget {
  const ProfileOverviewScreen({super.key, this.workerOnly = false});

  final bool workerOnly;

  @override
  ConsumerState<ProfileOverviewScreen> createState() =>
      _ProfileOverviewScreenState();
}

class _ProfileOverviewScreenState extends ConsumerState<ProfileOverviewScreen> {
  late Future<ProfileData> _profileFuture;
  bool _uploadingPhoto = false;

  @override
  void initState() {
    super.initState();
    _profileFuture = ref.read(profileRepositoryProvider).loadCurrentProfile();
  }

  Future<void> _openEditor() async {
    await context.push('/screen/70');
    if (mounted) {
      setState(() {
        _profileFuture =
            ref.read(profileRepositoryProvider).loadCurrentProfile();
      });
    }
  }

  Future<void> _changePhoto(ProfileData profile) async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 82,
        maxWidth: 1600,
      );
      if (image == null || !mounted) return;
      setState(() => _uploadingPhoto = true);
      final url = await ref.read(profileRepositoryProvider).uploadPhoto(
            profile,
            await image.readAsBytes(),
            image.mimeType ?? 'image/jpeg',
          );
      if (!mounted) return;
      setState(() {
        _profileFuture = Future.value(profile.copyWith(photoUrl: url));
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile photo updated.')),
      );
    } on ProfileException catch (error) {
      _showMessage(error.message);
    } catch (error, stackTrace) {
      debugPrint('Profile photo upload failed: $error\n$stackTrace');
      _showMessage('Could not upload your photo. Please try again.');
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  void _showMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: FutureBuilder<ProfileData>(
            future: _profileFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                final error = snapshot.error;
                final requiresSignIn =
                    error is ProfileException && error.requiresSignIn;
                return _ProfileMessage(
                  message: error is ProfileException
                      ? error.message
                      : 'Could not load your profile. Check your connection and try again.',
                  actionLabel: requiresSignIn ? 'Sign in' : 'Try again',
                  onPressed: requiresSignIn
                      ? () => context.push('/login')
                      : () => setState(() {
                            _profileFuture = ref
                                .read(profileRepositoryProvider)
                                .loadCurrentProfile();
                          }),
                );
              }

              final profile = snapshot.data!;
              if (widget.workerOnly && !profile.isWorker) {
                return const _ProfileMessage(
                  message: 'This profile is available to worker accounts.',
                );
              }

              return Column(
                children: [
                  _ProfileHeader(
                    profile: profile,
                    uploadingPhoto: _uploadingPhoto,
                    onPhotoTap: () => _changePhoto(profile),
                    workerOnly: widget.workerOnly,
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        _ProfileActionTile(
                          icon: Icons.edit_outlined,
                          title: 'Edit profile',
                          subtitle: 'Update your details and photo',
                          onTap: _openEditor,
                        ),
                        if (widget.workerOnly) ...[
                          const SizedBox(height: 8),
                          _ProfileDetailTile(
                            label: 'Approval status',
                            value: profile.workerStatus
                                .replaceAll('_', ' ')
                                .split(' ')
                                .map((word) => word.isEmpty
                                    ? word
                                    : '${word[0].toUpperCase()}${word.substring(1)}')
                                .join(' '),
                          ),
                          _ProfileDetailTile(
                            label: 'Customer visibility',
                            value:
                                profile.available ? 'Available' : 'Unavailable',
                          ),
                          _ProfileDetailTile(
                            label: 'Main service',
                            value: profile.mainTrade,
                          ),
                          _ProfileDetailTile(
                            label: 'Service area',
                            value: profile.areaLabel,
                          ),
                          _ProfileDetailTile(
                            label: 'Experience',
                            value: profile.experienceYears == 1
                                ? '1 year'
                                : '${profile.experienceYears} years',
                          ),
                          if (profile.bio.isNotEmpty)
                            _ProfileDetailTile(
                              label: 'About',
                              value: profile.bio,
                            ),
                        ] else ...[
                          const SizedBox(height: 8),
                          _ProfileDetailTile(
                            label: 'Phone number',
                            value: profile.phone.isEmpty
                                ? 'Not added'
                                : profile.phone,
                          ),
                          _ProfileDetailTile(
                            label: 'Language',
                            value:
                                profile.language == 'ur' ? 'Urdu' : 'English',
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        bottomNavigationBar:
            widget.workerOnly ? null : const CustomerNav(index: 4),
      );
}

class ProfileEditScreen extends ConsumerStatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  ConsumerState<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends ConsumerState<ProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _serviceController = TextEditingController();
  final _areaController = TextEditingController();
  final _experienceController = TextEditingController();
  final _bioController = TextEditingController();
  final _picker = ImagePicker();
  ProfileData? _profile;
  String _language = 'en';
  String? _loadError;
  bool _loading = true;
  bool _saving = false;
  bool _uploadingPhoto = false;
  bool _loadErrorRequiresSignIn = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _serviceController.dispose();
    _areaController.dispose();
    _experienceController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final profile =
          await ref.read(profileRepositoryProvider).loadCurrentProfile();
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _language = profile.language == 'ur' ? 'ur' : 'en';
        _nameController.text = profile.name;
        _serviceController.text = profile.mainTrade;
        _areaController.text = profile.areaLabel;
        _experienceController.text = profile.experienceYears == 0
            ? ''
            : profile.experienceYears.toString();
        _bioController.text = profile.bio;
        _loading = false;
      });
    } on ProfileException catch (error) {
      if (mounted) {
        setState(() {
          _loadError = error.message;
          _loadErrorRequiresSignIn = error.requiresSignIn;
          _loading = false;
        });
      }
    } catch (error, stackTrace) {
      debugPrint('Could not load profile for editing: $error\n$stackTrace');
      if (mounted) {
        setState(() {
          _loadError = 'Could not load your profile. Check your connection.';
          _loadErrorRequiresSignIn = false;
          _loading = false;
        });
      }
    }
  }

  Future<void> _changePhoto() async {
    final profile = _profile;
    if (profile == null) return;
    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 82,
        maxWidth: 1600,
      );
      if (image == null || !mounted) return;
      setState(() => _uploadingPhoto = true);
      final url = await ref.read(profileRepositoryProvider).uploadPhoto(
            profile,
            await image.readAsBytes(),
            image.mimeType ?? 'image/jpeg',
          );
      if (!mounted) return;
      setState(() => _profile = profile.copyWith(photoUrl: url));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile photo updated.')),
      );
    } on ProfileException catch (error) {
      _showMessage(error.message);
    } catch (error, stackTrace) {
      debugPrint('Profile photo upload failed: $error\n$stackTrace');
      _showMessage('Could not upload your photo. Please try again.');
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  Future<void> _chooseBaseLocation() async {
    final profile = _profile!;
    final location = await context.push<LocationPoint>(
      '/location-picker?mode=worker',
      extra: profile.baseLocation,
    );
    if (location == null || !mounted) return;
    final area = location.areaLabel.isEmpty
        ? _areaController.text.trim()
        : location.areaLabel;
    setState(() {
      _areaController.text = area;
      _profile = profile.copyWith(
        baseLocation: location,
        areaLabel: area,
      );
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final profile = _profile;
    if (profile == null) return;

    setState(() => _saving = true);
    try {
      final updated = await ref.read(profileRepositoryProvider).saveProfile(
            profile.copyWith(
              name: _nameController.text.trim(),
              language: _language,
              mainTrade: _serviceController.text.trim(),
              areaLabel: _areaController.text.trim(),
              bio: _bioController.text.trim(),
              experienceYears:
                  int.tryParse(_experienceController.text.trim()) ?? 0,
            ),
          );
      if (!mounted) return;
      context.pop(updated);
    } on ProfileException catch (error) {
      _showMessage(error.message);
    } catch (error, stackTrace) {
      debugPrint('Profile update failed: $error\n$stackTrace');
      _showMessage('Could not save your profile. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          leading: RouteBackButton(
              fallbackLocation:
                  _profile?.isWorker == true ? '/screen/37' : '/screen/69'),
          title: const Text('Edit profile'),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _loadError != null
                ? _ProfileMessage(
                    message: _loadError!,
                    actionLabel:
                        _loadErrorRequiresSignIn ? 'Sign in' : 'Try again',
                    onPressed: _loadErrorRequiresSignIn
                        ? () => context.go('/login')
                        : _loadProfile,
                  )
                : _buildForm(_profile!),
        bottomNavigationBar:
            _loading || _loadError != null ? null : _buildSaveButton(),
      );

  Widget _buildForm(ProfileData profile) => Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Column(
                children: [
                  _ProfileAvatar(
                    name: profile.name,
                    photoUrl: profile.photoUrl,
                    uploading: _uploadingPhoto,
                    onTap: _changePhoto,
                    radius: 48,
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: _uploadingPhoto ? null : _changePhoto,
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Change photo'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('profile-name-field'),
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Full name'),
              validator: (value) {
                final name = value?.trim() ?? '';
                if (name.isEmpty) return 'Enter your name.';
                if (name.length > 80) {
                  return 'Name must be 80 characters or less.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: profile.phone,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Verified phone number',
                helperText:
                    'Your verified sign-in number cannot be changed here.',
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _language,
              decoration: const InputDecoration(labelText: 'Language'),
              items: const [
                DropdownMenuItem(value: 'en', child: Text('English')),
                DropdownMenuItem(value: 'ur', child: Text('Urdu')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _language = value);
              },
            ),
            if (profile.email.isNotEmpty) ...[
              const SizedBox(height: 12),
              TextFormField(
                initialValue: profile.email,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  helperText:
                      'Email sign-in details are managed by your account.',
                ),
              ),
            ],
            if (profile.isWorker) ...[
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('profile-service-field'),
                controller: _serviceController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Main service'),
                validator: (value) => value?.trim().isNotEmpty == true
                    ? null
                    : 'Enter your main service.',
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _areaController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Service area'),
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.location_on_outlined),
                title: const Text('Service base location'),
                subtitle: Text(
                  profile.baseLocation == null
                      ? 'Choose the map pin customers will search around'
                      : profile.baseLocation!.areaLabel.isEmpty
                          ? 'Location selected'
                          : profile.baseLocation!.areaLabel,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: _chooseBaseLocation,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Available for customer jobs'),
                subtitle: Text(
                  profile.workerStatus != 'approved'
                      ? 'Availability can be enabled after admin approval'
                      : profile.baseLocation == null
                          ? 'Choose a service base location first'
                          : 'Customers can find and message you while enabled',
                ),
                value: profile.available,
                onChanged: profile.workerStatus == 'approved' &&
                        profile.baseLocation != null
                    ? (available) => setState(() {
                          _profile = _profile!.copyWith(available: available);
                        })
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _experienceController,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'Years of experience'),
                validator: (value) {
                  final years = int.tryParse(value?.trim() ?? '');
                  if (years == null || years < 0 || years > 70) {
                    return 'Enter a number from 0 to 70.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _bioController,
                maxLines: 4,
                maxLength: 500,
                decoration: const InputDecoration(
                  labelText: 'About your work',
                  hintText: 'Describe your experience and services',
                ),
              ),
            ],
          ],
        ),
      );

  Widget _buildSaveButton() => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Save changes'),
            ),
          ),
        ),
      );
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.profile,
    required this.uploadingPhoto,
    required this.onPhotoTap,
    required this.workerOnly,
  });

  final ProfileData profile;
  final bool uploadingPhoto;
  final VoidCallback onPhotoTap;
  final bool workerOnly;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        color: AppColors.primary,
        child: Column(
          children: [
            _ProfileAvatar(
              name: profile.name,
              photoUrl: profile.photoUrl,
              uploading: uploadingPhoto,
              onTap: onPhotoTap,
              radius: 44,
            ),
            const SizedBox(height: 10),
            Text(
              profile.name.isEmpty ? 'Your profile' : profile.name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (profile.phone.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                profile.phone,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
            ],
            const SizedBox(height: 4),
            Text(
              workerOnly
                  ? (profile.mainTrade.isEmpty
                      ? 'Worker profile'
                      : profile.mainTrade)
                  : 'Customer profile',
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
      );
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({
    required this.name,
    required this.photoUrl,
    required this.uploading,
    required this.onTap,
    required this.radius,
  });

  final String name;
  final String photoUrl;
  final bool uploading;
  final VoidCallback onTap;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return Semantics(
      button: true,
      label: 'Change profile photo',
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: uploading ? null : onTap,
        child: Stack(
          children: [
            CircleAvatar(
              radius: radius,
              backgroundColor: AppColors.tint,
              child: photoUrl.isEmpty
                  ? Text(
                      initial,
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: radius * 0.7,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  : ClipOval(
                      child: Image.network(
                        photoUrl,
                        width: radius * 2,
                        height: radius * 2,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.broken_image_outlined),
                      ),
                    ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: CircleAvatar(
                radius: 15,
                backgroundColor: Colors.white,
                child: uploading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(
                        Icons.photo_camera_outlined,
                        size: 17,
                        color: AppColors.primary,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileActionTile extends StatelessWidget {
  const _ProfileActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: Icon(icon, color: AppColors.primary),
          title:
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      );
}

class _ProfileDetailTile extends StatelessWidget {
  const _ProfileDetailTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          title: Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          subtitle: Text(
            value.isEmpty ? 'Not added yet' : value,
            style: const TextStyle(color: AppColors.text),
          ),
        ),
      );
}

class _ProfileMessage extends StatelessWidget {
  const _ProfileMessage({
    required this.message,
    this.actionLabel,
    this.onPressed,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.account_circle_outlined,
                  size: 52, color: AppColors.primary),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
              if (actionLabel != null && onPressed != null) ...[
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: onPressed,
                  child: Text(actionLabel!),
                ),
              ],
            ],
          ),
        ),
      );
}
