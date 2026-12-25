import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/data/bidding_logic.dart';
import '../../core/data/journey_logic.dart'
    show
        feeStatusInfo,
        haversineKm,
        offerDocShape,
        statusLabel,
        workerOffersCategory;
import '../../core/data/lifecycle.dart' show quoteStatusFor, roundOf;
import '../../core/data/notifications.dart';
import '../../core/data/registration_fee_payment.dart';
import '../../core/data/request_details.dart';
import '../../core/data/trade_approval.dart';
import '../../core/data/verification_repository.dart';
import '../../core/data/wallet_logic.dart';
import '../../core/data/worker_private.dart';
import '../../core/data/providers.dart'
    show adminClaimsProvider, categoriesProvider, firebaseReady;
import 'profile_completeness.dart';
import 'trade_applications.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/ui_kit.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/widgets.dart';
import '../../core/widgets/actor_nav.dart';
import '../../core/widgets/notification_badge.dart';
import '../../core/widgets/worker_section_badge.dart';
import '../auth/auth_screens.dart' show authRepoProvider;

export '../../core/widgets/actor_nav.dart' show WorkerNav;
import '../chat/chat_screens.dart' show openChat;
import '../../core/profile_photo.dart' show PhotoAvatar;
import '../../core/widgets/pull_to_refresh.dart';
import '../../core/widgets/registration_fee_gate.dart';

FirebaseFirestore get _db => FirebaseFirestore.instance;
String? get _uid =>
    firebaseReady ? FirebaseAuth.instance.currentUser?.uid : null;

void _snack(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

/// Whether [request] should be offered to this worker as a new request.
/// Used by the request list and the dashboard count, so both agree.
bool requestOpenForWorker({
  required String workerId,
  required Map<String, dynamic> worker,
  required String requestId,
  required Map<String, dynamic> request,
  required DateTime now,
  Set<String> decided = const {},
}) {
  final answered = <String>{
    ...decided,
    // Kept publicly by older app versions.
    ...((worker['declinedRequestIds'] as List?) ?? const []).map((e) => '$e'),
    ...((worker['offeredRequestIds'] as List?) ?? const []).map((e) => '$e'),
  };
  return worker['status'] == 'approved' &&
      biddingOpen({
        ...request,
        if (request['expiresAt'] is Timestamp)
          'expiresAt': (request['expiresAt'] as Timestamp).toDate()
      }, now) &&
      !answered.contains(requestId) &&
      request['customerId'] != workerId &&
      workerOffersCategory(worker, request['category'] as String? ?? '') &&
      (request['targetWorkerId'] == null ||
          request['targetWorkerId'] == workerId);
}

/// Exact completed-earnings total for a worker.
///
/// The sum aggregate needs a composite index including the summed
/// field (workerId + status + agreedPrice); where that index is
/// not deployed Firestore rejects the aggregate with
/// FAILED_PRECONDITION, which showed as "Earnings could not be
/// loaded". Fall back to an exact paginated document sum over the
/// worker's own bookings (single-field workerId index, completed
/// filtered client-side) so earnings always load.
({num total, int jobs}) foldCompletedEarnings(
    Iterable<Map<String, dynamic>> bookings) {
  num total = 0;
  var jobs = 0;
  for (final b in bookings) {
    if (b['status'] != 'completed') continue;
    jobs++;
    final price = b['agreedPrice'];
    if (price is num) total += price;
  }
  return (total: total, jobs: jobs);
}

Future<({num total, int jobs})> loadWorkerEarnings(
    FirebaseFirestore db, String workerId) async {
  try {
    final snap = await db
        .collection('bookings')
        .where('workerId', isEqualTo: workerId)
        .where('status', isEqualTo: 'completed')
        .aggregate(sum('agreedPrice'), count())
        .get();
    return (total: snap.getSum('agreedPrice') ?? 0, jobs: snap.count ?? 0);
  } catch (e) {
    logLoadError('earnings aggregate', e);
    final all = <Map<String, dynamic>>[];
    Query<Map<String, dynamic>> page = db
        .collection('bookings')
        .where('workerId', isEqualTo: workerId)
        .limit(500);
    while (true) {
      final snap = await page.get();
      all.addAll(snap.docs.map((d) => d.data()));
      if (snap.docs.length < 500) break;
      page = db
          .collection('bookings')
          .where('workerId', isEqualTo: workerId)
          .startAfterDocument(snap.docs.last)
          .limit(500);
    }
    return foldCompletedEarnings(all);
  }
}

/// SCR-112 Worker dashboard: availability, application/fee status, earnings.
class WorkerDashboardScreen extends StatefulWidget {
  const WorkerDashboardScreen({super.key});
  @override
  State<WorkerDashboardScreen> createState() => _WorkerDashboardState();
}

class _WorkerDashboardState extends State<WorkerDashboardScreen> {
  int _retry = 0;
  bool _payingFee = false;
  Future<void> _payFee(String uid) async {
    if (_payingFee) return;
    setState(() => _payingFee = true);
    try {
      final r = await payRegistrationFeeThroughWallet(_db, uid);
      if (mounted) _snack(context, registrationFeePaymentMessage(r));
    } catch (e) {
      if (mounted) _snack(context, registrationFeePaymentErrorMessage(e));
    } finally {
      if (mounted) setState(() => _payingFee = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = _uid;
    return Scaffold(
      appBar: AppBar(
          automaticallyImplyLeading: false,
          // Match the customer/admin dashboard headers: green
          // gradient with white title and actions, same layout.
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          flexibleSpace: const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.primaryPressed],
              ),
            ),
          ),
          title: const Text('Worker dashboard',
              style: TextStyle(color: Colors.white)),
          actions: [
            IconButton(
              icon: const NotificationBadgeIcon(color: Colors.white),
              tooltip: 'Notifications',
              onPressed: () => context.push('/worker/notifications'),
            ),
          ]),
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
              ]),
            ))
          : StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              key: ValueKey(_retry),
              stream: _db.collection('workers').doc(me).snapshots(),
              builder: (context, snap) {
                if (snap.hasError) {
                  logLoadError('worker dashboard', snap.error!);
                  return FriendlyEmpty(
                    icon: Icons.cloud_off_outlined,
                    title: 'Dashboard could not be loaded',
                    subtitle: 'Check your internet connection and try again.',
                    actionLabel: 'Retry',
                    onAction: () => setState(() => _retry++),
                  );
                }
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final m = snap.data?.data();
                if (m == null) {
                  // No worker profile yet: genuine empty state with the
                  // real next step; no sample identity or earnings.
                  return FriendlyEmpty(
                    icon: Icons.handyman_outlined,
                    title: 'No worker profile yet',
                    subtitle:
                        'Create your worker profile to apply for approval and start receiving requests.',
                    actionLabel: 'Create worker profile',
                    onAction: () => context.push('/worker/profile'),
                  );
                }
                final status = m['status'] as String? ?? 'draft';
                final fee = feeStatusInfo(m);
                return HunarPullToRefresh(
                    // Real reload: bump the stream key so the worker
                    // document re-subscribes instead of a no-op rebuild.
                    onRefresh: () async {
                      if (mounted) setState(() => _retry++);
                    },
                    child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        children: [
                          Row(children: [
                            PhotoAvatar(
                                name: m['displayName'] as String? ?? 'Worker',
                                photoData: m['photoData'] as String?,
                                photoUrl: m['photoUrl'] as String?,
                                radius: 26),
                            const SizedBox(width: AppSpace.md),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text(m['displayName'] as String? ?? 'Worker',
                                      style: AppType.title),
                                  Text(
                                      '${m['mainTrade'] ?? ''} • ${m['areaLabel'] ?? ''}',
                                      style: AppType.caption),
                                ])),
                            IconButton(
                                tooltip: 'Edit profile, services and fee',
                                onPressed: () =>
                                    context.push('/worker/profile'),
                                icon: const Icon(Icons.edit_outlined)),
                          ]),
                          const SizedBox(height: AppSpace.md),
                          RegistrationFeeGate(
                              builder: (context, feeOn) => Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Wrap(
                                            spacing: AppSpace.sm,
                                            runSpacing: AppSpace.sm,
                                            children: [
                                              StatusBadge(
                                                  label:
                                                      'Application: ${statusLabel(status)}',
                                                  tone: statusTone(status)),
                                              if (feeOn)
                                                StatusBadge(
                                                    label: 'Fee: ${fee.label}',
                                                    tone: statusTone(
                                                        m['feeStatus'] ??
                                                            'unpaid')),
                                            ]),
                                        if (feeOn && fee.needsOverride) ...[
                                          const SizedBox(height: AppSpace.sm),
                                          Row(children: [
                                            Expanded(
                                                child: Text(
                                                    'Registration fee is ${fee.label.toLowerCase()}. Pay it through your wallet when ready.',
                                                    style: AppType.caption)),
                                            TextButton(
                                                onPressed: _payingFee
                                                    ? null
                                                    : () => _payFee(me),
                                                child: Text(_payingFee
                                                    ? 'Paying...'
                                                    : 'Pay through wallet')),
                                          ]),
                                        ],
                                      ])),
                          const SizedBox(height: AppSpace.lg),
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
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                          content: Text(
                                              'Could not change availability.'
                                              '')));
                                }
                              }
                            },
                          )),
                          const SizedBox(height: AppSpace.md),
                          _DashboardWork(workerId: me, worker: m),
                          const SizedBox(height: AppSpace.md),
                          // Earnings: server aggregate with exact
                          // paginated fallback (missing composite
                          // index must not break the card).
                          FutureBuilder<({num total, int jobs})>(
                            key: ValueKey('earnings-$_retry'),
                            future: loadWorkerEarnings(_db, me),
                            builder: (context, bs) {
                              if (bs.hasError) {
                                logLoadError('earnings', bs.error!);
                                return Card(
                                    child: ListTile(
                                  leading: const Icon(Icons.cloud_off_outlined,
                                      color: AppColors.primary),
                                  title: const Text(
                                      'Earnings could not be loaded',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w700)),
                                  subtitle: Text(describeLoadError(bs.error!)),
                                  trailing: TextButton(
                                    onPressed: () => setState(() => _retry++),
                                    child: const Text('Retry'),
                                  ),
                                ));
                              }
                              if (!bs.hasData) {
                                return const Card(
                                    child: ListTile(
                                  leading: Icon(Icons.payments_outlined,
                                      color: AppColors.primary),
                                  title: Text('Loading earnings…'),
                                ));
                              }
                              final total = bs.data!.total;
                              final jobs = bs.data!.jobs;
                              return Card(
                                  child: ListTile(
                                leading: const Icon(Icons.payments_outlined,
                                    color: AppColors.primary),
                                title: Text('Earnings: ${pkr(total)}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700)),
                                subtitle: Text(
                                    '$jobs completed ${jobs == 1 ? 'job' : 'jobs'}'),
                              ));
                            },
                          ),
                          const SizedBox(height: AppSpace.md),
                          PrimaryButton(
                              label: 'Edit profile, services and fee',
                              onPressed: () => context.push('/worker/profile')),
                          const SizedBox(height: AppSpace.md),
                          OutlineButtonX(
                              label: 'My bids',
                              icon: Icons.gavel_outlined,
                              onPressed: () => context.push('/worker/bids')),
                        ]));
              },
            ),
      bottomNavigationBar: const WorkerNav(index: 0),
    );
  }
}

