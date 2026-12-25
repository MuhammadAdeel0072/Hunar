import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/data/bidding_logic.dart';
import '../../core/data/booking_repository.dart';
import '../../core/data/journey_logic.dart';
import '../../core/data/notifications.dart';
import '../../core/data/providers.dart';
import '../../core/data/request_details.dart';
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
import 'request_recovery.dart';
import 'schedule_editor.dart';

export 'request_form_screens.dart';

class RequestRepository {
  /// Approved + available workers this request should be shown to.
  /// Spark plan: no onRequestCreated Cloud Function can run, so the
  /// customer client computes the notified list itself (rules cap
  /// and validate it). A failed lookup returns just the targeted
  /// worker (if any) instead of blocking the request.
  Future<List<String>> eligibleWorkerIds(
      RequestDraft d, String customerId) async {
    try {
      final available = FirebaseFirestore.instance
          .collection('workers')
          .where('status', isEqualTo: 'approved')
          .where('available', isEqualTo: true)
          .limit(200);
      // Approved for the trade, and profiles from before separate trade
      // approval, whose main trade counts (decision D2).
      final found = await Future.wait([
        available.where('approvedTrades', arrayContains: d.category).get(),
        available.where('mainTrade', isEqualTo: d.category).get(),
      ]).timeout(const Duration(seconds: 8));
      final docs = {
        for (final snap in found)
          for (final doc in snap.docs) doc.id: doc
      };
      return eligibleNotifiedWorkerIds(
        workers: docs.values.map((doc) {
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
  Future<String> create(RequestDraft d) async {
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
    final ref = FirebaseFirestore.instance.collection('requests').doc();
    final shared = sharedPlace(d.location!);
    // The request and its private address are saved together or not
    // at all; professionals can read only the first one.
    final batch = FirebaseFirestore.instance.batch();
    batch.set(
      ref,
      {
        ...requestDocShape(
          customerId: u.uid,
          category: d.category,
          subService: d.subService,
          description: d.description,
          location: shared['location'] as Object,
          geo: shared['geo'] as Object,
          proposedPrice: d.price,
          notifiedWorkerIds: notified,
          targetWorkerId: d.targetWorkerId,
          expiresAt: Timestamp.fromDate(bidDeadline(now, hours)),
          createdAt: FieldValue.serverTimestamp(),
        ),
        ...scheduleFields(d.scheduledAt, d.windowHours),
        'bidDurationHours': hours,
        'extensionUsed': false,
        'publishedAt': FieldValue.serverTimestamp()
      },
    );
    batch.set(ref.collection('private').doc('location'),
        privatePlace(d.location!, FieldValue.serverTimestamp()));
    await batch.commit();
    await sendNotifications(
      notified,
      type: 'new_request',
      title: 'New ${d.category} request near you',
      body: '${d.description} • ${budgetLabel({'proposedPrice': d.price})}',
      requestId: ref.id,
    );
    return ref.id;
  }

  /// Professionals who match a stored request now, used when it is
  /// reopened.
  Future<List<String>> matchesFor(
      String requestId, Map<String, dynamic> request) async {
    Object? geo = request['geo'];
    try {
      final place = await FirebaseFirestore.instance
          .doc('requests/$requestId/private/location')
          .get();
      geo = place.data()?['geo'] ?? geo;
    } catch (_) {/* the rounded point still finds everyone in range */}
    return eligibleWorkerIds(
      RequestDraft(
        category: request['category'] as String? ?? '',
        targetWorkerId: request['targetWorkerId'] as String?,
        location: geo is GeoPoint
            ? LocationPoint(lat: geo.latitude, lng: geo.longitude)
            : null,
      ),
      FirebaseAuth.instance.currentUser?.uid ?? '',
    );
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
      final eligible = await matchesFor(requestId, r);
      final declined = (r['declinedWorkerIds'] as List?) ?? const [];
      final added = eligible
          .where((id) => !existing.contains(id) && !declined.contains(id))
          .toList();
      if (added.isEmpty) return;
      final merged = [...existing, ...added].take(50).toList();
      await ref.update({
        'notifiedWorkerIds': merged,
        'notifiedCount': merged.length,
      });
      await sendNotifications(
        added,
        type: 'new_request',
        title: 'New ${r['category'] ?? ''} request near you',
        body: '${r['description'] ?? ''} • ${budgetLabel(r)}',
        requestId: requestId,
      );
    } catch (e) {
      logLoadError('refresh notified workers', e);
    }
  }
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
    final ctrl = TextEditingController(text: current > 0 ? '$current' : '');
    final form = GlobalKey<FormState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Change your budget'),
        content: Form(
            key: form,
            child:
                PriceStepperField(controller: ctrl, label: 'New budget (Rs.)')),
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
              child: const Text('Update budget')),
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
      await BookingRepository().notifyQuoting(widget.requestId,
          'The customer changed the budget', 'New budget: ${pkr(price)}');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Budget updated to ${pkr(price)}. '
                'Professionals now see it.')));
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

