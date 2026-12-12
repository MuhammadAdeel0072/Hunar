import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import 'admin_device.dart';

class AdminDeviceTransferScreen extends ConsumerStatefulWidget {
  const AdminDeviceTransferScreen({super.key});

  @override
  ConsumerState<AdminDeviceTransferScreen> createState() =>
      _AdminDeviceTransferScreenState();
}

class _AdminDeviceTransferScreenState
    extends ConsumerState<AdminDeviceTransferScreen> {
  final _code = TextEditingController();
  bool _checking = true;
  bool _busy = false;
  bool _isCurrentDevice = false;
  String? _error;
  String? _transferCode;
  String? _expiresAt;

  @override
  void initState() {
    super.initState();
    _checkDevice();
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _checkDevice() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw StateError('Sign in with the admin account first.');
      }
      final claims = (await user.getIdTokenResult(true)).claims;
      if (claims?['adminRole'] == null) {
        throw StateError('This account is not authorised for admin access.');
      }
      await adminCallable('registerAdminDevice');
      if (mounted) {
        setState(() => _isCurrentDevice = true);
      }
    } on FirebaseFunctionsException catch (error) {
      if (mounted && error.code == 'failed-precondition') {
        setState(() => _isCurrentDevice = false);
      } else if (mounted) {
        setState(
            () => _error = error.message ?? 'Could not verify this device.');
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(() => _error = error.message ?? 'Admin sign-in expired.');
      }
    } on PlatformException catch (error) {
      if (mounted) {
        setState(
            () => _error = error.message ?? 'Could not identify this device.');
      }
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _createTransferCode() async {
    setState(() {
      _busy = true;
      _error = null;
      _transferCode = null;
    });
    try {
      final result = await adminCallable('createAdminDeviceTransfer');
      final data = Map<String, dynamic>.from(result as Map);
      if (mounted) {
        setState(() {
          _transferCode = data['code'] as String?;
          _expiresAt = data['expiresAt'] as String?;
        });
      }
    } on FirebaseFunctionsException catch (error) {
      if (mounted) {
        setState(() =>
            _error = error.message ?? 'Could not create a transfer code.');
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(() => _error = error.message ?? 'Admin sign-in expired.');
      }
    } on PlatformException catch (error) {
      if (mounted) {
        setState(
            () => _error = error.message ?? 'Could not identify this device.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _transferToThisDevice() async {
    final code = _code.text.trim().toUpperCase();
    if (!RegExp(r'^[A-F0-9]{8}$').hasMatch(code)) {
      setState(
          () => _error = 'Enter the 8-character code shown on the old device.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await adminCallable('transferAdminDevice', {'code': code});
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        ref.invalidate(adminDeviceAccessProvider(user.uid));
      }
      if (mounted) context.go('/admin');
    } on FirebaseFunctionsException catch (error) {
      if (mounted) {
        setState(() => _error = error.message ?? 'Device transfer failed.');
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(() => _error = error.message ?? 'Admin sign-in expired.');
      }
    } on PlatformException catch (error) {
      if (mounted) {
        setState(
            () => _error = error.message ?? 'Could not identify this device.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Admin device access'),
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/'),
          ),
        ),
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: _checking
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(28),
                              child: CircularProgressIndicator(),
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Icon(
                                _isCurrentDevice
                                    ? Icons.phonelink_lock
                                    : Icons.swap_horiz,
                                size: 44,
                                color: AppColors.primary,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _isCurrentDevice
                                    ? 'Move admin access'
                                    : 'Transfer admin access here',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontSize: 20, fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _isCurrentDevice
                                    ? 'Generate a one-time code on this phone, then enter it on your new phone. This phone will lose admin access after the code is used.'
                                    : 'Enter the one-time code from your currently enrolled phone. The code expires after 10 minutes and can only be used once.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: AppColors.textSecondary),
                              ),
                              if (_error != null) ...[
                                const SizedBox(height: 16),
                                Text(_error!,
                                    style: const TextStyle(
                                        color: AppColors.danger)),
                              ],
                              if (_isCurrentDevice) ...[
                                const SizedBox(height: 22),
                                if (_transferCode != null) ...[
                                  SelectableText(
                                    _transferCode!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        fontSize: 28,
                                        letterSpacing: 4,
                                        fontWeight: FontWeight.w700),
                                  ),
                                  TextButton.icon(
                                    onPressed: () async {
                                      await Clipboard.setData(
                                          ClipboardData(text: _transferCode!));
                                    },
                                    icon: const Icon(Icons.copy),
                                    label: const Text('Copy transfer code'),
                                  ),
                                  if (_expiresAt != null)
                                    Text(
                                      'Expires at $_expiresAt',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 12),
                                    ),
                                ],
                                FilledButton.icon(
                                  onPressed: _busy ? null : _createTransferCode,
                                  icon: _busy
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2),
                                        )
                                      : const Icon(Icons.key_outlined),
                                  label: Text(_busy
                                      ? 'Creating code…'
                                      : 'Generate transfer code'),
                                ),
                              ] else ...[
                                const SizedBox(height: 22),
                                TextField(
                                  controller: _code,
                                  enabled: !_busy,
                                  textCapitalization:
                                      TextCapitalization.characters,
                                  maxLength: 8,
                                  textAlign: TextAlign.center,
                                  decoration: const InputDecoration(
                                    labelText: 'One-time transfer code',
                                    counterText: '',
                                  ),
                                ),
                                FilledButton.icon(
                                  onPressed:
                                      _busy ? null : _transferToThisDevice,
                                  icon: _busy
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2),
                                        )
                                      : const Icon(Icons.phonelink_setup),
                                  label: Text(_busy
                                      ? 'Transferring…'
                                      : 'Move admin access to this phone'),
                                ),
                              ],
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
