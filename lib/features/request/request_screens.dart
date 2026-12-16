import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/data/bidding_logic.dart';
import '../../core/data/journey_logic.dart';
import '../../core/data/notifications.dart';
import '../../core/data/providers.dart';
import '../../core/data/request_options.dart';
import '../../core/data/request_age.dart';
import 'dart:async';
import '../../core/models/models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/ui_kit.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/widgets.dart';
import '../home/home_screens.dart' show CustomerNav;
import '../../core/widgets/pull_to_refresh.dart';

class RequestRepository {
  /// Approved + available workers this request should be shown to.
  /// Spark plan: no onRequestCreated Cloud Function can run, so the
  /// customer client computes the notified list itself (rules cap
  /// and validate it). A failed lookup returns just the targeted
  /// worker (if any) instead of blocking the request.
  Future<List<String>> eligibleWorkerIds(
      RequestDraft d, String customerId) async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('workers')
          .where('status', isEqualTo: 'approved')
          .limit(200)
          .get()
          .timeout(const Duration(seconds: 8));
      return eligibleNotifiedWorkerIds(
        workers: snap.docs.map((doc) {
          final data = {...doc.data()};
          final base = data['base'];
          if (base is GeoPoint) {
            data['base'] = {'lat': base.latitude, 'lng': base.longitude};
          }
          return (id: doc.id, data: data);
        }),
        category: d.category,
        customerId: customerId,
        targetWorkerId: d.targetWorkerId,
        lat: d.location?.lat,
        lng: d.location?.lng,
      );
    } catch (e) {
      logLoadError('eligible workers', e);
      final target = d.targetWorkerId;
      return (target != null && target.isNotEmpty && target != customerId)
          ? [target]
          : const [];
    }
  }

  /// Creates the request, notifies the eligible workers in-app and
  /// returns the request id. Push (FCM) needs Cloud Functions/Blaze;
  /// the worker's live Requests list + notification centre are the
  /// Spark-plan channel (SRS 9.4, FR-NOT-01).
  Future<String> create(RequestDraft d, int minGuide) async {
    final u = FirebaseAuth.instance.currentUser!;
    final notified = await eligibleWorkerIds(d, u.uid);
    // FR-BID-010/FR-CONFIG-001: admin presets, default 24h.
    var hours = defaultBidDurationHours;
    try {
      final sys = await FirebaseFirestore.instance
          .collection('settings')
          .doc('system')
          .get()
          .timeout(const Duration(seconds: 5));
      final presets =
          bidDurationPresets(sys.data()?['bidDurationPresetsHours']);
      hours = defaultBidHours(sys.data()?['defaultBidDurationHours'], presets);
    } catch (_) {/* default 24h */}
    final now = DateTime.now();
    final ref = await FirebaseFirestore.instance.collection('requests').add(
      {
        ...requestDocShape(
          customerId: u.uid,
          category: d.category,
          subService: d.subService,
          description: d.description,
          location: d.location!.toMap(),
          geo: GeoPoint(d.location!.lat, d.location!.lng),
          proposedPrice: d.price,
          notifiedWorkerIds: notified,
          targetWorkerId: d.targetWorkerId,
          scheduledAt: d.scheduledAt,
          expiresAt: Timestamp.fromDate(bidDeadline(now, hours)),
          createdAt: FieldValue.serverTimestamp(),
        ),
        'bidDurationHours': hours,
        'extensionUsed': false,
        'publishedAt': FieldValue.serverTimestamp()
      },
    );
    await sendNotifications(
      notified,
      type: 'new_request',
      title: 'New ${d.category} request near you',
      body: '${d.description} • ${pkr(d.price)}',
      requestId: ref.id,
    );
    return ref.id;
  }

  /// While the customer waits, add workers who became available
  /// after the request was posted (rules allow additions only) and
  /// notify just the newly added ones.
  Future<void> refreshNotifiedWorkers(String requestId) async {
    if (!firebaseReady) return;
    final u = FirebaseAuth.instance.currentUser;
    if (u == null) return;
    try {
      final db = FirebaseFirestore.instance;
      final ref = db.collection('requests').doc(requestId);
      final snap = await ref.get();
      final r = snap.data();
      if (r == null || r['status'] != 'open' || r['customerId'] != u.uid) {
        return;
      }
      final existing = ((r['notifiedWorkerIds'] as List?) ?? const [])
          .map((e) => '$e')
          .toList();
      final geo = r['geo'];
      final draft = RequestDraft(
        category: r['category'] as String? ?? '',
        targetWorkerId: r['targetWorkerId'] as String?,
        location: geo is GeoPoint
            ? LocationPoint(lat: geo.latitude, lng: geo.longitude)
            : null,
      );
      final eligible = await eligibleWorkerIds(draft, u.uid);
      final added = eligible.where((id) => !existing.contains(id)).toList();
      if (added.isEmpty) return;
      final merged = [...existing, ...added].take(50).toList();
      await ref.update({
        'notifiedWorkerIds': merged,
        'notifiedCount': merged.length,
      });
      await sendNotifications(
        added,
        type: 'new_request',
        title: 'New ${draft.category} request near you',
        body:
            '${r['description'] ?? ''} • ${pkr((r['proposedPrice'] as num?) ?? 0)}',
        requestId: requestId,
      );
    } catch (e) {
      logLoadError('refresh notified workers', e);
    }
  }
}