/// New requests, active jobs and wallet, in order of urgency,
/// from the same queries as the Requests, Jobs and Wallet screens.
class _DashboardWork extends StatelessWidget {
  const _DashboardWork({required this.workerId, required this.worker});
  final String workerId;
  final Map<String, dynamic> worker;

  static const _activeStatuses = {
    'awaiting_acceptance',
    'booked',
    'on_the_way',
    'in_progress',
    'done_by_worker',
  };

  @override
  Widget build(BuildContext context) =>
      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _db
            .collection('bookings')
            .where('workerId', isEqualTo: workerId)
            .snapshots(),
        builder: (context, bs) {
          if (bs.hasError) logLoadError('dashboard jobs', bs.error!);
          final jobs = bs.data?.docs.map((d) => d.data()).toList();
          final active = jobs
              ?.where((b) => _activeStatuses.contains(b['status']))
              .toList();
          final waiting = active
                  ?.where((b) => b['status'] == 'awaiting_acceptance')
                  .length ??
              0;
          final unknown = bs.hasError ? 'Not available' : '…';
          return Column(children: [
            IntrinsicHeight(
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: StreamBuilder<Set<String>>(
                          stream: WorkerPrivate(workerId).decided(),
                          builder: (context, ds) => StreamBuilder<
                                  QuerySnapshot<Map<String, dynamic>>>(
                                stream: _db
                                    .collection('requests')
                                    .where('notifiedWorkerIds',
                                        arrayContains: workerId)
                                    .limit(50)
                                    .snapshots(),
                                builder: (context, rs) {
                                  if (rs.hasError) {
                                    logLoadError(
                                        'dashboard requests', rs.error!);
                                  }
                                  final now = DateTime.now();
                                  final count = rs.data?.docs
                                      .where((d) => requestOpenForWorker(
                                          workerId: workerId,
                                          worker: worker,
                                          requestId: d.id,
                                          request: d.data(),
                                          decided: ds.data ?? const {},
                                          now: now))
                                      .length;
                                  return StatTile(
                                      label: 'New requests',
                                      compact: true,
                                      value: count == null
                                          ? (rs.hasError
                                              ? 'Not available'
                                              : '…')
                                          : '$count',
                                      caption: 'In your trade',
                                      icon: Icons.inbox_outlined,
                                      tone: AppTone.info,
                                      onTap: () =>
                                          context.go('/worker/requests'));
                                },
                              )),
                    ),
                    const SizedBox(width: AppSpace.md),
                    Expanded(
                      child: StatTile(
                          label: 'Active jobs',
                          compact: true,
                          value: active == null ? unknown : '${active.length}',
                          caption: active == null
                              ? null
                              : waiting > 0
                                  ? '$waiting to accept'
                                  : 'None to accept',
                          icon: Icons.work_outline,
                          tone: waiting > 0 ? AppTone.warning : AppTone.success,
                          onTap: () => context.go('/worker/jobs')),
                    ),
                  ]),
            ),
            const SizedBox(height: AppSpace.md),
            _DashboardWallet(workerId: workerId),
          ]);
        },
      );
}

/// Wallet balance and the way into the wallet, which is not on the
/// bottom navigation.
class _DashboardWallet extends StatelessWidget {
  const _DashboardWallet({required this.workerId});
  final String workerId;

