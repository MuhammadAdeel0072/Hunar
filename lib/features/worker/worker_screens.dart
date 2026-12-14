import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/data/bidding_logic.dart';
import '../../core/data/categories.dart';
import '../../core/data/journey_logic.dart'
    show feeStatusInfo, offerDocShape, statusLabel, workerOffersCategory;
import '../../core/data/notifications.dart';
import '../../core/data/providers.dart' show categoriesProvider, firebaseReady;
import 'profile_completeness.dart';
import '../../core/theme/app_colors.dart';
import '../../core/demo/demo_store.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/widgets.dart';
import '../chat/chat_screens.dart' show openChat;
import '../profile/local_profile.dart';

FirebaseFirestore get _db => FirebaseFirestore.instance;
String? get _uid =>
    firebaseReady ? FirebaseAuth.instance.currentUser?.uid : null;

void _snack(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

class WorkerNav extends StatelessWidget {
  const WorkerNav({super.key, required this.index});
  final int index;
  @override
  Widget build(BuildContext context) => NavigationBar(
        selectedIndex: index,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.tint,
        onDestinationSelected: (i) => context.go([
          '/worker',
          '/worker/requests',
          '/worker/jobs',
          '/chats',
          '/profile'
        ][i]),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          NavigationDestination(
              icon: Icon(Icons.inbox_outlined), label: 'Requests'),
          NavigationDestination(icon: Icon(Icons.work_outline), label: 'Jobs'),
          NavigationDestination(
              icon: Icon(Icons.chat_bubble_outline), label: 'Chats'),
          NavigationDestination(
              icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      );
}

/// SCR-112 Worker dashboard: availability, application/fee status, earnings.
class WorkerDashboardScreen extends StatelessWidget {
  const WorkerDashboardScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final me = _uid;
    return Scaffold(
      appBar: AppBar(
          leading: const AppBackButton(fallback: '/worker'),
          title: const Text('Worker dashboard')),
      body: me == null
          ? Center(
              child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('Sign in as a worker to see your dashboard.',
                    textAlign: TextAlign.center),
                const SizedBox(height: 16),
                SizedBox(
                    width: 220,
                    child: PrimaryButton(
                        label: 'Login', onPressed: () => context.go('/login'))),
                const SizedBox(height: 10),
                SizedBox(
                    width: 220,
                    child: OutlineButtonX(
                        label: 'View demo requests',
                        icon: Icons.inbox_outlined,
                        onPressed: () => context.go('/worker/requests'))),
              ]),
            ))
          : StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: _db.collection('workers').doc(me).snapshots(),
              builder: (context, snap) {
                if (snap.hasError) {
                  logLoadError('worker dashboard', snap.error!);
                }
                if (!snap.hasData && !snap.hasError) {
                  return const Center(child: CircularProgressIndicator());
                }
                final m = snap.data?.data();
                if (m == null) {
                  // No profile yet / backend not set up: alive demo dashboard
                  // plus the real next step, never a dead end (v5.1.1).
                  return ListView(
                      padding: const EdgeInsets.only(bottom: 16),
                      children: [
                        const DemoBanner(),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Card(
                                    child: ListTile(
                                  title: Row(children: [
                                    Flexible(
                                        child: Text('Bilal Hussain',
                                            style: TextStyle(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 17))),
                                    Padding(
                                        padding: EdgeInsets.only(left: 6),
                                        child: DemoBadge()),
                                  ]),
                                  subtitle: Text(
                                      'Electrician • Johar Town, Lahore\n'
                                      'Worker • Application: Approved • Fee: Paid'),
                                  isThreeLine: true,
                                )),
                                const SizedBox(height: 10),
                                const Card(
                                    child: ListTile(
                                  leading: Icon(Icons.payments_outlined,
                                      color: AppColors.primary),
                                  title: Text('Earnings: Rs. 12,500',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w700)),
                                  subtitle: Text('18 completed jobs (Demo)'),
                                )),
                                const SizedBox(height: 14),
                                PrimaryButton(
                                    label: 'Create worker profile',
                                    onPressed: () =>
                                        context.push('/worker/profile')),
                                const SizedBox(height: 10),
                                OutlineButtonX(
                                    label: 'View demo requests',
                                    icon: Icons.inbox_outlined,
                                    onPressed: () =>
                                        context.go('/worker/requests')),
                                const SizedBox(height: 10),
                                OutlineButtonX(
                                    label: 'Customer view',
                                    icon: Icons.home_outlined,
                                    onPressed: () => context.go('/home')),
                              ]),
                        ),
                      ]);
                }
                final status = m['status'] as String? ?? 'draft';
                final fee = feeStatusInfo(m);
                return ListView(padding: const EdgeInsets.all(16), children: [
                  Card(
                      child: ListTile(
                    leading: ProfileAvatar(
                        name: m['displayName'] as String? ?? 'Worker',
                        radius: 24),
                    title: Text(m['displayName'] as String? ?? 'Worker',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 17)),
                    subtitle: Text(
                        'Worker • ${m['mainTrade'] ?? ''} • ${m['areaLabel'] ?? ''}\n'
                        'Application: ${statusLabel(status)} • Fee: ${fee.label}'
                        '${status == 'approved' && fee.needsOverride ? '\nApproved before fee verification — the fee is still ${fee.label.toLowerCase()}.' : ''}'),
                    isThreeLine: true,
                  )),
                  const SizedBox(height: 10),
                  Card(
                      child: SwitchListTile(
                    title: const Text('Available for work'),
                    subtitle: Text(status == 'approved'
                        ? 'Customers can see you in search when this is on.'
                        : 'You appear in search after approval.'),
                    value: m['available'] == true,
                    onChanged: (v) async {
                      if (v && status != 'approved') {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text(
                                    'Admin approval comes first; then Available '
                                    'can be turned on. Submit your profile.')));
                        return;
                      }
                      try {
                        await _db
                            .collection('workers')
                            .doc(me)
                            .update({'available': v});
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: Text('Could not change availability.'
                                  '\nCode: $e')));
                        }
                      }
                    },
                  )),
                  const SizedBox(height: 10),
                  StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: _db
                        .collection('bookings')
                        .where('workerId', isEqualTo: me)
                        .where('status', isEqualTo: 'completed')
                        .snapshots(),
                    builder: (context, bs) {
                      if (bs.hasError) logLoadError('earnings', bs.error!);
                      final docs = bs.data?.docs ?? [];
                      final total = docs.fold<num>(
                          0,
                          (s, d) =>
                              s + ((d.data()['agreedPrice'] as num?) ?? 0));
                      return Card(
                          child: ListTile(
                        leading: const Icon(Icons.payments_outlined,
                            color: AppColors.primary),
                        title: Text('Earnings: ${pkr(total)}',
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(
                            '${docs.length} completed ${docs.length == 1 ? 'job' : 'jobs'}'),
                      ));
                    },
                  ),
                  const SizedBox(height: 14),
                  PrimaryButton(
                      label: 'Edit profile, services and fee',
                      onPressed: () => context.push('/worker/profile')),
                  const SizedBox(height: 10),
                  OutlineButtonX(
                      label: 'New requests near me',
                      icon: Icons.inbox_outlined,
                      onPressed: () => context.go('/worker/requests')),
                  const SizedBox(height: 10),
                  OutlineButtonX(
                      label: 'My jobs',
                      icon: Icons.work_outline,
                      onPressed: () => context.go('/worker/jobs')),
                  const SizedBox(height: 10),
                  OutlineButtonX(
                      label: 'Customer view',
                      icon: Icons.home_outlined,
                      onPressed: () => context.go('/home')),
                ]);
              },
            ),
      bottomNavigationBar: const WorkerNav(index: 0),
    );
  }
}