Widget _top(BuildContext c, int step, String label, {double inset = 16}) =>
    Padding(
      padding: EdgeInsets.fromLTRB(inset, 4, inset, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Step $step of 5 • $label',
            style:
                const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        StepBar(current: step, total: 5),
      ]),
    );

/// SCR-042 Create request: category and details
class CreateRequestScreen extends ConsumerStatefulWidget {
  const CreateRequestScreen({super.key, this.targeted = false});

  /// True only when entered from a specific worker's profile/map
  /// card. A generic entry clears any stale targeted worker left
  /// in the draft by an abandoned targeted flow.
  final bool targeted;
  @override
  ConsumerState<CreateRequestScreen> createState() => _CreateState();
}

class _CreateState extends ConsumerState<CreateRequestScreen> {
  final _desc = TextEditingController();
  String _sub = '';
  DateTime? _when;
  @override
  void initState() {
    super.initState();
    if (!widget.targeted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final draft = ref.read(requestDraftProvider);
        if (draft.isTargeted) {
          ref.read(requestDraftProvider.notifier).state = draft.clearedTarget();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final rawCat = ref.watch(selectedCategoryProvider);
    final cat = rawCat == 'All' ? 'Electrician' : rawCat;
    // Options belong to the chosen trade (Cook != Painter); a pick
    // from a previous category never carries over.
    final liveOptions = ref.watch(categorySubOptionsProvider).valueOrNull;
    final key = cat.trim().toLowerCase();
    final subs = liveOptions == null
        ? requestOptionsForCategory(cat)
        : resolveRequestOptions(cat, liveOptions[key],
            hasStoredField: liveOptions[key] != null);
    final sub = effectiveRequestOptionFrom(subs, _sub);
    final loc = ref.watch(selectedLocationProvider);
    return Scaffold(
      appBar: AppBar(
          leading: const AppBackButton(fallback: '/requests'),
          title: const Text('New request',
              style: TextStyle(fontWeight: FontWeight.w700))),
      body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
        _top(context, 1, 'Details'),
        Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: AppColors.border)),
                child: ListTile(
                    title: Text(cat,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: const Text(
                        'Negotiable price • guide Rs. 300 to Rs. 800'),
                    trailing: const Text('Change',
                        style: TextStyle(
                            fontSize: 14,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700)),
                    onTap: () => context.push('/categories')))),
        const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('What do you need?',
                style: TextStyle(fontWeight: FontWeight.w700))),
        Padding(
            padding: const EdgeInsets.all(16),
            child: DropdownButtonFormField<String>(
              // One field; tapping opens the full option list for
              // the chosen trade. Keyed by category so changing
              // trade resets to that trade's first option.
              key: ValueKey('what-do-you-need-$cat-${subs.join('|')}'),
              initialValue: sub,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down,
                  color: AppColors.primary),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.border)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.border)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: AppColors.primary, width: 1.5)),
              ),
              items: [
                for (final s in subs)
                  DropdownMenuItem(value: s, child: Text(s)),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _sub = v);
              },
            )),
        const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('Describe the problem',
                style: TextStyle(fontWeight: FontWeight.w700))),
        Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
                controller: _desc,
                maxLines: 4,
                maxLength: 500,
                decoration: const InputDecoration(
                    hintText: 'Mention brand, size and when it started'))),
        ListTile(
          leading: const Icon(Icons.place_outlined, color: AppColors.primary),
          title: Text(
              loc?.address.isNotEmpty == true
                  ? loc!.address
                  : 'Choose job location',
              style: const TextStyle(fontWeight: FontWeight.w600)),
          trailing: const Text('Change',
              style: TextStyle(
                  color: AppColors.primary, fontWeight: FontWeight.w600)),
          onTap: () => context.push(
              '/location-picker?returnTo=${Uri.encodeComponent(widget.targeted ? '/request/new?targeted=1' : '/request/new')}'),
        ),
        ListTile(
          leading:
              const Icon(Icons.schedule_outlined, color: AppColors.primary),
          title: Text(
              _when == null
                  ? 'When do you need it? (optional)'
                  : 'Scheduled: ${_when!.day}/${_when!.month}/${_when!.year} ${_when!.hour}:${_when!.minute.toString().padLeft(2, '0')}',
              style: const TextStyle(fontWeight: FontWeight.w600)),
          trailing: const Text('Choose',
              style: TextStyle(
                  color: AppColors.primary, fontWeight: FontWeight.w600)),
          onTap: () async {
            final date = await showDatePicker(
                context: context,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 30)),
                initialDate: DateTime.now());
            if (date == null || !context.mounted) return;
            final time = await showTimePicker(
                context: context, initialTime: TimeOfDay.now());
            if (time == null) return;
            setState(() => _when = DateTime(
                date.year, date.month, date.day, time.hour, time.minute));
          },
        ),
      ]),
      bottomNavigationBar: BottomBarButton(
          child: PrimaryButton(
              label: 'Continue',
              trailing: Icons.arrow_forward,
              onPressed: () {
                if (loc == null || _desc.text.trim().length < 5) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content:
                          Text('Add a location and describe the problem')));
                  return;
                }
                ref.read(requestDraftProvider.notifier).state = ref
                    .read(requestDraftProvider)
                    .copyWith(
                        category: cat,
                        subService: sub,
                        description: _desc.text.trim(),
                        location: loc,
                        scheduledAt: _when);
                context.push('/request/price');
              })),
    );
  }
}