  @override
  Widget build(BuildContext context) =>
      StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _db.collection('wallets').doc(workerId).snapshots(),
        builder: (context, snap) {
          if (snap.hasError) logLoadError('dashboard wallet', snap.error!);
          final b =
              snap.hasData ? WalletBalances.from(snap.data!.data()) : null;
          final due = b != null && b.availablePaisa < 0;
          String rs(int paisa) => 'Rs. ${(paisa / 100).toStringAsFixed(2)}';
          return StatTile(
              label: 'Wallet',
              value: b == null
                  ? (snap.hasError ? 'Not available' : '…')
                  : rs(b.availablePaisa),
              caption: b == null
                  ? 'Open wallet'
                  : due
                      ? 'Amount due. Top up to clear it.'
                      : 'Available • Reserved ${rs(b.reservedPaisa)}',
              icon: Icons.account_balance_wallet_outlined,
              tone: due ? AppTone.danger : AppTone.success,
              onTap: () => context.push('/worker/wallet'));
        },
      );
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
  final _phone = TextEditingController();
  String _email = '';
  final _bio = TextEditingController();
  final _bioFocus = FocusNode();
  final _bioKey = GlobalKey();
  final _area = TextEditingController();
  final _fee = TextEditingController();
  final _radius = TextEditingController();
  final _experience = TextEditingController();
  final _services = TextEditingController();

  /// Selected categories in selection order; the first is the
  /// primary trade mirrored into `mainTrade` on save (Phase 3,
  /// FR-PROF-002). Loaded from `categories[]`, falling back to the
  /// legacy single `mainTrade` for older documents.
  List<String> _selectedCategories = [];
  String _status = 'draft';
  String _feeStatus = 'unpaid';
  String _rejectReason = '';
  String _photoData = '';
  String _photoUrl = '';
  num _ratingAvg = 0;
  num _reviewCount = 0;
  bool _available = false;
  bool _loaded = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // The completeness card recomputes as the worker types.
    for (final c in [
      _name,
      _phone,
      _bio,
      _area,
      _fee,
      _radius,
      _experience,
      _services
    ]) {
      c.addListener(_onFieldChanged);
    }
    _load();
  }

  void _onFieldChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    for (final sub in _verificationSubs) {
      sub.cancel();
    }
    _bioFocus.dispose();
    for (final c in [
      _name,
      _phone,
      _bio,
      _area,
      _fee,
      _radius,
      _experience,
      _services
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
      if (_verificationSubs.isEmpty) _watchVerification(me);
      final d = await _db.collection('workers').doc(me).get();
      final m = d.data() ?? {};
      final userDoc = await _db.collection('users').doc(me).get();
      final um = userDoc.data() ?? {};
      await WorkerPrivate(me).tidy(m);
      final hasBase = await WorkerPrivate(me).hasBase();
      if (!mounted) return;
      setState(() {
        _hasBase = hasBase;
        _name.text = m['displayName'] as String? ?? '';
        _phone.text = um['mobile'] as String? ?? '';
        _email = FirebaseAuth.instance.currentUser?.email ??
            (um['email'] as String? ?? '');
        _bio.text = m['bio'] as String? ?? '';
        // Rescue: a bio typed via the photo/edit screen used to be
        // saved to users/{uid}.bio, which completeness never reads.
        // Prefill the longer text so saving writes it to workers/.
        final userBio = (um['bio'] as String? ?? '').trim();
        if (userBio.length > _bio.text.trim().length) _bio.text = userBio;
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
        _photoData =
            m['photoData'] as String? ?? um['photoData'] as String? ?? '';
        _photoUrl = m['photoUrl'] as String? ?? um['photoUrl'] as String? ?? '';
        _ratingAvg = m['ratingAvg'] as num? ?? 0;
        _reviewCount = m['reviewCount'] as num? ?? 0;
        _available = m['available'] == true;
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

  /// Live admin categories; empty means none configured yet (or the
  /// stream has not answered), so the labelled bundled fallback is
  /// shown instead (FR-CAT-004).
  List<String> get _liveCategories =>
      ref.read(categoriesProvider).valueOrNull ?? const [];

  List<String> get _sanitizedCategories =>
      sanitizeCategories(_selectedCategories, _liveCategories);

  int? get _feeValue => int.tryParse(_fee.text.trim());
  double? get _radiusValue => double.tryParse(_radius.text.trim());
  int? get _experienceValue => int.tryParse(_experience.text.trim());

  bool _hasBase = false;
  List<String> get _missing => missingProfileFields(
        contactPhone: _phone.text,
        displayName: _name.text,
        categories: _sanitizedCategories,
        areaLabel: _area.text,
        bio: _bio.text,
        experienceYears: _experienceValue,
        radiusKm: _radiusValue,
        baseFee: _feeValue,
        services: parseServicesStrict(_services.text).services,
        hasBasePoint: _hasBase,
        tradesToApplyFor: _status == 'approved' ? const [] : _tradesToApplyFor,
      );

  /// Trade applications and the identity result, live.
  List<Map<String, dynamic>> _applications = const [];
  Map<String, dynamic>? _identity;
  List<String> _approvedTrades = const [];
  final _verificationSubs = <StreamSubscription<Object?>>[];

  List<String> get _tradesToApplyFor => tradesWithoutApplication(
      _sanitizedCategories, _applications,
      approved: _approvedTrades);

  void _watchVerification(String me) {
    final repository = VerificationRepository();
    _verificationSubs.addAll([
      repository.applicationsOf(me).listen((list) {
        if (mounted) setState(() => _applications = list);
      }, onError: (Object e) => logLoadError('trade applications', e)),
      repository.identityOf(me).listen((d) {
        if (mounted) setState(() => _identity = d);
      }, onError: (Object e) => logLoadError('identity result', e)),
      _db.collection('workers').doc(me).snapshots().listen((d) {
        if (mounted) {
          setState(() => _approvedTrades = approvedTradesOf(d.data() ?? {}));
        }
      }, onError: (Object e) => logLoadError('approved trades', e)),
    ]);
  }

  /// Sends the evidence for one trade. The trade also has to be one of
  /// the saved categories, so a new choice is saved with it.
  Future<void> _apply(String trade) async {
    final me = _uid;
    if (me == null) return;
    final current = _applications
        .where((a) => a['trade'] == trade)
        .firstOrNull?['evidence'];
    final evidence = await showTradeApplicationSheet(context,
        trade: trade,
        initial: current is Map ? current.cast<String, dynamic>() : const {});
    if (evidence == null || !mounted) return;
    try {
      await VerificationRepository()
          .apply(uid: me, trade: trade, evidence: evidence);
      final profile = _db.collection('workers').doc(me);
      if ((await profile.get()).exists) {
        await profile.update({
          'categories': FieldValue.arrayUnion([trade])
        });
      }
      if (mounted) _snack(context, '$trade: sent for review.');
    } on VerificationException catch (e) {
      if (mounted) _snack(context, e.message);
    } catch (e) {
      logLoadError('trade application', e);
      if (mounted) {
        _snack(context,
            'Could not send it. Check your connection and try again.');
      }
    }
  }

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
      if (_radius.text.trim().isNotEmpty && _radiusValue == null) 'Radius km',
      if (_experience.text.trim().isNotEmpty && _experienceValue == null)
        'Years of experience',
    ];
    if (badNumbers.isNotEmpty) {
      _snack(context, 'Check these numbers: ${badNumbers.join(', ')}.');
      return;
    }
    if (_phone.text.trim().isNotEmpty && !isValidContactPhone(_phone.text)) {
      _snack(
          context, 'Enter a valid contact phone number (e.g. 03xx-xxxxxxx).');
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
          _snack(
              context,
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
        // readers (search, admin lists) still use.
        'categories': categories,
        // Customers see the main trade, so a waiting one never replaces
        // an approved one.
        if (const ['approved', 'suspended'].contains(_status)) ...{
          if (categories.where(_approvedTrades.contains).firstOrNull
              case final trade?)
            'mainTrade': trade,
        } else
          'mainTrade': categories.isEmpty ? '' : categories.first,
        'bio': _bio.text.trim(),
        'areaLabel': _area.text.trim(),
        'baseFee': _feeValue ?? 0,
        'radiusKm': _radiusValue ?? 10,
        'experienceYears': _experienceValue ?? 0,
        'services': parsed.services,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (!exists) {
        data.addAll({
          'status': 'draft',
          'available': false,
          'ratingAvg': 0,
          'reviewCount': 0,
          'ratingSum': 0,
          'feeStatus': 'unpaid',
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else if (submit && _status != 'approved') {
        data['status'] = 'under_review';
        data['submittedAt'] = FieldValue.serverTimestamp();
      }
      await docRef.set(data, SetOptions(merge: true));
      // Contact phone lives only on the private users/{uid} document
      // (admin/owner readable), never on the public worker document.
      // Empty input never overwrites a stored number.
      final phone = _phone.text.trim();
      if (phone.isNotEmpty) {
        final userRef = _db.collection('users').doc(me);
        if ((await userRef.get()).exists) {
          await userRef.set({'mobile': phone}, SetOptions(merge: true));
        } else {
          await userRef.set({
            'name': _name.text.trim(),
            'email': _email,
            'mobile': phone,
            'roles': ['worker'],
            'status': 'active',
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      }
      if (!exists && submit) {
        // Rules only allow creating as draft; move to review in a
        // second write so first-time submit reaches the admin queue.
        await docRef.update({
          'status': 'under_review',
          'submittedAt': FieldValue.serverTimestamp(),
        });
      }
      if (mounted) {
        setState(() {
          _selectedCategories = categories;
          if (submit && _status != 'approved') _status = 'under_review';
        });
        final remaining = _missing;
        _snack(
            context,
            submit
                ? 'Sent for admin review.'
                : remaining.isEmpty
                    ? 'Worker profile saved. Profile complete — ready '
                        'to submit for admin review.'
                    : 'Worker profile saved. Still missing:\n'
                        '${remaining.map((m) => '• $m').join('\n')}');
      }
    } catch (e) {
      if (mounted) {
        _snack(context,
            'Could not save your profile. Check your connection and try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _headerChip(IconData icon, String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(999)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 15, color: AppColors.primary),
          const SizedBox(width: 5),
          Flexible(
              child: Text(label,
                  style: const TextStyle(
                      color: AppColors.primaryPressed,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700))),
        ]),
      );

  Widget _headerContact(IconData icon, String value) =>
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, size: 16, color: Colors.white),
        const SizedBox(width: 7),
        Flexible(
            child: Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600))),
      ]);

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final live = categoriesAsync.valueOrNull ?? const <String>[];
    final categoriesLoading = categoriesAsync.isLoading && live.isEmpty;
    // Live admin categories only; empty is a genuine empty state.
    final options = live;
    final staleSelected =
        _selectedCategories.where((c) => !options.contains(c)).toList();
    final missing = _missing;
    return Scaffold(
      bottomNavigationBar: const WorkerNav(index: 4),
      appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text('Worker profile')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Premium profile header: circle photo, name, contact,
        // application status — then managed sections below.
        Container(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, AppColors.primaryPressed],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x330E7C46),
                  blurRadius: 18,
                  offset: Offset(0, 8)),
            ],
          ),
          child: Column(children: [
            Stack(children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                    color: Colors.white, shape: BoxShape.circle),
                child: PhotoAvatar(
                    name: _name.text,
                    photoData: _photoData,
                    photoUrl: _photoUrl,
                    radius: 46),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () async {
                      await context.push('/edit-profile?actor=worker');
                      if (mounted) await _load();
                    },
                    child: const Padding(
                      padding: EdgeInsets.all(AppSpace.md),
                      child: Icon(Icons.photo_camera_outlined,
                          size: 20,
                          color: AppColors.primary,
                          semanticLabel: 'Change photo'),
                    ),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            Text(_name.text.trim().isEmpty ? 'Your name' : _name.text.trim(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800)),
            if (_selectedCategories.isNotEmpty ||
                _area.text.trim().isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                  [
                    if (_selectedCategories.isNotEmpty)
                      _selectedCategories.join(' • '),
                    if (_area.text.trim().isNotEmpty) _area.text.trim(),
                  ].join('  ·  '),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Color(0xFFD9F2E4), fontSize: 13.5)),
            ],
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14)),
              child: Column(children: [
                _headerContact(
                    Icons.phone_outlined,
                    _phone.text.trim().isEmpty
                        ? 'Contact number not added'
                        : _phone.text.trim()),
                const SizedBox(height: 6),
                _headerContact(Icons.email_outlined,
                    _email.isEmpty ? 'Email not added' : _email),
              ]),
            ),
            const SizedBox(height: 12),
            RegistrationFeeGate(
                builder: (context, feeOn) => Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _headerChip(
                              _status == 'approved'
                                  ? Icons.verified_outlined
                                  : Icons.badge_outlined,
                              _status == 'approved'
                                  ? 'Worker application approved'
                                  : 'Application: ${statusLabel(_status)}'),
                          if (feeOn)
                            _headerChip(
                                Icons.account_balance_wallet_outlined,
                                'Registration fee: ${feeStatusInfo({
                                      'feeStatus': _feeStatus
                                    }).label}'),
                          if (_reviewCount > 0)
                            _headerChip(Icons.star_outline,
                                '${_ratingAvg.toStringAsFixed(1)} (${_reviewCount.toInt()} reviews)'),
                          _headerChip(
                              _available ? Icons.circle : Icons.circle_outlined,
                              _available
                                  ? 'Available for work'
                                  : 'Not available'),
                        ])),
          ]),
        ),
        if (!_loaded) ...[
          const SizedBox(height: 16),
          const Center(child: CircularProgressIndicator()),
          const SizedBox(height: 16),
        ],
        const SizedBox(height: 10),
        if (_status == 'rejected' && _rejectReason.isNotEmpty) ...[
          const SizedBox(height: 10),
          Card(
              child: ListTile(
            leading:
                const Icon(Icons.feedback_outlined, color: AppColors.primary),
            title: const Text('Admin feedback'),
            subtitle: Text('$_rejectReason\nFix the items below, then '
                'resubmit for review.'),
            isThreeLine: true,
          )),
        ],
        if (_status == 'suspended') ...[
          const SizedBox(height: 10),
          const Card(
              child: ListTile(
            leading: Icon(Icons.block_outlined, color: AppColors.primary),
            title: Text('Account suspended'),
            subtitle: Text('Your profile is not shown to customers and '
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
          title:
              Text(missing.isEmpty ? 'Profile complete' : 'Profile incomplete'),
          subtitle: Text(missing.isEmpty
              ? (_status == 'approved'
                  ? 'Your approved profile is complete.'
                  : 'Ready to submit for admin review.')
              : 'To submit for review, add:\n'
                  '${missing.map((m) => '• $m').join('\n')}'),
        )),
        if (_bio.text.trim().length < minBioLength) ...[
          const SizedBox(height: 10),
          OutlineButtonX(
              label: 'Add About your work description',
              icon: Icons.notes_outlined,
              onPressed: () async {
                final ctx = _bioKey.currentContext;
                if (ctx != null) {
                  await Scrollable.ensureVisible(ctx,
                      duration: const Duration(milliseconds: 350),
                      alignment: 0.2);
                }
                _bioFocus.requestFocus();
              }),
        ],
        const SizedBox(height: 18),
        const _ProfileSectionTitle(
            icon: Icons.person_outline, title: 'Profile details'),
        const SizedBox(height: 10),
        AppField(
            controller: _name,
            label: 'Display name',
            hint: 'Display name',
            icon: Icons.person_outline),
        const SizedBox(height: 10),
        AppField(
            controller: _phone,
            label: 'Contact phone number',
            hint: isValidContactPhone(_phone.text)
                ? 'Contact phone number'
                : 'Contact phone number (required, e.g. 03xx-xxxxxxx)',
            icon: Icons.phone_outlined,
            keyboard: TextInputType.phone),
        if (!isValidContactPhone(_phone.text))
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
                'Missing: a valid contact phone number is '
                'required for Admin approval. It is kept private '
                'and only shown to Admin.',
                style: TextStyle(color: AppColors.danger, fontSize: 12.5)),
          ),
        const SizedBox(height: 10),
        if (_email.isNotEmpty)
          ListTile(
            dense: true,
            leading: const Icon(Icons.email_outlined),
            title: Text(_email),
            subtitle: const Text('Email (managed by sign-in, read-only)'),
          ),
        const SizedBox(height: 10),
        const _ProfileSectionTitle(
            icon: Icons.work_outline, title: 'Trade & service area'),
        const SizedBox(height: 10),
        const Align(
          alignment: Alignment.centerLeft,
          child: Text('Your categories (pick at least one)',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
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
                  'No service categories are available yet. '
                  'Please retry later.',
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
                        if (_selectedCategories.length >= maxCategories) {
                          _snack(context,
                              'Pick at most $maxCategories categories.');
                        } else {
                          _selectedCategories = [..._selectedCategories, c];
                        }
                      } else {
                        _selectedCategories =
                            _selectedCategories.where((x) => x != c).toList();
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
        VerificationCard(
          trades: _sanitizedCategories,
          applications: _applications,
          approvedTrades: _approvedTrades,
          identity: _identity,
          onApply: _apply,
        ),
        const SizedBox(height: 10),
        AppField(
            controller: _area,
            label: 'Your area',
            hint: 'Your area, e.g. Johar Town, Lahore',
            icon: Icons.place_outlined),
        const SizedBox(height: 10),
        OutlineButtonX(
            label: 'Set your service location on map',
            icon: Icons.map_outlined,
            onPressed: () async {
              await context.push(
                  '/location-picker?returnTo=/worker/profile&purpose=workerBase');
              final me = _uid;
              if (me == null) return;
              final saved =
                  await WorkerPrivate(me).hasBase().catchError((_) => _hasBase);
              if (mounted) setState(() => _hasBase = saved);
            }),
        const Padding(
          padding: EdgeInsets.only(top: 6),
          child: Text(
              'Required. Customers inside your service radius can find you. '
              'They see only the approximate area, never this point.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
        ),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
              child: AppField(
                  controller: _fee,
                  label: 'Starting fee (Rs.)',
                  hint: 'Starting fee Rs.',
                  keyboard: TextInputType.number)),
          const SizedBox(width: 10),
          Expanded(
              child: AppField(
                  controller: _radius,
                  label: 'Radius (km)',
                  hint: 'Service radius (km)',
                  keyboard: TextInputType.number)),
        ]),
        const SizedBox(height: 10),
        AppField(
            controller: _experience,
            label: 'Years of experience',
            hint: 'Years of experience',
            keyboard: TextInputType.number),
        const SizedBox(height: 10),
        const _ProfileSectionTitle(
            icon: Icons.notes_outlined, title: 'About & services'),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
              'About your work (required, at least $minBioLength characters)',
              style:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ),
        const SizedBox(height: 6),
        KeyedSubtree(
          key: _bioKey,
          child: TextFormField(
            controller: _bio,
            focusNode: _bioFocus,
            maxLines: 3,
            autovalidateMode: AutovalidateMode.always,
            validator: (v) => (v ?? '').trim().length < minBioLength
                ? 'Add ${minBioLength - (v ?? '').trim().length} more '
                    'characters here so Admin can approve you.'
                : null,
            decoration: InputDecoration(
              hintText:
                  'e.g. Experienced electrician for home wiring and repairs',
              helperText:
                  '${_bio.text.trim().length} / $minBioLength characters',
              helperStyle: TextStyle(
                  color: _bio.text.trim().length < minBioLength
                      ? AppColors.danger
                      : AppColors.primary,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Text('Services and prices (one per line, e.g. Fan repair: 500)',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 6),
        AppField(controller: _services, hint: 'Fan repair: 500', maxLines: 4),
        const SizedBox(height: 16),
        PrimaryButton(label: 'Save profile', loading: _busy, onPressed: _save),
        const SizedBox(height: 20),
        const _ProfileSectionTitle(
            icon: Icons.settings_outlined, title: 'Account'),
        const SizedBox(height: 10),
        Stack(children: [
          OutlineButtonX(
              label: 'Notifications',
              icon: Icons.notifications_outlined,
              onPressed: () => context.push('/worker/notifications')),
          const Positioned(right: 12, top: 8, child: NotificationCountPill()),
        ]),
        const SizedBox(height: 10),
        OutlineButtonX(
            label: 'Wallet',
            icon: Icons.account_balance_wallet_outlined,
            onPressed: () => context.push('/worker/wallet')),
        const SizedBox(height: 10),
        OutlineButtonX(
            label: 'Order history',
            icon: Icons.history_outlined,
            onPressed: () => context.push('/worker/history')),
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
        RegistrationFeeGate(
            builder: (context, feeOn) => !feeOn
                ? const SizedBox.shrink()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                        const Divider(height: 36),
                        const Text('Registration fee',
                            style: TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 16)),
                        const SizedBox(height: 6),
                        Text(
                            _feeStatus == 'verified'
                                ? 'Paid. One-time only.'
                                : 'Status: Unpaid. One-time only, paid through your wallet.',
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 13)),
                        if (_feeStatus != 'verified') ...[
                          const SizedBox(height: 10),
                          OutlineButtonX(
                              label: _busy ? 'Paying...' : 'Pay through wallet',
                              icon: Icons.account_balance_wallet_outlined,
                              onPressed: _busy
                                  ? null
                                  : () async {
                                      final uid = _uid;
                                      if (uid == null) return;
                                      setState(() => _busy = true);
                                      try {
                                        final r =
                                            await payRegistrationFeeThroughWallet(
                                                _db, uid);
                                        if (mounted) {
                                          _snack(context,
                                              registrationFeePaymentMessage(r));
                                          if (r.paid) {
                                            setState(
                                                () => _feeStatus = 'verified');
                                          }
                                        }
                                      } catch (e) {
                                        if (mounted) {
                                          _snack(
                                              context,
                                              registrationFeePaymentErrorMessage(
                                                  e));
                                        }
                                      } finally {
                                        if (mounted)
                                          setState(() => _busy = false);
                                      }
                                    }),
                        ],
                      ])),
        const SizedBox(height: 24),
        // Log out is always the very last item on the profile.
        OutlineButtonX(
            label: 'Log out',
            icon: Icons.logout,
            onPressed: () async {
              final router = GoRouter.of(context);
              await ref.read(authRepoProvider).logout();
              ref.invalidate(adminClaimsProvider);
              router.go('/');
            }),
        const SizedBox(height: 24),
      ]),
    );
  }
}