/// SCR-092..110 Worker onboarding/profile/services/fee in one working form.
/// The worker document never stores phone, CNIC or payment evidence: it is
/// publicly readable once approved. Fee proof references go to feePayments.
class WorkerProfileEditScreen extends ConsumerStatefulWidget {
  const WorkerProfileEditScreen({super.key});
  @override
  ConsumerState<WorkerProfileEditScreen> createState() =>
      _WorkerProfileEditState();
}

class _WorkerProfileEditState extends ConsumerState<WorkerProfileEditScreen> {
  final _name = TextEditingController();
  final _bio = TextEditingController();
  final _area = TextEditingController();
  final _fee = TextEditingController();
  final _radius = TextEditingController();
  final _experience = TextEditingController();
  final _services = TextEditingController();
  final _payRef = TextEditingController();

  /// Selected categories in selection order; the first is the
  /// primary trade mirrored into `mainTrade` on save (Phase 3,
  /// FR-PROF-002). Loaded from `categories[]`, falling back to the
  /// legacy single `mainTrade` for older documents.
  List<String> _selectedCategories = [];
  String _payMethod = 'EasyPaisa';
  String _status = 'draft';
  String _feeStatus = 'unpaid';
  String _rejectReason = '';
  bool _loaded = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // The completeness card recomputes as the worker types.
    for (final c in [_name, _bio, _area, _fee, _radius, _experience, _services]) {
      c.addListener(_onFieldChanged);
    }
    _load();
  }

  void _onFieldChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    for (final c in [
      _name, _bio, _area, _fee, _radius, _experience, _services, _payRef
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final me = _uid;
    if (me == null) {
      if (mounted) setState(() => _loaded = true);
      return;
    }
    try {
      final d = await _db.collection('workers').doc(me).get();
      final m = d.data() ?? {};
      if (!mounted) return;
      setState(() {
        _name.text = m['displayName'] as String? ?? '';
        _bio.text = m['bio'] as String? ?? '';
        _area.text = m['areaLabel'] as String? ?? '';
        _fee.text = '${(m['baseFee'] as num?) ?? ''}';
        _radius.text = '${(m['radiusKm'] as num?) ?? 10}';
        _experience.text = '${(m['experienceYears'] as num?) ?? ''}';
        final stored = (m['categories'] as List?)
                ?.whereType<String>()
                .where((c) => c.trim().isNotEmpty)
                .toList() ??
            const <String>[];
        final mainTrade = (m['mainTrade'] as String? ?? '').trim();
        _selectedCategories =
            stored.isNotEmpty ? stored : [if (mainTrade.isNotEmpty) mainTrade];
        _status = m['status'] as String? ?? 'draft';
        _feeStatus = m['feeStatus'] as String? ?? 'unpaid';
        _rejectReason = (m['rejectReason'] as String? ?? '').trim();
        final services = (m['services'] as List?) ?? const [];
        _services.text = services
            .whereType<Map>()
            .map((s) => '${s['name']}: ${s['price']}')
            .join('\n');
        _loaded = true;
      });
    } catch (e) {
      logLoadError('worker profile load', e);
      if (mounted) setState(() => _loaded = true);
    }
  }

  /// Live admin categories; empty means none seeded yet (or the
  /// stream has not answered), so the labelled bundled fallback is
  /// shown instead (FR-CAT-004).
  List<String> get _liveCategories =>
      ref.read(categoriesProvider).valueOrNull ?? const [];

  List<String> get _sanitizedCategories =>
      sanitizeCategories(_selectedCategories, _liveCategories);

  int? get _feeValue => int.tryParse(_fee.text.trim());
  double? get _radiusValue => double.tryParse(_radius.text.trim());
  int? get _experienceValue => int.tryParse(_experience.text.trim());

  List<String> get _missing => missingProfileFields(
        displayName: _name.text,
        categories: _sanitizedCategories,
        areaLabel: _area.text,
        bio: _bio.text,
        experienceYears: _experienceValue,
        radiusKm: _radiusValue,
        baseFee: _feeValue,
        services: parseServicesStrict(_services.text).services,
      );

  Future<void> _save({bool submit = false}) async {
    final me = _uid;
    if (me == null) return;
    // Strict input checks first: nothing invalid is stored and no
    // line is silently dropped (FR-PROF-003).
    final parsed = parseServicesStrict(_services.text);
    if (!parsed.isValid) {
      _snack(context, parsed.errors.join('\n'));
      return;
    }
    final badNumbers = <String>[
      if (_fee.text.trim().isNotEmpty && _feeValue == null) 'Base fee',
      if (_radius.text.trim().isNotEmpty && _radiusValue == null)
        'Radius km',
      if (_experience.text.trim().isNotEmpty && _experienceValue == null)
        'Years of experience',
    ];
    if (badNumbers.isNotEmpty) {
      _snack(context, 'Check these numbers: ${badNumbers.join(', ')}.');
      return;
    }
    if (_name.text.trim().length < 3) {
      _snack(context, 'Add your name (at least 3 characters).');
      return;
    }
    final categories = _sanitizedCategories;
    if (submit) {
      // Submission gate (FR-VERIF-003): complete profile plus a
      // verified e-mail. E-mail is the only verification channel
      // (Phase 2); a phone number never substitutes. Rules enforce
      // the same transition server-side.
      final missing = _missing;
      if (missing.isNotEmpty) {
        _snack(context,
            'Complete your profile first:\n${missing.map((m) => '• $m').join('\n')}');
        return;
      }
      final user = FirebaseAuth.instance.currentUser;
      var emailVerified = user?.emailVerified ?? false;
      if (!emailVerified && user != null) {
        try {
          await user.reload();
          emailVerified =
              FirebaseAuth.instance.currentUser?.emailVerified ?? false;
        } catch (_) {}
      }
      if (!emailVerified) {
        if (mounted) {
          _snack(context,
              'Verify your e-mail first (check your inbox for the '
              'verification link), then submit for review.');
        }
        return;
      }
    }
    setState(() => _busy = true);
    try {
      final docRef = _db.collection('workers').doc(me);
      final exists = (await docRef.get()).exists;
      final data = <String, dynamic>{
        'displayName': _name.text.trim(),
        // Multi-category list plus the primary-trade mirror older
        // readers (search, admin lists, demo data) still use.
        'categories': categories,
        'mainTrade': categories.isEmpty ? '' : categories.first,
        'bio': _bio.text.trim(),
        'areaLabel': _area.text.trim(),
        'baseFee': _feeValue ?? 0,
        'radiusKm': _radiusValue ?? 10,
        'experienceYears': _experienceValue ?? 0,
        'services': parsed.services,
        // Synced account photo on the public worker listing (v5.1.11).
        if (LocalProfile.instance.photoData != null)
          'photoData': LocalProfile.instance.photoData,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (!exists) {
        data.addAll({
          'status': 'draft',
          'available': false,
          'ratingAvg': 0,
          'reviewCount': 0,
          'feeStatus': 'unpaid',
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else if (submit && _status != 'approved') {
        data['status'] = 'under_review';
      }
      await docRef.set(data, SetOptions(merge: true));
      if (!exists && submit) {
        // Rules only allow creating as draft; move to review in a
        // second write so first-time submit reaches the admin queue.
        await docRef.update({'status': 'under_review'});
      }
      if (mounted) {
        setState(() {
          _selectedCategories = categories;
          if (submit && _status != 'approved') _status = 'under_review';
        });
        _snack(context,
            submit ? 'Sent for admin review.' : 'Worker profile saved.');
      }
    } catch (e) {
      if (mounted) {
        _snack(context,
            'Could not save your profile. Check the server setup.\nCode: $e');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submitFee() async {
    final me = _uid;
    if (_feeStatus == 'verified') {
      _snack(context, 'Your registration fee is already paid.');
      return;
    }
    if (_feeStatus == 'pending') {
      _snack(context,
          'Your fee payment is already sent and waiting for verification.');
      return;
    }
    if (me == null || _payRef.text.trim().isEmpty) {
      _snack(context, 'Enter the payment reference from your transfer.');
      return;
    }
    // The fee write merges into the worker document; without a saved
    // profile first it would create a broken partial document (and
    // the rules refuse it), so ask for the profile first.
    final profileExists =
        (await _db.collection('workers').doc(me).get()).exists;
    if (!profileExists) {
      if (mounted) {
        _snack(context,
            'Save your worker profile first, then send the fee payment.');
      }
      return;
    }
    setState(() => _busy = true);
    try {
      final settings = await _db.collection('settings').doc('fees').get();
      final amount = (settings.data()?['registrationFee'] as num?) ?? 500;
      await _db.collection('feePayments').add({
        'workerId': me,
        'workerName': _name.text.trim(),
        'method': _payMethod,
        'reference': _payRef.text.trim(),
        'amount': amount,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
      await _db
          .collection('workers')
          .doc(me)
          .set({'feeStatus': 'pending'}, SetOptions(merge: true));
      if (mounted) {
        setState(() => _feeStatus = 'pending');
        _snack(context, 'Fee payment sent for admin verification.');
      }
    } catch (e) {
      if (mounted) {
        _snack(context, 'Could not send the fee payment.\nCode: $e');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final live = categoriesAsync.valueOrNull ?? const <String>[];
    final categoriesLoading = categoriesAsync.isLoading && live.isEmpty;
    // Live admin categories win; the bundled list is only a
    // labelled fallback while none are seeded / reachable.
    final options = live.isNotEmpty
        ? live
        : [
            for (final c in fallbackCategories)
              if (c.name != 'More') c.name
          ];
    final staleSelected = _selectedCategories
        .where((c) => !options.contains(c))
        .toList();
    final missing = _missing;
    return Scaffold(
        appBar: AppBar(
            leading: const AppBackButton(fallback: '/worker'),
            title: const Text('Worker profile')),
        body: !_loaded
            ? const Center(child: CircularProgressIndicator())
            : ListView(padding: const EdgeInsets.all(16), children: [
                Card(
                    child: ListTile(
                  leading: const Icon(Icons.badge_outlined,
                      color: AppColors.primary),
                  title: Text('Worker • Application: ${statusLabel(_status)}'),
                  subtitle: Text('Registration fee: ${feeStatusInfo({
                        'feeStatus': _feeStatus
                      }).label}'),
                )),
                if (_status == 'rejected' && _rejectReason.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Card(
                      child: ListTile(
                    leading: const Icon(Icons.feedback_outlined,
                        color: AppColors.primary),
                    title: const Text('Admin feedback'),
                    subtitle: Text(
                        '$_rejectReason\nFix the items below, then '
                        'resubmit for review.'),
                    isThreeLine: true,
                  )),
                ],
                if (_status == 'suspended') ...[
                  const SizedBox(height: 10),
                  const Card(
                      child: ListTile(
                    leading: Icon(Icons.block_outlined,
                        color: AppColors.primary),
                    title: Text('Account suspended'),
                    subtitle: Text(
                        'Your profile is not shown to customers and '
                        'cannot be resubmitted. Contact support.'),
                  )),
                ],
                const SizedBox(height: 10),
                Card(
                    child: ListTile(
                  leading: Icon(
                      missing.isEmpty
                          ? Icons.check_circle_outline
                          : Icons.pending_actions_outlined,
                      color: AppColors.primary),
                  title: Text(missing.isEmpty
                      ? 'Profile complete'
                      : 'Profile incomplete'),
                  subtitle: Text(missing.isEmpty
                      ? (_status == 'approved'
                          ? 'Your approved profile is complete.'
                          : 'Ready to submit for admin review.')
                      : 'To submit for review, add:\n'
                          '${missing.map((m) => '• $m').join('\n')}'),
                )),
                const SizedBox(height: 14),
                OutlineButtonX(
                    label: 'Add / change profile photo',
                    icon: Icons.photo_camera_outlined,
                    onPressed: () => context.push('/edit-profile')),
                const SizedBox(height: 10),
                AppField(
                    controller: _name,
                    hint: 'Display name',
                    icon: Icons.person_outline),
                const SizedBox(height: 10),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Your categories (pick at least one)',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                ),
                const SizedBox(height: 6),
                if (categoriesLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Row(children: [
                      SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2)),
                      SizedBox(width: 10),
                      Text('Loading categories…'),
                    ]),
                  )
                else ...[
                  if (live.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 6),
                      child: Text(
                          'Starter list — live categories are not '
                          'available yet.',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 12.5)),
                    ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final c in options)
                          FilterChip(
                            label: Text(c),
                            selected: _selectedCategories.contains(c),
                            onSelected: (on) => setState(() {
                              if (on) {
                                if (_selectedCategories.length >=
                                    maxCategories) {
                                  _snack(context,
                                      'Pick at most $maxCategories categories.');
                                } else {
                                  _selectedCategories = [
                                    ..._selectedCategories,
                                    c
                                  ];
                                }
                              } else {
                                _selectedCategories = _selectedCategories
                                    .where((x) => x != c)
                                    .toList();
                              }
                            }),
                          ),
                      ],
                    ),
                  ),
                  if (staleSelected.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                          'No longer available: '
                          '${staleSelected.join(', ')} — removed when '
                          'you save.',
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 12.5)),
                    ),
                ],
                const SizedBox(height: 10),
                AppField(
                    controller: _area,
                    hint: 'Base area, e.g. Johar Town, Lahore',
                    icon: Icons.place_outlined),
                const SizedBox(height: 10),
                OutlineButtonX(
                    label: 'Set base point on map',
                    icon: Icons.map_outlined,
                    onPressed: () => context.push(
                        '/location-picker?returnTo=/worker/profile&purpose=workerBase')),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                      child: AppField(
                          controller: _fee,
                          hint: 'Base fee Rs.',
                          keyboard: TextInputType.number)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: AppField(
                          controller: _radius,
                          hint: 'Radius km',
                          keyboard: TextInputType.number)),
                ]),
                const SizedBox(height: 10),
                AppField(
                    controller: _experience,
                    hint: 'Years of experience',
                    keyboard: TextInputType.number),
                const SizedBox(height: 10),
                AppField(
                    controller: _bio, hint: 'About your work', maxLines: 3),
                const SizedBox(height: 10),
                const Text(
                    'Services and prices (one per line, e.g. Fan repair: 500)',
                    style:
                        TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 6),
                AppField(
                    controller: _services,
                    hint: 'Fan repair: 500',
                    maxLines: 4),
                const SizedBox(height: 16),
                PrimaryButton(
                    label: 'Save profile', loading: _busy, onPressed: _save),
                const SizedBox(height: 10),
                if (_status != 'approved' &&
                    _status != 'under_review' &&
                    _status != 'suspended')
                  OutlineButtonX(
                      label: _status == 'rejected'
                          ? 'Resubmit for admin review'
                          : 'Submit for admin review',
                      icon: Icons.send_outlined,
                      onPressed: () => _save(submit: true)),
                const Divider(height: 36),
                const Text('Registration fee',
                    style:
                        TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 6),
                const Text(
                    'Pay the registration fee to the merchant account shown by admin, then send the transfer reference here. The admin sees your fee status (Paid, Pending or Unpaid) and verifies it against the statement. Approval is the admin decision and is not blocked by the fee: submit your profile, send the fee, and once approved you can switch Available on.',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _payMethod,
                  decoration: const InputDecoration(labelText: 'Paid by'),
                  items: const [
                    DropdownMenuItem(
                        value: 'EasyPaisa', child: Text('EasyPaisa')),
                    DropdownMenuItem(
                        value: 'JazzCash', child: Text('JazzCash')),
                    DropdownMenuItem(
                        value: 'Bank', child: Text('Bank transfer')),
                  ],
                  onChanged: (v) =>
                      setState(() => _payMethod = v ?? 'EasyPaisa'),
                ),
                const SizedBox(height: 10),
                AppField(controller: _payRef, hint: 'Transfer reference / TID'),
                const SizedBox(height: 10),
                PrimaryButton(
                    label: 'Send fee payment for verification',
                    loading: _busy,
                    onPressed: _submitFee),
                const SizedBox(height: 24),
              ]),
      );
  }
}