  /// A new time is a material change, so everyone who quoted is told
  /// (FR-CUS-019).
  Future<void> _editSchedule(Map<String, dynamic> m) async {
    final start = (m['scheduledAt'] as Timestamp?)?.toDate();
    final end = (m['scheduledUntil'] as Timestamp?)?.toDate();
    var from = start;
    var hours =
        start == null || end == null ? 2 : end.difference(start).inHours;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('When do you need it?'),
        scrollable: true,
        content: SizedBox(
          width: double.maxFinite,
          child: ScheduleEditor(
              from: from,
              hours: hours,
              onChanged: (f, h) {
                from = f;
                hours = h;
              }),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Save')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final late = scheduleError(from, DateTime.now());
    if (late != null) return showAppMessage(context, late);
    final fields = scheduleFields(from, hours);
    if (scheduleLabel(fields) == scheduleLabel(m)) return;
    try {
      await FirebaseFirestore.instance
          .collection('requests')
          .doc(widget.requestId)
          .update({...fields, 'updatedAt': FieldValue.serverTimestamp()});
      await BookingRepository().notifyQuoting(
          widget.requestId,
          'The customer changed the time',
          'New time: ${scheduleLabel(fields)}');
      if (mounted) showAppMessage(context, 'Time updated.');
    } catch (e) {
      logLoadError('edit schedule', e);
      if (mounted) {
        showAppMessage(context,
            'Time could not be saved. Check your connection and try again.');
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
                    Future<void> cancelRequest() async {
                      if (await cancelOwnRequest(context, widget.requestId)) {
                        // Clear any draft target so it cannot leak into
                        // the next request.
                        ref.read(requestDraftProvider.notifier).state =
                            const RequestDraft();
                        if (context.mounted) context.go('/requests');
                      }
                    }

                    if (!biddingOpen(m, DateTime.now()) &&
                        m['status'] != 'open' &&
                        m['status'] != 'offered') {
                      return RequestStatusView(
                          requestId: widget.requestId,
                          request: m,
                          onCancelRequest: cancelRequest);
                    }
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
                                      '${budgetLabel(m)} • ${scheduleLabel(m)}\n${m['description'] ?? ''}',
                                      maxLines: 3,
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
                                label: m['proposedPrice'] == null
                                    ? 'Add a budget'
                                    : 'Change budget (${budgetLabel(m)})',
                                icon: Icons.payments_outlined,
                                onPressed: () => _editFare(
                                    context,
                                    ((m['proposedPrice'] as num?) ?? 0)
                                        .toInt())),
                            const SizedBox(height: 10),
                            OutlineButtonX(
                                label: 'Change time',
                                icon: Icons.schedule_outlined,
                                onPressed: () => _editSchedule(m)),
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
                                          maxLength: 3000),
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
                                      await BookingRepository().notifyQuoting(
                                          widget.requestId,
                                          'The customer changed the request',
                                          'Read the new description before you '
                                              'confirm your price.');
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
                              onPressed: cancelRequest,
                              child: const Text('Cancel request')),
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
  @override
  void initState() {
    super.initState();
    if (firebaseReady) BookingRepository().tidyAll();
  }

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
                                          'Offers' ||
                                          'Action needed' =>
                                            AppTone.warning,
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
                                          text: budgetLabel(request),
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
                                    if (bookingId != null &&
                                        request['status'] != 'action_needed' &&
                                        request['status'] != 'open') {
                                      context.push('/booking/$bookingId');
                                    } else if (offers > 0 &&
                                        request['status'] == 'open') {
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