/// Section heading on the worker profile (Profile details, Trade &
/// service area, About & services, Account).
class _ProfileSectionTitle extends StatelessWidget {
  const _ProfileSectionTitle({required this.icon, required this.title});
  final IconData icon;
  final String title;
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
              color: AppColors.tint, borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
        const SizedBox(width: 10),
        Text(title,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.text)),
      ]);
}

/// Plain reason an offer write failed — always shown to the worker.
String offerFailureReason(String code) => switch (code) {
      'permission-denied' =>
        'Offer not sent: your profile is not approved for this request, '
            'or the request just closed. Check your profile status.',
      'unavailable' ||
      'deadline-exceeded' =>
        'Offer not sent: network problem. Check your connection and try again.',
      'already-exists' =>
        'Offer not sent: you already have a bid on this request.',
      'failed-precondition' =>
        'Offer not sent: this request is no longer open.',
      'unauthenticated' =>
        'Offer not sent: your session expired. Sign in again.',
      _ => 'Offer not sent ($code). Please try again.',
    };

/// SCR-114/115 Open requests matching my trade; make an offer.
class WorkerRequestsScreen extends StatefulWidget {
  const WorkerRequestsScreen({super.key});
  @override
  State<WorkerRequestsScreen> createState() => _WorkerRequestsState();
}