/// SCR-114/115 Open requests matching my trade; make an offer.
class WorkerRequestsScreen extends StatefulWidget {
  const WorkerRequestsScreen({super.key});
  @override
  State<WorkerRequestsScreen> createState() => _WorkerRequestsState();
}

class _WorkerRequestsState extends State<WorkerRequestsScreen> {
  bool _showDemo = false;
  int _retry = 0;

  /// Real requests decided in this session (offer sent / declined):
  /// hidden immediately, restored if the backend write fails.
  final Set<String> _hidden = {};

  Widget _demoRequests({VoidCallback? onRetry}) => ListenableBuilder(
        listenable: DemoStore.instance,
        builder: (context, _) {
          // Pending-only: accepted/declined demo requests are filtered
          // out from persisted decisions and never reappear (v5.1.7).
          final pending = DemoStore.instance.workerRequests();
          return ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              DemoBanner(onRetry: onRetry),
              const SizedBox(height: 8),
              if (pending.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                      'No new requests. Accepted and declined requests do not come back.',
                      textAlign: TextAlign.center),
                ),
              for (final r in pending)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                      child: Row(children: [
                                    Flexible(
                                        child: Text(
                                            '${r.category} • ${r.areaLabel}',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w700))),
                                    const Padding(
                                        padding: EdgeInsets.only(left: 6),
                                        child: DemoBadge()),
                                  ])),
                                  Text(pkr(r.price),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primary)),
                                ]),
                            const SizedBox(height: 4),
                            Text(r.description),
                            const SizedBox(height: 10),
                            Wrap(spacing: 10, runSpacing: 8, children: [
                              FilledButton(
                                  onPressed: () {
                                    final booking = DemoStore.instance
                                        .acceptWorkerRequest(r);
                                    _snack(context,
                                        'Demo offer sent; a job has been created.');
                                    context.push('/booking/${booking.id}');
                                  },
                                  child: const Text('Make offer')),
                              OutlinedButton(
                                  onPressed: () {
                                    DemoStore.instance
                                        .declineWorkerRequest(r.id);
                                    _snack(context, 'Demo request declined.');
                                  },
                                  child: const Text('Decline')),
                              OutlinedButton.icon(
                                  onPressed: () => openChat(
                                      context, 'demo_customer',
                                      otherName: 'Customer (Demo)'),
                                  icon: const Icon(Icons.chat_bubble_outline,
                                      size: 18),
                                  label: const Text('Chat')),
                            ]),
                          ]),
                    ),
                  ),
                ),
            ],
          );
        },
      );

  Future<void> _offer(
      BuildContext context,
      QueryDocumentSnapshot<Map<String, dynamic>> request,
      String myName) async {
    final price = TextEditingController(
        text: '${(request.data()['proposedPrice'] as num?) ?? ''}');
    final message = TextEditingController();
    final eta = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Make an offer'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: price,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Your price (Rs.)')),
          TextField(
              controller: eta,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Arrival time (minutes)')),
          TextField(
              controller: message,
              decoration:
                  const InputDecoration(labelText: 'Message (optional)')),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Send offer')),
        ],
      ),
    );
    final p = int.tryParse(price.text.trim());
    if (ok != true || p == null || p <= 0 || _uid == null) return;
    // Disappear immediately; come back only if the write fails.
    if (mounted) setState(() => _hidden.add(request.id));
    try {
      // One batch: the offer, the request counter and my decided
      // list move together, so a failure cannot leave a half-sent
      // offer or a request that reappears (v5.1.7/v5.1.8).
      // Deterministic id: one bid document per professional per
      // request (FR-BID-002); a second active bid cannot be created.
      final offerRef =
          _db.collection('offers').doc(offerDocId(request.id, _uid!));
      final existing = await offerRef.get();
      if (existing.exists && bidActive(existing.data() ?? {})) {
        if (mounted) setState(() => _hidden.remove(request.id));
        if (context.mounted) {
          _snack(context,
              'You already have an active bid on this request. Edit or withdraw it from My bids.');
        }
        return;
      }
      final batch = _db.batch();
      batch.set(
        offerRef,
        offerDocShape(
          requestId: request.id,
          workerId: _uid!,
          workerName: myName,
          category: request.data()['category'] as String? ?? '',
          price: p,
          etaMinutes: int.tryParse(eta.text.trim()),
          message: message.text.trim(),
          createdAt: FieldValue.serverTimestamp(),
        ),
      );
      batch.update(request.reference, {'offerCount': FieldValue.increment(1)});
      batch.update(_db.collection('workers').doc(_uid), {
        'offeredRequestIds': FieldValue.arrayUnion([request.id])
      });
      await batch.commit();
      await sendNotification(
        userId: request.data()['customerId'] as String? ?? '',
        type: 'new_offer',
        title: 'New offer from $myName',
        body: '${request.data()['category'] ?? ''} • ${pkr(p)}',
        requestId: request.id,
      );
      if (context.mounted) _snack(context, 'Offer sent.');
    } on FirebaseException catch (e) {
      if (mounted) setState(() => _hidden.remove(request.id));
      if (context.mounted) {
        _snack(context,
            'Could not send the offer. Please try again.\nCode: ${e.code}');
      }
    } catch (_) {
      if (mounted) setState(() => _hidden.remove(request.id));
      if (context.mounted) {
        _snack(context,
            'Could not send the offer. Please try again.\nCode: internal');
      }
    }
  }

  /// Declining persists on my own worker doc; the request leaves my
  /// incoming list immediately and never comes back (v5.1.7).
  Future<void> _decline(
      QueryDocumentSnapshot<Map<String, dynamic>> request) async {
    if (_uid == null) return;
    setState(() => _hidden.add(request.id));
    try {
      await _db.collection('workers').doc(_uid).update({
        'declinedRequestIds': FieldValue.arrayUnion([request.id])
      });
      if (mounted) _snack(context, 'Request declined.');
    } on FirebaseException catch (e) {
      if (mounted) {
        setState(() => _hidden.remove(request.id));
        _snack(context,
            'Could not decline this request. Please try again.\nCode: ${e.code}');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _hidden.remove(request.id));
        _snack(context,
            'Could not decline this request. Please try again.\nCode: internal');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = _uid;
    return Scaffold(
      appBar: AppBar(
          leading: const AppBackButton(fallback: '/worker'),
          title: const Text('New requests'),
          actions: [
            TextButton(
                onPressed: () => context.push('/worker/bids'),
                child: const Text('My bids')),
            OutlinedButton(onPressed: () => context.push('/worker/wallet'), child: const Text('Wallet')),
          ]),
      body: _showDemo
          ? _demoRequests(
              onRetry: () => setState(() {
                    _showDemo = false;
                    _retry++;
                  }))
          : me == null
              ? FriendlyEmpty(
                  icon: Icons.inbox_outlined,
                  title: 'Sign in as a worker',
                  subtitle: 'Sign in as a worker to see new requests.',
                  actionLabel: 'Login',
                  onAction: () => context.go('/login'),
                  demoLabel: 'View demo requests',
                  onDemo: () => setState(() => _showDemo = true),
                )
              : FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                  key: ValueKey(_retry),
                  future: _db.collection('workers').doc(me).get(),
                  builder: (context, ws) {
                    if (ws.hasError) {
                      logLoadError('worker profile for requests', ws.error!);
                      return _demoRequests(
                          onRetry: () => setState(() => _retry++));
                    }
                    if (!ws.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final workerData = ws.data!.data() ?? const {};
                    final trade = workerData['mainTrade'] as String? ?? '';
                    final hasCategories =
                        (workerData['categories'] as List?)?.isNotEmpty ??
                            false;
                    final myName =
                        ws.data!.data()?['displayName'] as String? ?? 'Worker';
                    final decided = <String>{
                      ...((ws.data!.data()?['declinedRequestIds'] as List?) ??
                              const [])
                          .map((e) => '$e'),
                      ...((ws.data!.data()?['offeredRequestIds'] as List?) ??
                              const [])
                          .map((e) => '$e'),
                    };
                    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      // Rules-provable query: only requests this worker was
                      // notified about (onRequestCreated sets notifiedWorkerIds);
                      // status/category filtered client-side, no composite index.
                      stream: _db
                          .collection('requests')
                          .where('notifiedWorkerIds', arrayContains: me)
                          .limit(50)
                          .snapshots(),
                      builder: (context, snap) {
                        if (snap.hasError) {
                          logLoadError('worker requests', snap.error!);
                          return _demoRequests(
                              onRetry: () => setState(() => _retry++));
                        }
                        if (!snap.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        final docs = snap.data!.docs
                            .where((d) =>
                                workerData['status'] == 'approved' &&
                                biddingOpen(
                                    {...d.data(),
                                      if (d.data()['expiresAt'] is Timestamp)
                                        'expiresAt': (d.data()['expiresAt']
                                                as Timestamp)
                                            .toDate()},
                                    DateTime.now()) &&
                                !_hidden.contains(d.id) &&
                                !decided.contains(d.id) &&
                                d.data()['customerId'] != me &&
                                ((trade.isEmpty && !hasCategories) ||
                                    workerOffersCategory(workerData,
                                        d.data()['category'] as String? ??
                                            '')) &&
                                (d.data()['targetWorkerId'] == null ||
                                    d.data()['targetWorkerId'] == me))
                            .toList();
                        if (docs.isEmpty) {
                          return FriendlyEmpty(
                            icon: Icons.inbox_outlined,
                            title: 'No new requests yet',
                            subtitle:
                                'New requests for your trade will appear here live.',
                            demoLabel: 'View demo requests',
                            onDemo: () => setState(() => _showDemo = true),
                          );
                        }
                        return ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: docs.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, i) {
                            final d = docs[i];
                            final r = d.data();
                            final loc = (r['location'] as Map?) ?? const {};
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                                child: Text(
                                                    '${r['category'] ?? ''} • ${r['subService'] ?? ''}',
                                                    style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w700))),
                                            Text(
                                                pkr((r['proposedPrice']
                                                        as num?) ??
                                                    0),
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.primary)),
                                          ]),
                                      const SizedBox(height: 4),
                                      Text(r['description'] as String? ?? ''),
                                      Text(
                                          '${loc['areaLabel'] ?? ''} • ${r['offerCount'] ?? 0} bids • ${bidTimeRemaining((r['expiresAt'] as Timestamp?)?.toDate(), DateTime.now())}',
                                          style: const TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 12.5)),
                                      const SizedBox(height: 10),
                                      Wrap(
                                          spacing: 10,
                                          runSpacing: 8,
                                          children: [
                                            FilledButton(
                                                onPressed: () =>
                                                    _offer(context, d, myName),
                                                child:
                                                    const Text('Make offer')),
                                            OutlinedButton(
                                                onPressed: () => _decline(d),
                                                child: const Text('Decline')),
                                          ]),
                                    ]),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
      bottomNavigationBar: const WorkerNav(index: 1),
    );
  }
}