/// SCR-046 Propose price
class PriceScreen extends ConsumerStatefulWidget {
  const PriceScreen({super.key});
  @override
  ConsumerState<PriceScreen> createState() => _PriceState();
}

class _PriceState extends ConsumerState<PriceScreen> {
  int _price = 400;
  final _priceCtrl = TextEditingController(text: '400');
  final _priceForm = GlobalKey<FormState>();
  bool _busy = false;
  static const min = 300, max = 800;

  @override
  void dispose() {
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_priceForm.currentState!.validate()) return;
    _price = PriceStepperField.parse(_priceCtrl.text) ?? _price;
    setState(() => _busy = true);
    try {
      final draft = ref.read(requestDraftProvider).copyWith(price: _price);
      final id = await RequestRepository().create(draft, min);
      // Submitted: the draft (incl. any targeted worker) must not
      // leak into the next request.
      ref.read(requestDraftProvider.notifier).state = const RequestDraft();
      if (mounted) context.go('/request/waiting/$id');
    } catch (e) {
      logLoadError('create request', e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'Request could not be published. Nothing was sent — check your connection and try again.')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            leading: const AppBackButton(fallback: '/requests'),
            title: const Text('New request',
                style: TextStyle(fontWeight: FontWeight.w700))),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          _top(context, 4, 'Your price', inset: 0),
          const SizedBox(height: 16),
          const Center(
              child: Text('What price do you offer?',
                  style: TextStyle(fontWeight: FontWeight.w600))),
          const SizedBox(height: 12),
          Center(
              child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(pkr(_price),
                      style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary)))),
          const SizedBox(height: 16),
          Form(
              key: _priceForm,
              child: PriceStepperField(
                controller: _priceCtrl,
                label: 'Enter your price manually (Rs.)',
                onChanged: (value) {
                  if (value != null && value > 0) {
                    setState(() => _price = value);
                  }
                },
              )),
          const SizedBox(height: 24),
          Card(
              child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Price guide for this service',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 14),
                        LinearProgressIndicator(
                            value: ((_price - min) / (max - min))
                                .clamp(0, 1)
                                .toDouble(),
                            minHeight: 8,
                            borderRadius: BorderRadius.circular(4),
                            color: AppColors.primary,
                            backgroundColor: AppColors.tint),
                        const SizedBox(height: 6),
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [Text(pkr(min)), Text(pkr(max))]),
                      ]))),
          if (_price < min)
            const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text(
                    'This is below the usual minimum. You may get fewer offers.',
                    style: TextStyle(
                        color: AppColors.warningText,
                        fontWeight: FontWeight.w600))),
          const SizedBox(height: 12),
          const Text(
              'Workers can accept your price or send a counter-offer. If no one accepts within 15 minutes, you can increase the amount.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        ]),
        bottomNavigationBar: BottomBarButton(
            child: PrimaryButton(
                label: 'Send request', loading: _busy, onPressed: _submit)),
      );
}