class _WorkerRequestsState extends State<WorkerRequestsScreen> {
  int _retry = 0;

  /// Real requests decided in this session (offer sent / declined):
  /// hidden immediately, restored if the backend write fails.
  final Set<String> _hidden = {};

  /// Requests I dismissed or quoted on, from my private record.
  Set<String> _decided = const {};
  StreamSubscription<Set<String>>? _lists;

  @override
  void initState() {
    super.initState();
    final me = _uid;
    if (me == null) return;
    _lists = WorkerPrivate(me).decided().listen(
        (ids) => mounted ? setState(() => _decided = ids) : null,
        onError: (Object e) => logLoadError('my request lists', e));
    WorkerPrivate(me).profile.get().then(
        (d) => WorkerPrivate(me).tidy(d.data() ?? const {}),
        onError: (Object e) => logLoadError('tidy professional record', e));
  }

  @override
  void dispose() {
    _lists?.cancel();
    super.dispose();
  }

  Future<void> _offer(
      BuildContext context,
      QueryDocumentSnapshot<Map<String, dynamic>> request,
      String myName) async {
    final price = TextEditingController(
        text: '${(request.data()['proposedPrice'] as num?) ?? ''}');
    final message = TextEditingController();
    final eta = TextEditingController();
    final form = GlobalKey<FormState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Make an offer'),
        content: Form(
          key: form,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            PriceStepperField(controller: price),
            TextFormField(
                controller: eta,
                keyboardType: TextInputType.number,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                decoration:
                    const InputDecoration(labelText: 'Arrival time (minutes)'),
                validator: (v) {
                  final text = (v ?? '').trim();
                  if (text.isEmpty) return null;
                  final minutes = int.tryParse(text);
                  return (minutes == null || minutes <= 0 || minutes > 10080)
                      ? 'Enter arrival time in minutes (1-10080).'
                      : null;
                }),
            TextFormField(
                controller: message,
                maxLength: 1000,
                decoration:
                    const InputDecoration(labelText: 'Message (optional)')),
          ]),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () {
                if (form.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Send offer')),
        ],
      ),
    );
    final p = int.tryParse(price.text.trim());
    if (ok != true || p == null || p <= 0 || _uid == null) return;
    // Wallet credit gate with a clear reason (never silent bounce):
    // 0 balance may offer; at -Rs. 250 offers stop until top-up.
    try {
      final wallet = await _db.collection('wallets').doc(_uid).get();
      final available =
          ((wallet.data()?['availablePaisa'] as num?) ?? 0).toInt();
      final blocked = offerBlockedReason(available);
      if (blocked != null) {
        if (context.mounted) _snack(context, blocked);
        return;
      }
    } catch (_) {
      if (context.mounted) {
        _snack(context,
            'Offer not sent: wallet could not be checked. Check your connection and try again.');
      }
      return;
    }
    // Preflight mirroring firestore.rules offer gates, so an
    // ineligible offer shows the exact reason (approved? category?
    // notified? expired? maintenance?) instead of a generic
    // permission-denied guess.
    try {
      final workerSnap = await _db.collection('workers').doc(_uid).get();
      final requestSnap = await request.reference.get();
      var maintenance = false;
      try {
        final sys = await _db.collection('settings').doc('system').get();
        maintenance = sys.data()?['maintenanceMode'] == true;
      } catch (_) {}
      final reqData = {...?requestSnap.data()};
      if (reqData['expiresAt'] is Timestamp) {
        reqData['expiresAt'] = (reqData['expiresAt'] as Timestamp).toDate();
      }
      final workerData = workerSnap.data() ?? const <String, dynamic>{};
      String? reasonFor({bool ignoreNotified = false}) =>
          offerEligibilityReason(
            worker: workerData,
            request: reqData,
            workerId: _uid!,
            now: DateTime.now(),
            emailVerified:
                FirebaseAuth.instance.currentUser?.emailVerified ?? false,
            maintenanceMode: maintenance,
            ignoreNotified: ignoreNotified,
          );
      var reason = reasonFor();
      if (reason != null && reasonFor(ignoreNotified: true) == null) {
        // Only blocker is a stale notified list (approved/available
        // after the request was posted): self-join it. Rules allow
        // an approved, category-matching worker to add only
        // themselves; the customer-side refresh does the same.
        try {
          await request.reference.update({
            'notifiedWorkerIds': FieldValue.arrayUnion([_uid]),
            'notifiedCount': FieldValue.increment(1),
          });
          reason = null;
        } catch (_) {
          // Old published rules: keep the exact notified reason.
        }
      }
      if (reason != null) {
        if (context.mounted) _snack(context, reason);
        return;
      }
    } catch (_) {
      // Preflight read failed; let the write itself decide below.
    }
    // Disappear immediately; come back only if the write fails.
    if (mounted) setState(() => _hidden.add(request.id));
    try {
      final offerRef =
          _db.collection('offers').doc(offerDocId(request.id, _uid!));
      // NEVER offerRef.get() here: for a first offer the document
      // does not exist yet, and the offers read rule references
      // resource.data — Firestore denies reading a missing document
      // (permission-denied) before the offer is ever written. That
      // was the "offer not sent" bug for approved workers. A query
      // on my own offers returns empty instead of denying.
      final existingQuery = await _db
          .collection('offers')
          .where('workerId', isEqualTo: _uid)
          .where('requestId', isEqualTo: request.id)
          .limit(1)
          .get();
      final existingDoc =
          existingQuery.docs.isEmpty ? null : existingQuery.docs.first;
      final existing = (
        exists: existingDoc != null,
        data: () => existingDoc?.data(),
      );
      if (existing.exists && bidActive(existing.data() ?? {})) {
        if (mounted) setState(() => _hidden.remove(request.id));
        if (context.mounted) {
          _snack(context,
              'You already have an active bid on this request. Edit or withdraw it from My bids.');
        }
        return;
      }
      final shape = offerDocShape(
        requestId: request.id,
        workerId: _uid!,
        workerName: myName,
        category: request.data()['category'] as String? ?? '',
        price: p,
        etaMinutes: int.tryParse(eta.text.trim()),
        message: message.text.trim(),
        createdAt: FieldValue.serverTimestamp(),
        round: roundOf(request.data()),
      );
      Future<void> writeOffer() async {
        if (existing.exists) {
          // Re-offer after withdraw/decline: update in place.
          // A full set() would rewrite createdAt, which rules
          // forbid (unchanged createdAt) -> permission-denied.
          await offerRef.update({
            'workerName': myName,
            'category': shape['category'],
            'price': p,
            'etaMinutes': shape['etaMinutes'],
            'message': shape['message'],
            // Re-offer never inherits stale counter state.
            'counterPrice': null,
            'counterAccepted': false,
            'status': 'pending',
            'round': roundOf(request.data()),
          });
        } else {
          await offerRef.set(shape);
        }
      }

      try {
        final batch = _db.batch();
        if (existing.exists) {
          batch.update(offerRef, {
            'workerName': myName,
            'category': shape['category'],
            'price': p,
            'etaMinutes': shape['etaMinutes'],
            'message': shape['message'],
            // Re-offer never inherits stale counter state.
            'counterPrice': null,
            'counterAccepted': false,
            'status': 'pending',
            'round': roundOf(request.data()),
          });
        } else {
          batch.set(offerRef, shape);
        }
        if (!existing.exists) {
          batch.update(
              request.reference, {'offerCount': FieldValue.increment(1)});
        }
        await WorkerPrivate(_uid!).addQuoted(batch, request.id);
        await batch.commit();
      } on FirebaseException catch (e) {
        if (e.code != 'permission-denied') rethrow;
        // A companion update (counter / offered list) must never
        // kill an otherwise-eligible offer: write the offer alone,
        // then best-effort the companions.
        await writeOffer();
        try {
          if (!existing.exists) {
            await request.reference
                .update({'offerCount': FieldValue.increment(1)});
          }
        } catch (_) {}
      }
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
      if (context.mounted) _snack(context, offerFailureReason(e.code));
    } catch (_) {
      if (mounted) setState(() => _hidden.remove(request.id));
      if (context.mounted) {
        _snack(context,
            'Offer not sent: unexpected error. Check your connection and try again.');
      }
    }
  }

  /// Passing on a request has no penalty (FR-PRO-014). It is kept in my
  /// private record, so it never comes back.
  Future<void> _decline(
      QueryDocumentSnapshot<Map<String, dynamic>> request) async {
    if (_uid == null) return;
    setState(() => _hidden.add(request.id));
    try {
      await WorkerPrivate(_uid!).dismiss(request.id);
      if (mounted) _snack(context, 'Request dismissed.');
    } on FirebaseException catch (_) {
      if (mounted) {
        setState(() => _hidden.remove(request.id));
        _snack(context, 'Could not dismiss this request. Please try again.');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _hidden.remove(request.id));
        _snack(context, 'Could not dismiss this request. Please try again.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = _uid;
    return Scaffold(
      appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text('New requests'),
          actions: [
            TextButton(
                onPressed: () => context.push('/worker/bids'),
                child: const WorkerSectionBadge(
                    section: 'bids', child: Text('My bids'))),
            IconButton(
                tooltip: 'Wallet',
                onPressed: () => context.push('/worker/wallet'),
                icon: const WorkerSectionBadge(
                    section: 'wallet',
                    child: Icon(Icons.account_balance_wallet_outlined))),
          ]),
      body: me == null
          ? FriendlyEmpty(
              icon: Icons.inbox_outlined,
              title: 'Sign in as a worker',
              subtitle: 'Sign in as a worker to see new requests.',
              actionLabel: 'Login',
              onAction: () => context.go('/login'),
            )
          : StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              key: ValueKey(_retry),
              stream: _db.collection('workers').doc(me).snapshots(),
              builder: (context, ws) {
                if (ws.hasError) {
                  logLoadError('worker profile for requests', ws.error!);
                  return FriendlyEmpty(
                    icon: Icons.cloud_off_outlined,
                    title: 'Requests could not be loaded',
                    subtitle:
                        'Check your internet connection and try again.\n${describeLoadError(ws.error!)}',
                    actionLabel: 'Retry',
                    onAction: () => setState(() => _retry++),
                  );
                }
                if (!ws.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!ws.data!.exists) {
                  return FriendlyEmpty(
                    icon: Icons.handyman_outlined,
                    title: 'No worker profile yet',
                    subtitle:
                        'Create your worker profile to apply for approval and start receiving requests.',
                    actionLabel: 'Create worker profile',
                    onAction: () => context.push('/worker/profile'),
                  );
                }
                final workerData = ws.data!.data() ?? const {};
                final myName =
                    ws.data!.data()?['displayName'] as String? ?? 'Worker';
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
                      return FriendlyEmpty(
                        icon: Icons.cloud_off_outlined,
                        title: 'Requests could not be loaded',
                        subtitle:
                            'Check your internet connection and try again.\n${describeLoadError(snap.error!)}',
                        actionLabel: 'Retry',
                        onAction: () => setState(() => _retry++),
                      );
                    }
                    if (!snap.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    // Latest first: newest request on top, older below.
                    // Client sort on the realtime snapshot, so a request
                    // arriving live appears at the top without reload.
                    final byId = {for (final d in snap.data!.docs) d.id: d};
                    final sortedDocs = sortRequestsLatestFirst([
                      for (final d in snap.data!.docs)
                        {
                          'id': d.id,
                          'createdAt':
                              (d.data()['createdAt'] as Timestamp?)?.toDate(),
                        }
                    ]).map((m) => byId[m['id']]!).toList();
                    final docs = sortedDocs
                        .where((d) =>
                            !_hidden.contains(d.id) &&
                            requestOpenForWorker(
                                workerId: me,
                                worker: workerData,
                                requestId: d.id,
                                request: d.data(),
                                decided: _decided,
                                now: DateTime.now()))
                        .toList();
                    if (docs.isEmpty) {
                      final approved = workerData['status'] == 'approved';
                      return FriendlyEmpty(
                        icon: Icons.inbox_outlined,
                        title: approved
                            ? 'No new requests yet'
                            : 'Approval pending',
                        subtitle: approved
                            ? 'New requests for your trade will appear here live.'
                            : 'Your worker profile is not approved yet. Requests will appear here after admin approval.',
                        actionLabel: approved ? null : 'Edit worker profile',
                        onAction: approved
                            ? null
                            : () => context.push('/worker/profile'),
                      );
                    }
                    return HunarPullToRefresh(
                        onRefresh: () async {
                          if (mounted) setState(() {});
                        },
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(16),
                          itemCount: docs.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, i) {
                            final d = docs[i];
                            final r = d.data();
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                                child: Text(
                                                    '${r['category'] ?? ''} • ${r['subService'] ?? ''}',
                                                    style: AppType.bodyStrong)),
                                            const SizedBox(width: AppSpace.sm),
                                            Text(budgetLabel(r),
                                                style:
                                                    r['proposedPrice'] == null
                                                        ? AppType.caption
                                                        : AppType.price),
                                          ]),
                                      const SizedBox(height: AppSpace.xs),
                                      Text(r['description'] as String? ?? '',
                                          style: AppType.body),
                                      const SizedBox(height: AppSpace.sm),
                                      _MetaLine(Icons.place_outlined,
                                          approximatePlace(r, workerData)),
                                      _MetaLine(Icons.event_outlined,
                                          scheduleLabel(r)),
                                      _MetaLine(Icons.gavel_outlined,
                                          '${r['offerCount'] ?? 0} ${r['offerCount'] == 1 ? 'bid' : 'bids'} so far'),
                                      _MetaLine(
                                          Icons.schedule_outlined,
                                          bidTimeRemaining(
                                              (r['expiresAt'] as Timestamp?)
                                                  ?.toDate(),
                                              DateTime.now())),
                                      const SizedBox(height: AppSpace.md),
                                      ActionRow(children: [
                                        OutlinedButton(
                                            onPressed: () => _decline(d),
                                            child: const Text('Dismiss')),
                                        FilledButton(
                                            onPressed: () =>
                                                _offer(context, d, myName),
                                            child: const Text('Make offer')),
                                      ]),
                                    ]),
                              ),
                            );
                          },
                        ));
                  },
                );
              },
            ),
      bottomNavigationBar: const WorkerNav(index: 1),
    );
  }
}