/// SCR-116/117 My jobs (bookings where I am the worker).
class WorkerJobsScreen extends StatefulWidget {
  const WorkerJobsScreen({super.key});
  @override
  State<WorkerJobsScreen> createState() => _WorkerJobsState();
}

class _WorkerJobsState extends State<WorkerJobsScreen> {
  bool _showDemo = false;
  int _retry = 0;

  Widget _demoJobs({VoidCallback? onRetry}) => ListenableBuilder(
        listenable: DemoStore.instance,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            DemoBanner(onRetry: onRetry),
            const SizedBox(height: 8),
            for (final b in DemoStore.instance.bookings())
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Card(
                  child: ListTile(
                    title: Row(children: [
                      Flexible(
                          child: Text(b.category,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700))),
                      const Padding(
                          padding: EdgeInsets.only(left: 6),
                          child: DemoBadge()),
                    ]),
                    subtitle: Text(
                        'Status: ${statusLabel(b.status)} • ${b.workerName}'),
                    trailing: Text(pkr(b.price),
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary)),
                    onTap: () => context.push('/booking/${b.id}'),
                  ),
                ),
              ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final me = _uid;
    return Scaffold(
      appBar: AppBar(
          leading: const AppBackButton(fallback: '/worker'),
          title: const Text('My jobs')),
      body: _showDemo
          ? _demoJobs(
              onRetry: () => setState(() {
                    _showDemo = false;
                    _retry++;
                  }))
          : me == null
              ? FriendlyEmpty(
                  icon: Icons.work_outline,
                  title: 'Sign in as a worker',
                  subtitle: 'Sign in as a worker to see your jobs.',
                  actionLabel: 'Login',
                  onAction: () => context.go('/login'),
                  demoLabel: 'View demo jobs',
                  onDemo: () => setState(() => _showDemo = true),
                )
              : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  key: ValueKey(_retry),
                  stream: _db
                      .collection('bookings')
                      .where('workerId', isEqualTo: me)
                      .snapshots(),
                  builder: (context, snap) {
                    if (snap.hasError) {
                      logLoadError('worker jobs', snap.error!);
                      return _demoJobs(onRetry: () => setState(() => _retry++));
                    }
                    if (!snap.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final docs = snap.data!.docs;
                    if (docs.isEmpty) {
                      return FriendlyEmpty(
                        icon: Icons.work_outline,
                        title: 'No jobs yet',
                        subtitle:
                            'Send offers on new requests; once booked, the job will appear here.',
                        actionLabel: 'View new requests',
                        onAction: () => context.go('/worker/requests'),
                        demoLabel: 'View demo jobs',
                        onDemo: () => setState(() => _showDemo = true),
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: docs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final b = docs[i].data();
                        return Card(
                          child: ListTile(
                            title: Text(b['category'] as String? ?? 'Job',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            subtitle:
                                Text('Status: ${statusLabel(b['status'])}'),
                            trailing: Text(pkr((b['agreedPrice'] as num?) ?? 0),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary)),
                            onTap: () => context.push('/booking/${docs[i].id}'),
                          ),
                        );
                      },
                    );
                  },
                ),
      bottomNavigationBar: const WorkerNav(index: 2),
    );
  }
}