/// SCR-049 Request sent: waiting for offers (live counter from Firestore)
class WaitingScreen extends ConsumerStatefulWidget {
  const WaitingScreen({super.key, required this.requestId});
  final String requestId;
  @override
  ConsumerState<WaitingScreen> createState() => _WaitingState();
}

class _WaitingState extends ConsumerState<WaitingScreen> {
  int _retry = 0;
  Timer? _ticker;
  bool _noOfferNotified = false;
  bool _extending = false;
  @override
  void initState() {
    super.initState();
    // Workers who switched Available on after posting join the
    // notified list while the customer waits here.
    RequestRepository().refreshNotifiedWorkers(widget.requestId);
    // Live age ticker (30s ago, 1 min ago, ...) + 15-minute check.
    _ticker = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  /// In-app notification for the 15-minute no-offer prompt.
  /// Client-side while the app is open (Spark: no scheduled jobs).
  /// Deterministic id = written once. Needs the rules addition for
  /// self-notifications of type request_no_offers to be published;
  /// until then the on-screen prompt below is the channel and this
  /// write fails silently.
  Future<void> _notifyNoOffers() async {
    if (_noOfferNotified || !firebaseReady) return;
    _noOfferNotified = true;
    final me = FirebaseAuth.instance.currentUser?.uid;
    if (me == null) return;
    try {
      await FirebaseFirestore.instance
          .collection('notifications')
          .doc('no_offers_${widget.requestId}')
          .set({
        'userId': me,
        'senderId': me,
        'type': 'request_no_offers',
        'title': 'No one accepted your request — increase the amount',
        'body': 'No one accepted your request in 15 minutes. '
            'Increase the amount to get offers.',
        'requestId': widget.requestId,
        'read': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      logLoadError('no-offer notification', e);
    }
  }

  Future<void> _editFare(BuildContext context, int current) async {
    final ctrl = TextEditingController(text: '$current');
    final form = GlobalKey<FormState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Change your fare offer'),
        content: Form(
            key: form,
            child: PriceStepperField(
                controller: ctrl, label: 'New fare offer (Rs.)')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () {
                if (form.currentState!.validate()) {
                  Navigator.pop(context, true);
                }
              },
              child: const Text('Update price')),
        ],
      ),
    );
    if (ok != true) return;
    final price = PriceStepperField.parse(ctrl.text);
    if (price == null || price <= 0) return;
    try {
      // Rules allow the owner to edit proposedPrice while open.
      // Professionals see the updated fare live in their feed.
      await FirebaseFirestore.instance
          .collection('requests')
          .doc(widget.requestId)
          .update({
        'proposedPrice': price,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Fare offer updated to ${pkr(price)}. '
                'Professionals now see the new price.')));
      }
    } catch (e) {
      logLoadError('edit fare', e);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'Price could not be updated. Check your connection and try again.')));
      }
    }
  }

  /// One +24h bidding extension (FR-BID-010/BR-009). Rules enforce
  /// exactly expiresAt + 24h, once, owner only, while still open;
  /// this UI only offers it when canExtendRequest says it applies.
  Future<void> _extend(Map<String, dynamic> m) async {
    final exp = m['expiresAt'];
    final expires = exp is Timestamp ? exp.toDate() : null;
    if (expires == null || _extending) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Extend bidding by 24 hours?'),
        content:
            const Text('Workers get one more day to send offers. This can be '
                'used only once for this request.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Not now')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Extend 24 hours')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _extending = true);
    try {
      await FirebaseFirestore.instance
          .collection('requests')
          .doc(widget.requestId)
          .update({
        'expiresAt': Timestamp.fromDate(extendedDeadline(expires)),
        'extensionUsed': true,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Bidding extended by 24 hours.')));
      }
    } catch (e) {
      logLoadError('extend request', e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'Extension could not be saved. It may already be used, or the request may have expired.')));
      }
    } finally {
      if (mounted) setState(() => _extending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            leading: const AppBackButton(fallback: '/requests'),
            title: const Text('Request')),
        body: SafeArea(
          child: !firebaseReady
              ? FriendlyEmpty(
                  icon: Icons.cloud_off_outlined,
                  title: 'Request could not be loaded',
                  subtitle:
                      'The server is not available right now. Check your connection and try again.',
                  actionLabel: 'Retry',
                  onAction: () => setState(() => _retry++),
                )
              : StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                  key: ValueKey(_retry),
                  stream: FirebaseFirestore.instance
                      .collection('requests')
                      .doc(widget.requestId)
                      .snapshots(),
                  builder: (context, snap) {
                    if (snap.hasError) {
                      logLoadError('waiting', snap.error!);
                      return FriendlyEmpty(
                        icon: Icons.cloud_off_outlined,
                        title: 'Request could not be loaded',
                        subtitle:
                            'Check your internet connection and try again.\n${describeLoadError(snap.error!)}',
                        actionLabel: 'Retry',
                        onAction: () => setState(() => _retry++),
                      );
                    }
                    if (!snap.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (!snap.data!.exists) {
                      return FriendlyEmpty(
                        icon: Icons.inbox_outlined,
                        title: 'Request not found',
                        subtitle:
                            'This request no longer exists or is not available to your account.',
                        actionLabel: 'Back to my requests',
                        onAction: () => context.go('/requests'),
                      );
                    }
                    final m = snap.data!.data() ?? <String, dynamic>{};
                    final offers = ((m['offerCount'] as num?) ?? 0).toInt();
                    final notified =
                        ((m['notifiedCount'] as num?) ?? 0).toInt();
                    final createdAt = (m['createdAt'] as Timestamp?)?.toDate();
                    final promptDue = noOfferPromptDue(
                        createdAt: createdAt,
                        offerCount: offers,
                        status: '${m['status'] ?? 'open'}',
                        now: DateTime.now());
                    if (promptDue) {
                      WidgetsBinding.instance
                          .addPostFrameCallback((_) => _notifyNoOffers());
                    }
                    return ListView(
                        padding: const EdgeInsets.all(24),
                        children: [
                          const SizedBox(height: 12),
                          Center(
                              child: Container(
                                  width: 120,
                                  height: 120,
                                  decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.primary
                                          .withValues(alpha: .14)),
                                  child: Center(
                                      child: Container(
                                          width: 96,
                                          height: 96,
                                          decoration: const BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: AppColors.primary),
                                          child: Center(
                                              child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(8),
                                                  child: Text(
                                                      waitingAgeLabel(createdAt,
                                                          DateTime.now()),
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: const TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 17,
                                                          fontWeight: FontWeight
                                                              .w700)))))))),
                          const SizedBox(height: AppSpace.lg),
                          Text(
                              promptDue
                                  ? 'No one accepted this request'
                                  : 'Looking for workers',
                              textAlign: TextAlign.center,
                              style: AppType.title),
                          Center(
                              child: Text(
                                  promptDue
                                      ? 'No one accepted this request yet'
                                      : 'Requested ${waitingAgeLabel(createdAt, DateTime.now())}',
                                  style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12.5))),
                          const SizedBox(height: 6),
                          Text(
                              notified > 0
                                  ? '$notified ${notified == 1 ? 'worker' : 'workers'} near you ${notified == 1 ? 'was' : 'were'} notified. Offers appear here live.'
                                  : 'No available workers for this trade yet. '
                                      'Your request stays open and workers who '
                                      'come online will be notified.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: AppColors.textSecondary)),
                          const SizedBox(height: 18),
                          Card(
                              child: ListTile(
                                  title: Text(m['category'] ?? '',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700)),
                                  subtitle: Text(
                                      '${pkr(m['proposedPrice'] ?? 0)} • ${m['description'] ?? ''}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis),
                                  trailing: StatusBadge(
                                      label:
                                          '$offers ${offers == 1 ? 'offer' : 'offers'}',
                                      icon: Icons.handshake_outlined,
                                      tone: offers > 0
                                          ? AppTone.success
                                          : AppTone.neutral))),
                          const SizedBox(height: 18),
                          PrimaryButton(
                              label: offers > 0
                                  ? 'View offers ($offers)'
                                  : 'View offers',
                              onPressed: () => context
                                  .push('/request/${widget.requestId}/offers')),
                          const SizedBox(height: 10),
                          if (promptDue) ...[
                            Card(
                                color: AppColors.tint,
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Row(children: [
                                          Icon(
                                              Icons
                                                  .notifications_active_outlined,
                                              color: AppColors.primary),
                                          SizedBox(width: 10),
                                          Expanded(
                                              child: Text(
                                                  'No one accepted your request — increase the amount',
                                                  style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.w700))),
                                        ]),
                                        const SizedBox(height: 8),
                                        const Text(
                                            '15 minutes passed and no one accepted. Increase the amount to attract professionals.',
                                            style: TextStyle(
                                                color:
                                                    AppColors.textSecondary)),
                                        const SizedBox(height: 12),
                                        PrimaryButton(
                                            label: 'Increase amount',
                                            onPressed: () => _editFare(
                                                context,
                                                ((m['proposedPrice'] as num?) ??
                                                        0)
                                                    .toInt())),
                                      ]),
                                )),
                            const SizedBox(height: 10),
                          ],
                          if (biddingOpen(m, DateTime.now())) ...[
                            OutlineButtonX(
                                label: 'Change fare offer '
                                    '(${pkr(m['proposedPrice'] ?? 0)})',
                                icon: Icons.payments_outlined,
                                onPressed: () => _editFare(
                                    context,
                                    ((m['proposedPrice'] as num?) ?? 0)
                                        .toInt())),
                            const SizedBox(height: 10),
                            OutlineButtonX(
                                label: 'Edit description',
                                onPressed: () async {
                                  final ctrl = TextEditingController(
                                      text: m['description'] as String? ?? '');
                                  final ok = await showDialog<bool>(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                      title: const Text('Edit description'),
                                      content: TextField(
                                          controller: ctrl,
                                          maxLines: 4,
                                          maxLength: 500),
                                      actions: [
                                        TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, false),
                                            child: const Text('Cancel')),
                                        FilledButton(
                                            onPressed: () =>
                                                Navigator.pop(context, true),
                                            child: const Text('Save')),
                                      ],
                                    ),
                                  );
                                  if (ok == true &&
                                      ctrl.text.trim().length >= 5) {
                                    try {
                                      await FirebaseFirestore.instance
                                          .collection('requests')
                                          .doc(widget.requestId)
                                          .update({
                                        'description': ctrl.text.trim(),
                                        'updatedAt':
                                            FieldValue.serverTimestamp(),
                                      });
                                    } catch (e) {
                                      logLoadError('edit request', e);
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(const SnackBar(
                                                content: Text(
                                                    'Description could not be saved. Check your connection and try again.')));
                                      }
                                    }
                                  }
                                }),
                            const SizedBox(height: 10),
                          ],
                          // +24h extension (once) + deadline label.
                          Builder(builder: (context) {
                            final exp = m['expiresAt'];
                            final normalized = {
                              ...m,
                              if (exp is Timestamp) 'expiresAt': exp.toDate(),
                            };
                            final me = FirebaseAuth.instance.currentUser?.uid;
                            final mine = m['customerId'] == me;
                            final remaining = bidTimeRemaining(
                                normalized['expiresAt'] as DateTime?,
                                DateTime.now());
                            return Column(children: [
                              if (remaining.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Text(
                                      'Bidding: $remaining'
                                      '${m['extensionUsed'] == true ? ' (extension used)' : ''}',
                                      style: const TextStyle(
                                          color: AppColors.textSecondary)),
                                ),
                              if (mine &&
                                  canExtendRequest(
                                      normalized, DateTime.now())) ...[
                                OutlineButtonX(
                                    label: _extending
                                        ? 'Extending…'
                                        : 'Extend bidding by 24 hours',
                                    icon: Icons.schedule_outlined,
                                    onPressed:
                                        _extending ? null : () => _extend(m)),
                                const SizedBox(height: 10),
                              ],
                            ]);
                          }),
                          TextButton(
                              style: TextButton.styleFrom(
                                  foregroundColor: AppColors.dangerText),
                              child: const Text('Cancel request'),
                              onPressed: () async {
                                if (!await confirmAction(context,
                                    title: 'Cancel this request?',
                                    message: 'Professionals will no longer '
                                        'see it and current offers will close.',
                                    cancelLabel: 'Keep request',
                                    confirmLabel: 'Cancel request',
                                    destructive: true)) {
                                  return;
                                }
                                {
                                  try {
                                    final db = FirebaseFirestore.instance;
                                    final offers = await db
                                        .collection('offers')
                                        .where('requestId',
                                            isEqualTo: widget.requestId)
                                        .limit(400)
                                        .get();
                                    final batch = db.batch();
                                    batch.update(
                                        db
                                            .collection('requests')
                                            .doc(widget.requestId),
                                        {'status': 'cancelled'});
                                    for (final o in offers.docs) {
                                      if (bidActive(o.data())) {
                                        batch.update(o.reference,
                                            {'status': 'cancelled'});
                                      }
                                    }
                                    final activeWorkers = offers.docs
                                        .where((o) => bidActive(o.data()))
                                        .map((o) =>
                                            '${o.data()['workerId'] ?? ''}')
                                        .where((id) => id.isNotEmpty)
                                        .toList();
                                    await batch.commit();
                                    for (final wid in activeWorkers) {
                                      await sendNotification(
                                        userId: wid,
                                        type: 'offer_declined',
                                        title: 'Request cancelled by customer',
                                        body: 'The customer cancelled this request.',
                                        requestId: widget.requestId,
                                        dedupeEvent: 'request_cancelled',
                                      );
                                    }
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(const SnackBar(
                                              content:
                                                  Text('Request cancelled.')));
                                    }
                                    // Cancelled: clear any draft
                                    // target so it cannot leak into
                                    // the next generic request.
                                    ref
                                        .read(requestDraftProvider.notifier)
                                        .state = const RequestDraft();
                                  } catch (e) {
                                    logLoadError('cancel request', e);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(const SnackBar(
                                              content: Text(
                                                  'Request could not be cancelled. Check your connection and try again.')));
                                    }
                                    return;
                                  }
                                }
                                if (context.mounted) context.go('/home');
                              }),
                        ]);
                  },
                ),
        ),
      );
}