/// The area of a request and how far it is, never an address
/// (FR-PRO-013). Both points are rounded, so the distance is too.
String approximatePlace(
    Map<String, dynamic> request, Map<String, dynamic> worker) {
  final place = request['location'];
  final area = place is Map ? '${place['areaLabel'] ?? ''}'.trim() : '';
  final a = request['geo'], b = worker['base'];
  final km = a is GeoPoint && b is GeoPoint
      ? haversineKm(a.latitude, a.longitude, b.latitude, b.longitude).round()
      : null;
  return [
    if (area.isNotEmpty) area,
    if (km != null) km < 1 ? 'less than 1 km away' : 'about $km km away',
  ].join(' • ');
}

/// Icon + fact line inside a card; hidden when there is nothing to say.
class _MetaLine extends StatelessWidget {
  const _MetaLine(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => text.trim().isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Row(children: [
            Icon(icon, size: 16, color: AppColors.textSecondary),
            const SizedBox(width: 6),
            Expanded(child: Text(text, style: AppType.caption)),
          ]),
        );
}

/// Worker My jobs / Order history list card: price in the
/// top-right corner and the status badge in the opposite
/// (bottom-left) corner, matching the customer booking cards;
/// long category/customer text ellipsizes instead of overflowing.
Widget workerJobCard({
  required Map<String, dynamic> booking,
  required String dateLabel,
  required VoidCallback onTap,
}) =>
    Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.lg),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.receipt_long_outlined,
                  size: 20, color: AppColors.primary),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                  child: Text(booking['category'] as String? ?? 'Job',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.bodyStrong)),
              const SizedBox(width: AppSpace.sm),
              Flexible(
                  child: Text(pkr((booking['agreedPrice'] as num?) ?? 0),
                      maxLines: 1,
                      softWrap: false,
                      textAlign: TextAlign.right,
                      style: AppType.price)),
            ]),
            const SizedBox(height: AppSpace.sm),
            _MetaLine(Icons.person_outline,
                '${booking['customerName'] ?? 'Customer'}'),
            _MetaLine(Icons.schedule_outlined, dateLabel),
            _MetaLine(Icons.place_outlined, '${booking['areaLabel'] ?? ''}'),
            const SizedBox(height: AppSpace.sm),
            Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                child: StatusBadge(
                    label: statusLabel(booking['status']),
                    tone: statusTone(booking['status'])),
              ),
            ),
          ]),
        ),
      ),
    );