/// Phase 5 (FR-BID-003/007): my bids — edit/withdraw before close,
/// accept/reject customer counteroffers. Chat opens here because a
/// bid exists (FR-CHAT-001).
class MyBidsScreen extends StatelessWidget {
  const MyBidsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final me = _uid;
    return Scaffold(
      appBar: AppBar(
          leading: const AppBackButton(fallback: '/worker/requests'),
          title: const Text('My bids')),
      body: me == null
          ? const FriendlyEmpty(
              icon: Icons.gavel_outlined,
              title: 'Sign in as a worker',
              subtitle: 'Your bids will appear here.')
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _db
                  .collection('offers')
                  .where('workerId', isEqualTo: me)
                  .limit(50)
                  .snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snap.data!.docs;
                if (docs.isEmpty) {
                  return const FriendlyEmpty(
                      icon: Icons.gavel_outlined,
                      title: 'No bids yet',
                      subtitle: 'Bids you send will appear here.');
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final d = docs[i];
                    final o = d.data();
                    final active = bidActive(o);
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  '${o['category'] ?? ''} • ${pkr((o['price'] as num?) ?? 0)} • ${statusLabel(o['status'])}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                              if ('${o['message'] ?? ''}'.isNotEmpty)
                                Text('${o['message']}'),
                              if (o['status'] == 'countered')
                                Text(
                                    'Customer counter-offer: ${pkr((o['counterPrice'] as num?) ?? 0)}',
                                    style: const TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600)),
                              const SizedBox(height: 8),
                              Wrap(spacing: 8, runSpacing: 8, children: [
                                if (chatAvailableForBid(o))
                                  OutlinedButton.icon(
                                      onPressed: () async {
                                        final req = await _db
                                            .collection('requests')
                                            .doc('${o['requestId']}')
                                            .get();
                                        if (context.mounted) {
                                          openChat(context,
                                              '${req.data()?['customerId'] ?? ''}',
                                              otherName: 'Customer',
                                              requestId: '${o['requestId']}');
                                        }
                                      },
                                      icon: const Icon(
                                          Icons.chat_bubble_outline,
                                          size: 18),
                                      label: const Text('Chat')),
                                if (o['status'] == 'countered') ...[
                                  FilledButton(
                                      onPressed: () => d.reference.update({
                                            'price': o['counterPrice'],
                                            'counterAccepted': true,
                                            'status': 'pending',
                                          }),
                                      child: const Text('Accept counter')),
                                  OutlinedButton(
                                      onPressed: () => d.reference.update({
                                            'counterPrice': null,
                                            'counterAccepted': false,
                                            'status': 'pending',
                                          }),
                                      child: const Text('Reject counter')),
                                ],
                                if (active) ...[
                                  OutlinedButton(
                                      onPressed: () async {
                                        final ctrl = TextEditingController(
                                            text: '${o['price'] ?? ''}');
                                        final ok = await showDialog<bool>(
                                          context: context,
                                          builder: (_) => AlertDialog(
                                            title: const Text('Edit bid'),
                                            content: TextField(
                                                controller: ctrl,
                                                keyboardType:
                                                    TextInputType.number,
                                                decoration:
                                                    const InputDecoration(
                                                        labelText:
                                                            'Your price (Rs.)')),
                                            actions: [
                                              TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                          context, false),
                                                  child: const Text('Cancel')),
                                              FilledButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                          context, true),
                                                  child: const Text('Save')),
                                            ],
                                          ),
                                        );
                                        final v =
                                            int.tryParse(ctrl.text.trim());
                                        if (ok == true && v != null && v > 0) {
                                          await d.reference.update({
                                            'price': v,
                                            'counterAccepted': false,
                                            'status': 'pending',
                                          });
                                        }
                                      },
                                      child: const Text('Edit')),
                                  OutlinedButton(
                                      onPressed: () => d.reference
                                          .update({'status': 'withdrawn'}),
                                      child: const Text('Withdraw')),
                                ],
                              ]),
                            ]),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