class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  // "All" first: every request with its status chip, then the
  // existing Open / Offers / Booked / Done filters.
  static const _tabs = myRequestTabs;
  int _selectedTab = 0;
  int _retry = 0;

  Map<String, dynamic> _normalized(Map<String, dynamic> request) {
    final exp = request['expiresAt'];
    return {...request, if (exp is Timestamp) 'expiresAt': exp.toDate()};
  }

  bool _matchesTab(Map<String, dynamic> request) => myRequestTabMatches(
      _tabs[_selectedTab], _normalized(request), DateTime.now());

  @override
  Widget build(BuildContext context) {
    final uid = firebaseReady ? FirebaseAuth.instance.currentUser?.uid : null;
    return Scaffold(
      appBar: AppBar(
          automaticallyImplyLeading: false, title: const Text('My requests')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => context.push('/request/new'),
        icon: const Icon(Icons.add),
        label: const Text('New Request'),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: List.generate(_tabs.length, (index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(_tabs[index]),
                    selected: _selectedTab == index,
                    onSelected: (_) => setState(() => _selectedTab = index),
                  ),
                );
              }),
            ),
          ),
          Expanded(
            child: uid == null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Sign in to view your requests.'),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () => context.go('/login'),
                          child: const Text('Sign in'),
                        ),
                      ],
                    ),
                  )
                : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    key: ValueKey(_retry),
                    stream: FirebaseFirestore.instance
                        .collection('requests')
                        .where('customerId', isEqualTo: uid)
                        .orderBy('createdAt', descending: true)
                        // Bounded (Stage 4): newest 100; the list
                        // footer says so when the cap is hit.
                        .limit(100)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        logLoadError('my requests', snapshot.error!);
                        return FriendlyEmpty(
                          icon: Icons.cloud_off_outlined,
                          title: 'Requests could not be loaded',
                          subtitle:
                              'Check your internet connection and try again.\n${describeLoadError(snapshot.error!)}',
                          actionLabel: 'Retry',
                          onAction: () => setState(() => _retry++),
                        );
                      }
                      if (!snapshot.hasData)
                        return const SkeletonList(count: 4);

                      final requests = snapshot.data!.docs
                          .where((doc) => _matchesTab(doc.data()))
                          .toList()
                        ..sort((a, b) {
                          DateTime createdAt(
                            QueryDocumentSnapshot<Map<String, dynamic>> doc,
                          ) {
                            final value = doc.data()['createdAt'];
                            return value is Timestamp
                                ? value.toDate()
                                : DateTime.fromMillisecondsSinceEpoch(0);
                          }

                          return createdAt(b).compareTo(createdAt(a));
                        });

                      if (requests.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.inbox_outlined,
                                  size: 52,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'No ${_tabs[_selectedTab].toLowerCase()} requests yet.',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                if (_selectedTab <= 1) ...[
                                  const SizedBox(height: 12),
                                  OutlinedButton.icon(
                                    onPressed: () =>
                                        context.push('/request/new'),
                                    icon: const Icon(Icons.add),
                                    label: const Text('Create a request'),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      }

                      return HunarPullToRefresh(
                          onRefresh: () async {
                            if (mounted) setState(() {});
                          },
                          child: ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                            // +1 footer row when the 100 cap is hit,
                            // so truncation is never silent.
                            itemCount: requests.length +
                                (snapshot.data!.docs.length >= 100 ? 1 : 0),
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              if (index >= requests.length) {
                                return const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: Text(
                                      'Showing your newest 100 requests. '
                                      'Older requests are not listed here.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          color: AppColors.textSecondary)),
                                );
                              }
                              final doc = requests[index];
                              final request = doc.data();
                              final category = request['category'] as String? ??
                                  request['subService'] as String? ??
                                  'Service request';
                              final description =
                                  request['description'] as String? ?? '';
                              final price =
                                  (request['proposedPrice'] as num?)?.toInt() ??
                                      0;
                              final offers =
                                  (request['offerCount'] as num?)?.toInt() ?? 0;
                              final bookingId = request['bookingId'] as String?;

                              final status = myRequestStatusLabel(
                                  _normalized(request), DateTime.now());
                              return Card(
                                child: ListTile(
                                  contentPadding:
                                      const EdgeInsets.all(AppSpace.lg),
                                  title: Row(children: [
                                    Expanded(
                                        child: Text(category,
                                            style: AppType.bodyStrong)),
                                    const SizedBox(width: AppSpace.sm),
                                    StatusBadge(
                                        label: status,
                                        tone: switch (status) {
                                          'Offers' => AppTone.warning,
                                          'Done' => AppTone.success,
                                          'Open' || 'Booked' => AppTone.info,
                                          _ => AppTone.neutral,
                                        }),
                                  ]),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (description.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Text(description,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis),
                                      ],
                                      const SizedBox(height: AppSpace.sm),
                                      Text.rich(TextSpan(
                                          text: pkr(price),
                                          style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.primary),
                                          children: [
                                            TextSpan(
                                                text:
                                                    '  •  $offers ${offers == 1 ? 'offer' : 'offers'}',
                                                style: AppType.caption),
                                          ])),
                                    ],
                                  ),
                                  onTap: () {
                                    if (bookingId != null) {
                                      context.push('/booking/$bookingId');
                                    } else if (offers > 0) {
                                      context.push('/request/${doc.id}/offers');
                                    } else {
                                      context
                                          .push('/request/waiting/${doc.id}');
                                    }
                                  },
                                ),
                              );
                            },
                          ));
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: const CustomerNav(index: 2),
    );
  }
}