/// SCR-116/117 My jobs (bookings where I am the worker).
/// Order history = finished jobs only.
bool isHistoryStatus(Object? status) => const {
      'completed',
      'cancelled',
      'declined',
      'disputed',
      'done',
    }.contains('$status');

class WorkerJobsScreen extends StatefulWidget {
  const WorkerJobsScreen({super.key, this.historyOnly = false});
  final bool historyOnly;
  @override
  State<WorkerJobsScreen> createState() => _WorkerJobsState();
}

class _WorkerJobsState extends State<WorkerJobsScreen> {
  int _retry = 0;

  @override
  Widget build(BuildContext context) {
    final me = _uid;
    return Scaffold(
      appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: widget.historyOnly
              ? const AppBackButton(fallback: '/worker/profile')
              : null,
          title: Text(widget.historyOnly ? 'Order history' : 'My jobs')),
      body: me == null
          ? FriendlyEmpty(
              icon: Icons.work_outline,
              title: 'Sign in as a worker',
              subtitle: 'Sign in as a worker to see your jobs.',
              actionLabel: 'Login',
              onAction: () => context.go('/login'),
            )
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              key: ValueKey(_retry),
              stream: _db
                  .collection('bookings')
                  .where('workerId', isEqualTo: me)
                  // Bounded (Stage 4); footer note when capped.
                  // Unordered to avoid a new composite index
                  // deploy dependency; sorted client-side below.
                  .limit(200)
                  .snapshots(),
              builder: (context, snap) {
                if (snap.hasError) {
                  logLoadError('worker jobs', snap.error!);
                  return FriendlyEmpty(
                    icon: Icons.cloud_off_outlined,
                    title: 'Jobs could not be loaded',
                    subtitle: 'Check your internet connection and try again.',
                    actionLabel: 'Retry',
                    onAction: () => setState(() => _retry++),
                  );
                }
                if (!snap.hasData) return const SkeletonList();
                final byId = {for (final d in snap.data!.docs) d.id: d};
                final allDocs = sortRequestsLatestFirst([
                  for (final d in snap.data!.docs)
                    {
                      'id': d.id,
                      'createdAt':
                          (d.data()['createdAt'] as Timestamp?)?.toDate(),
                    }
                ]).map((m) => byId[m['id']]!).toList();
                final docs = widget.historyOnly
                    ? allDocs
                        .where((d) => isHistoryStatus(d.data()['status']))
                        .toList()
                    : allDocs;
                if (docs.isEmpty) {
                  return FriendlyEmpty(
                    icon: Icons.work_outline,
                    title: widget.historyOnly
                        ? 'No order history yet'
                        : 'No jobs yet',
                    subtitle:
                        'Send offers on new requests; once booked, the job will appear here.',
                    actionLabel: 'View new requests',
                    onAction: () => context.go('/worker/requests'),
                  );
                }
                return HunarPullToRefresh(
                    onRefresh: () async {
                      if (mounted) setState(() {});
                    },
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      itemCount:
                          docs.length + (snap.data!.docs.length >= 200 ? 1 : 0),
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        if (i >= docs.length) {
                          return const Padding(
                            padding: EdgeInsets.all(12),
                            child: Text(
                                'Showing 200 jobs. Older jobs are not '
                                'listed here.',
                                textAlign: TextAlign.center,
                                style:
                                    TextStyle(color: AppColors.textSecondary)),
                          );
                        }
                        final b = docs[i].data();
                        String when(Object? v) {
                          if (v is! Timestamp) return '';
                          final d = v.toDate().toLocal();
                          final l = MaterialLocalizations.of(context);
                          return '${l.formatMediumDate(d)}, '
                              '${l.formatTimeOfDay(TimeOfDay.fromDateTime(d))}';
                        }

                        final date = when(b['completedAt']).isNotEmpty
                            ? when(b['completedAt'])
                            : when(b['scheduledAt']).isNotEmpty
                                ? when(b['scheduledAt'])
                                : when(b['createdAt']);
                        return workerJobCard(
                          booking: b,
                          dateLabel: date,
                          onTap: () => context.push('/booking/${docs[i].id}'),
                        );
                      },
                    ));
              },
            ),
      bottomNavigationBar: const WorkerNav(index: 2),
    );
  }
}

/// Phase 5 (FR-BID-003/007): my bids — edit/withdraw before close,
/// accept/reject customer counteroffers. Chat opens here because a
/// bid exists (FR-CHAT-001).
class MyBidsScreen extends StatefulWidget {
  const MyBidsScreen({super.key});
  @override
  State<MyBidsScreen> createState() => _MyBidsState();
}

class _MyBidsState extends State<MyBidsScreen> {
  int _retry = 0;

  @override
  void initState() {
    super.initState();
    // Opening My bids clears its badge.
    markWorkerSectionSeen('bids');
  }

  /// Tell the customer the professional changed the price (e.g.
  /// 1400 -> 1500) or answered their counter. Type new_offer so the
  /// customer's banner/list tap deep-links straight to that
  /// request's offers page in one tap.
  Future<void> _notifyCustomerPrice(
      Map<String, dynamic> o, String title, String body) async {
    try {
      final req =
          await _db.collection('requests').doc('${o['requestId']}').get();
      final customerId = req.data()?['customerId'] as String? ?? '';
      await sendNotification(
        userId: customerId,
        type: 'new_offer',
        title: title,
        body: body,
        requestId: '${o['requestId']}',
        dedupeEvent: 'price-${o['price']}',
      );
    } catch (_) {}
  }

  /// One bid with its true state: the request decides whether it is
  /// still active, on standby or not selected.
  Widget _bidCard(
      BuildContext context,
      QueryDocumentSnapshot<Map<String, dynamic>> d,
      Map<String, dynamic> o,
      Map<String, dynamic>? request) {
    final status = quoteStatusFor(o, request);
    final active = bidActive({'status': status});
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
                child:
                    Text('${o['category'] ?? ''}', style: AppType.bodyStrong)),
            Text(pkr((o['price'] as num?) ?? 0), style: AppType.price),
          ]),
          const SizedBox(height: AppSpace.sm),
          StatusBadge(label: statusLabel(status), tone: statusTone(status)),
          if (status == 'standby') ...[
            const SizedBox(height: AppSpace.sm),
            const Text(
                'The customer selected another '
                'professional, who has not answered '
                'yet. You may still be chosen.',
                style: AppType.caption),
          ],
          if ('${o['message'] ?? ''}'.isNotEmpty) ...[
            const SizedBox(height: AppSpace.sm),
            Text('${o['message']}', style: AppType.body),
          ],
          if (status == 'countered') ...[
            const SizedBox(height: AppSpace.sm),
            Text(
                'Customer counter-offer: ${pkr((o['counterPrice'] as num?) ?? 0)}',
                style: AppType.bodyStrong.copyWith(color: AppColors.primary)),
          ],
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            if (status == 'countered') ...[
              FilledButton(
                  onPressed: () async {
                    await d.reference.update({
                      'price': o['counterPrice'],
                      'counterAccepted': true,
                      'status': 'pending',
                    });
                    await _notifyCustomerPrice(
                        {...o, 'price': o['counterPrice']},
                        'Professional accepted your counter-offer',
                        '${o['category'] ?? ''} • ${pkr((o['counterPrice'] as num?) ?? 0)}');
                  },
                  child: const Text('Accept counter')),
              OutlinedButton(
                  onPressed: () async {
                    await d.reference.update({
                      'counterPrice': null,
                      'counterAccepted': false,
                      'status': 'pending',
                    });
                    await _notifyCustomerPrice(
                        o,
                        'Professional kept their offer price',
                        '${o['category'] ?? ''} • ${pkr((o['price'] as num?) ?? 0)}');
                  },
                  child: const Text('Reject counter')),
            ],
            if (status == 'standby' || chatAvailableForBid({'status': status}))
              TextButton.icon(
                  onPressed: () async {
                    final req = await _db
                        .collection('requests')
                        .doc('${o['requestId']}')
                        .get();
                    if (context.mounted) {
                      openChat(context, '${req.data()?['customerId'] ?? ''}',
                          otherName: 'Customer',
                          requestId: '${o['requestId']}');
                    }
                  },
                  icon: const Icon(Icons.chat_bubble_outline, size: 18),
                  label: const Text('Chat')),
            if (active) ...[
              TextButton(
                  onPressed: () async {
                    final ctrl =
                        TextEditingController(text: '${o['price'] ?? ''}');
                    final form = GlobalKey<FormState>();
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: const Text('Edit bid'),
                        content: Form(
                            key: form,
                            child: PriceStepperField(controller: ctrl)),
                        actions: [
                          TextButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, false),
                              child: const Text('Cancel')),
                          FilledButton(
                              onPressed: () {
                                if (form.currentState!.validate()) {
                                  Navigator.pop(dialogContext, true);
                                }
                              },
                              child: const Text('Save')),
                        ],
                      ),
                    );
                    final v = PriceStepperField.parse(ctrl.text);
                    if (ok == true && v != null && v > 0) {
                      try {
                        final oldPrice = (o['price'] as num?)?.toInt();
                        await d.reference.update({
                          'price': v,
                          'counterPrice': null,
                          'counterAccepted': false,
                          'status': 'pending',
                        });
                        if (oldPrice != v) {
                          await _notifyCustomerPrice(
                              {...o, 'price': v},
                              'Professional updated offer price',
                              '${o['category'] ?? ''} • ${oldPrice == null ? '' : '${pkr(oldPrice)} → '}${pkr(v)}');
                        }
                        if (context.mounted) {
                          _snack(context, 'Bid updated.');
                        }
                      } catch (_) {
                        if (context.mounted) {
                          _snack(context,
                              'Could not update the bid. Please try again.');
                        }
                      }
                    }
                  },
                  child: const Text('Edit')),
              TextButton(
                  style: TextButton.styleFrom(
                      foregroundColor: AppColors.dangerText),
                  onPressed: () async {
                    if (await confirmAction(context,
                        title: 'Withdraw this bid?',
                        message: 'The customer will no '
                            'longer be able to accept it.',
                        cancelLabel: 'Keep bid',
                        confirmLabel: 'Withdraw',
                        destructive: true)) {
                      await d.reference.update({'status': 'withdrawn'});
                      final req = await FirebaseFirestore.instance
                          .collection('requests')
                          .doc('${o['requestId']}')
                          .get();
                      await sendNotification(
                        userId: req.data()?['customerId'] as String? ?? '',
                        type: 'offer_withdrawn',
                        title: 'Worker withdrew their offer',
                        body: '${o['category'] ?? ''}',
                        requestId: '${o['requestId']}',
                      );
                      if (context.mounted) {
                        _snack(context, 'Bid withdrawn.');
                      }
                    }
                  },
                  child: const Text('Withdraw')),
            ],
          ]),
        ]),
      ),
    );
  }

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
              key: ValueKey(_retry),
              stream: _db
                  .collection('offers')
                  .where('workerId', isEqualTo: me)
                  .limit(50)
                  .snapshots(),
              builder: (context, snap) {
                if (snap.hasError) {
                  logLoadError('my bids', snap.error!);
                  return FriendlyEmpty(
                    icon: Icons.cloud_off_outlined,
                    title: 'Bids could not be loaded',
                    subtitle: 'Check your internet connection and try again.',
                    actionLabel: 'Retry',
                    onAction: () => setState(() => _retry++),
                  );
                }
                if (!snap.hasData) return const SkeletonList();
                final byId = {for (final d in snap.data!.docs) d.id: d};
                final docs = sortRequestsLatestFirst([
                  for (final d in snap.data!.docs)
                    {
                      'id': d.id,
                      'createdAt':
                          (d.data()['createdAt'] as Timestamp?)?.toDate(),
                    }
                ]).map((m) => byId[m['id']]!).toList();
                if (docs.isEmpty) {
                  return const FriendlyEmpty(
                      icon: Icons.gavel_outlined,
                      title: 'No bids yet',
                      subtitle: 'Bids you send will appear here.');
                }
                return HunarPullToRefresh(
                    onRefresh: () async {
                      if (mounted) setState(() {});
                    },
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      itemCount: docs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final d = docs[i];
                        final o = d.data();
                        return StreamBuilder<
                                DocumentSnapshot<Map<String, dynamic>>>(
                            stream: !bidActive(o)
                                ? null
                                : _db
                                    .collection('requests')
                                    .doc('${o['requestId']}')
                                    .snapshots(),
                            builder: (context, rs) =>
                                _bidCard(context, d, o, rs.data?.data()));
                      },
                    ));
              },
            ),
    );
  }
}
