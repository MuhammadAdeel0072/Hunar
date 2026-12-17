import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/data/bidding_logic.dart';
import '../../core/data/category_icons.dart';
import '../../core/data/booking_logic.dart';
import '../../core/data/dispute_logic.dart';
import '../../core/data/journey_logic.dart'
    show bookingAddressOf, bookingAddressVisible, bookingDocShape, statusLabel;
import '../../core/data/notification_logic.dart';
import '../../core/data/notifications.dart';
import '../profile/local_profile.dart';
import '../../core/data/wallet_logic.dart';
import '../../core/data/providers.dart';
import '../../core/models/models.dart' show RequestDraft;
import '../../core/profile_photo.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/ui_kit.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/widgets.dart';
import '../chat/chat_screens.dart' show openChat, openChatWithWorker;
import '../chat/chat_models.dart' show chatClosedForBookingStatus;
import '../profile/profile_extras.dart' show FavouriteButton;
import '../../core/widgets/pull_to_refresh.dart';

export '../chat/chat_screens.dart'
    show ChatInboxScreen, ChatRoomScreen, openChat;

FirebaseFirestore get _db => FirebaseFirestore.instance;
String? get _uid =>
    firebaseReady ? FirebaseAuth.instance.currentUser?.uid : null;

void _snack(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

/// One date style for bookings, e.g. "17 Dec 2026 • 12:50 AM".
String _dateTimeLabel(DateTime d) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  final l = d.toLocal();
  final h = l.hour % 12 == 0 ? 12 : l.hour % 12;
  final m = l.minute.toString().padLeft(2, '0');
  return '${l.day} ${months[l.month - 1]} ${l.year} • '
      '$h:$m ${l.hour >= 12 ? 'PM' : 'AM'}';
}

Widget _workerHeader({
  required String name,
  required String service,
  required String area,
  required double rating,
  required int reviews,
  required bool available,
  required bool verified,
  String? photoData,
  String? photoUrl,
}) =>
    Row(children: [
      PhotoAvatar(
          name: name,
          photoData: photoData,
          photoUrl: photoUrl,
          radius: 32,
          backgroundColor: AppColors.tint,
          foregroundColor: AppColors.primaryPressed),
      const SizedBox(width: 14),
      Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Flexible(
              child: Text(name,
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w700))),
          if (verified)
            const Padding(
                padding: EdgeInsets.only(left: 4),
                child:
                    Icon(Icons.verified, size: 18, color: AppColors.primary)),
        ]),
        Text('$service • $area',
            style: const TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: 4),
        Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpace.sm,
            runSpacing: AppSpace.xs,
            children: [
              if (reviews > 0)
                Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.star, size: 16, color: AppColors.accent),
                  const SizedBox(width: 3),
                  Text(rating.toStringAsFixed(1),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(' ($reviews ${reviews == 1 ? 'review' : 'reviews'})',
                      style: AppType.caption),
                ])
              else
                const Text('No reviews yet', style: AppType.caption),
              StatusBadge(
                  label: available ? 'Available now' : 'Busy',
                  tone: available ? AppTone.success : AppTone.neutral),
            ]),
      ])),
    ]);

/// SCR-037/038/039/040 Worker profile, portfolio, reviews, services.
class WorkerProfileScreen extends ConsumerStatefulWidget {
  const WorkerProfileScreen({super.key, required this.workerId});
  final String workerId;
  @override
  ConsumerState<WorkerProfileScreen> createState() => _WorkerProfileState();
}

class _WorkerProfileState extends ConsumerState<WorkerProfileScreen> {
  int _retry = 0;
  int _reviewsRetry = 0;
  String get workerId => widget.workerId;

  @override
  Widget build(BuildContext context) {
    if (!firebaseReady) {
      return Scaffold(
        appBar: AppBar(
            leading: const AppBackButton(fallback: '/home'),
            title: const Text('Worker profile')),
        body: FriendlyEmpty(
          icon: Icons.cloud_off_outlined,
          title: 'Profile could not be loaded',
          subtitle:
              'The server is not available right now. Check your connection and try again.',
          actionLabel: 'Retry',
          onAction: () => setState(() => _retry++),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
          leading: const AppBackButton(fallback: '/home'),
          title: const Text('Worker profile')),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        key: ValueKey(_retry),
        stream: _db.collection('workers').doc(workerId).snapshots(),
        builder: (context, snap) {
          if (snap.hasError) {
            logLoadError('worker profile', snap.error!);
            return FriendlyEmpty(
              icon: Icons.cloud_off_outlined,
              title: 'Could not load profile',
              subtitle: 'Check your internet connection and try again.'
                  '\n${describeLoadError(snap.error!)}',
              actionLabel: 'Retry',
              onAction: () => setState(() => _retry++),
            );
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final m = snap.data!.data();
          if (m == null) {
            return FriendlyEmpty(
              icon: Icons.person_off_outlined,
              title: 'This worker is no longer available',
              subtitle: 'View other workers on the map.',
              actionLabel: 'View workers on map',
              onAction: () => context.go('/search'),
            );
          }
          final name = (m['displayName'] as String?) ?? 'Worker';
          final services =
              (m['services'] as List?)?.cast<dynamic>() ?? const [];
          return ListView(padding: const EdgeInsets.all(16), children: [
            _workerHeader(
                name: name,
                service: '${m['mainTrade'] ?? ''}',
                area: '${m['areaLabel'] ?? ''}',
                rating: ((m['ratingAvg'] as num?) ?? 0).toDouble(),
                reviews: ((m['reviewCount'] as num?) ?? 0).toInt(),
                available: m['available'] == true,
                verified: m['verifiedId'] == true,
                photoData: m['photoData'] as String?,
                photoUrl: m['photoUrl'] as String?),
            const SizedBox(height: 16),
            Card(
                child: ListTile(
              title: const Text('Base fee'),
              trailing: Text(pkr((m['baseFee'] as num?) ?? 0),
                  style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary)),
              subtitle: Text(
                  'Covers up to ${(m['radiusKm'] as num?) ?? 10} km from ${m['areaLabel'] ?? 'base point'}'),
            )),
            if ((m['bio'] as String?)?.isNotEmpty == true) ...[
              const SizedBox(height: 14),
              const Text('About',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 4),
              Text(m['bio'] as String),
            ],
            if ((m['experienceYears'] as num?) != null) ...[
              const SizedBox(height: 10),
              Text('Experience: ${m['experienceYears']} years'),
            ],
            if (services.isNotEmpty) ...[
              const SizedBox(height: 14),
              const Text('Services and prices', style: AppType.section),
              const SizedBox(height: AppSpace.sm),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
                  child: Column(children: [
                    for (final (i, s) in services.whereType<Map>().indexed) ...[
                      if (i > 0) const Divider(),
                      Padding(
                        padding:
                            const EdgeInsets.symmetric(vertical: AppSpace.md),
                        child: Row(children: [
                          Expanded(
                              child: Text('${s['name'] ?? ''}',
                                  style: AppType.body)),
                          const SizedBox(width: AppSpace.md),
                          Text(pkr((s['price'] as num?) ?? 0),
                              style: AppType.bodyStrong),
                        ]),
                      ),
                    ],
                  ]),
                ),
              ),
            ],
            if ((m['portfolioUrls'] as List?)?.isNotEmpty == true) ...[
              const SizedBox(height: 14),
              const Text('Portfolio · Work photos',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 8),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: [
                  for (final u in (m['portfolioUrls'] as List))
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network('$u',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const ColoredBox(
                              color: AppColors.surface,
                              child: Icon(Icons.image_not_supported_outlined))),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            const Text('Reviews',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 6),
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              key: ValueKey(_reviewsRetry),
              stream: _db
                  .collection('reviews')
                  .where('workerId', isEqualTo: workerId)
                  // Admin-hidden reviews are excluded by rules; the
                  // query must prove it only asks for visible ones.
                  .where('hidden', isEqualTo: false)
                  .limit(20)
                  .snapshots(),
              builder: (context, rs) {
                if (rs.hasError) {
                  logLoadError('reviews', rs.error!);
                  return Row(children: [
                    Expanded(
                      child: Text(
                          'Reviews could not be loaded. ${describeLoadError(rs.error!)}',
                          style:
                              const TextStyle(color: AppColors.textSecondary)),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _reviewsRetry++),
                      child: const Text('Retry'),
                    ),
                  ]);
                }
                if (!rs.hasData) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final docs = rs.data?.docs ?? [];
                if (docs.isEmpty) {
                  return const Text('No reviews yet.',
                      style: TextStyle(color: AppColors.textSecondary));
                }
                return Column(children: [
                  for (final d in docs)
                    Card(
                        child: ListTile(
                      leading: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.star,
                            size: 18, color: AppColors.accent),
                        Text(' ${d.data()['rating'] ?? ''}',
                            style: AppType.bodyStrong),
                      ]),
                      title: Text(
                          d.data()['customerName'] as String? ?? 'Customer'),
                      subtitle: Text(d.data()['text'] as String? ?? ''),
                    )),
                ]);
              },
            ),
            const SizedBox(height: 80),
          ]);
        },
      ),
      bottomNavigationBar: _RealProfileActions(workerId: workerId),
    );
  }
}

/// Bottom actions for a worker profile, with the worker's real
/// name/trade from Firestore. Hidden until the profile loads.
class _RealProfileActions extends ConsumerWidget {
  const _RealProfileActions({required this.workerId});
  final String workerId;
  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _db.collection('workers').doc(workerId).snapshots(),
        builder: (context, snap) {
          if (snap.hasError) {
            logLoadError('worker profile actions', snap.error!);
          }
          final m = snap.data?.data();
          if (m == null) return const SizedBox.shrink();
          final name = (m['displayName'] as String?) ?? 'Worker';
          final service = m['mainTrade'] as String?;
          return BottomBarButton(
            child: Row(children: [
              FavouriteButton(workerId: workerId),
              IconButton(
                  tooltip: 'Chat with $name',
                  color: AppColors.primary,
                  onPressed: () =>
                      openChatWithWorker(context, workerId, otherName: name),
                  icon: const Icon(Icons.chat_bubble_outline)),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                  child: PrimaryButton(
                      label: 'Request this worker',
                      onPressed: () {
                        if (service != null && service.isNotEmpty) {
                          ref.read(selectedCategoryProvider.notifier).state =
                              service;
                        }
                        ref.read(requestDraftProvider.notifier).state =
                            RequestDraft(
                                category: service ?? 'Electrician',
                                targetWorkerId: workerId);
                        context.push('/request/new?targeted=1');
                      })),
            ]),
          );
        },
      );
}

/// Offer/booking list card: price sits in the top-right corner
/// and the status label in the opposite (bottom-left) corner, so
/// the two never crowd each other; long names/prices ellipsize
/// instead of overflowing.
Widget bookingOfferCard({
  required String workerName,
  required int price,
  String? message,
  int? etaMinutes,
  required String status,
  int? counterPrice,
  VoidCallback? onAccept,
  VoidCallback? onCounter,
  VoidCallback? onChat,
  VoidCallback? onDecline,
  bool lowest = false,
}) =>
    Builder(builder: (context) {
      final large = usesLargeText(context);
      final priceBlock = Column(
          crossAxisAlignment:
              large ? CrossAxisAlignment.start : CrossAxisAlignment.end,
          children: [
            Text(pkr(price),
                style: AppType.price, maxLines: 1, softWrap: false),
            if (lowest) ...[
              const SizedBox(height: AppSpace.xs),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 150),
                child: const StatusBadge(
                    label: 'Lowest price',
                    icon: Icons.south,
                    tone: AppTone.success),
              ),
            ],
          ]);
      return Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.tint,
                  foregroundColor: AppColors.primaryPressed,
                  child: Text(
                      workerName.trim().isEmpty
                          ? '?'
                          : workerName.trim()[0].toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.w700))),
              const SizedBox(width: AppSpace.md),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(workerName,
                        style: AppType.bodyStrong,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    if (etaMinutes != null)
                      Text('Can arrive in about $etaMinutes minutes',
                          style: AppType.caption,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                    if (large) priceBlock,
                  ])),
              if (!large) ...[
                const SizedBox(width: AppSpace.sm),
                Flexible(child: priceBlock),
              ],
            ]),
            if (message != null && message.isNotEmpty)
              Padding(
                  padding: const EdgeInsets.only(top: AppSpace.sm),
                  child: Text(message)),
            if (status == 'countered' && counterPrice != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpace.sm),
                child: StatusBadge(
                    label: 'Your counter-offer: ${pkr(counterPrice)}',
                    tone: AppTone.warning),
              ),
            const SizedBox(height: 10),
            // Status label in the bottom-left corner, opposite the
            // price (top-right); response/ETA text stays top-left.
            Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                child: StatusBadge(
                    label: statusLabel(status), tone: statusTone(status)),
              ),
            ),
            if (status == 'pending' || status == 'countered') ...[
              const SizedBox(height: 10),
              ActionRow(children: [
                if (onCounter != null)
                  OutlinedButton(
                      onPressed: onCounter, child: const Text('Counter')),
                if (onAccept != null)
                  FilledButton(
                      onPressed: onAccept, child: const Text('Accept')),
              ]),
              if (onChat != null || onDecline != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpace.xs),
                  child: SizedBox(
                    width: double.infinity,
                    child:
                        Wrap(alignment: WrapAlignment.spaceBetween, children: [
                      if (onChat != null)
                        TextButton.icon(
                            onPressed: onChat,
                            icon:
                                const Icon(Icons.chat_bubble_outline, size: 18),
                            label: const Text('Chat')),
                      if (onDecline != null)
                        TextButton(
                            onPressed: onDecline,
                            style: TextButton.styleFrom(
                                foregroundColor: AppColors.dangerText),
                            child: const Text('Decline offer')),
                    ]),
                  ),
                ),
            ],
          ]),
        ),
      );
    });

Future<int?> _counterDialog(BuildContext context, {int? initialPrice}) async {
  final ctrl =
      TextEditingController(text: initialPrice == null ? '' : '$initialPrice');
  final form = GlobalKey<FormState>();
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Counter-offer'),
      content: Form(key: form, child: PriceStepperField(controller: ctrl)),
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
            child: const Text('Send')),
      ],
    ),
  );
  final price = PriceStepperField.parse(ctrl.text);
  return (ok == true && price != null && price > 0) ? price : null;
}

/// SCR-054/056 Offers on one of my requests; accept creates the booking.
/// Backend errors show a genuine error with retry; no sample offers are
/// ever substituted.
class OffersScreen extends StatefulWidget {
  const OffersScreen({super.key, required this.requestId});
  final String requestId;
  @override
  State<OffersScreen> createState() => _OffersState();
}

class _OffersState extends State<OffersScreen> {
  int _retry = 0;
  int _limit = 50;

  /// Set the moment an offer is accepted: the whole pending list
  /// disappears at once, and only comes back if accepting fails.
  bool _accepted = false;

  /// FR-BID-008: atomic one-winner selection. Transaction re-reads
  /// request + every bid, deterministic booking id makes a second
  /// booking structurally impossible, losing bids close in the same
  /// transaction, unaccepted counter price is never used.
  Future<void> _acceptReal(
      QueryDocumentSnapshot<Map<String, dynamic>> offer) async {
    final o = offer.data();
    setState(() => _accepted = true);
    final bookingRef =
        _db.collection('bookings').doc(bookingDocId(widget.requestId));
    try {
      final all = await _db
          .collection('offers')
          .where('requestId', isEqualTo: widget.requestId)
          .limit(100)
          .get();
      // Existing-booking check via query, never tx.get(bookingRef):
      // the booking does not exist yet and published rules read
      // resource.data, so that get was permission-denied and every
      // first accept failed disguised as "may have expired".
      final existingBooking = await _db
          .collection('bookings')
          .where('customerId', isEqualTo: _uid)
          .where('requestId', isEqualTo: widget.requestId)
          .limit(1)
          .get();
      if (existingBooking.docs.isNotEmpty) {
        throw StateError('A booking already exists for this request.');
      }
      await _db.runTransaction((tx) async {
        final reqRef = _db.collection('requests').doc(widget.requestId);
        final reqSnap = await tx.get(reqRef);
        final req = reqSnap.data() ?? {};
        final exp = req['expiresAt'];
        final reqMap = {
          ...req,
          if (exp is Timestamp) 'expiresAt': exp.toDate()
        };
        final block = acceptOfferBlockReason(
          request: reqMap,
          offer: o,
          customerId: _uid ?? '',
          now: DateTime.now(),
        );
        if (block != null) throw StateError(block);
        final snaps = <String, Map<String, dynamic>>{};
        for (final d in all.docs) {
          snaps[d.id] = (await tx.get(d.reference)).data() ?? {};
        }
        final plan = winnerSelectionPlan(
          offers: [for (final e in snaps.entries) (id: e.key, data: e.value)],
          winnerOfferId: offer.id,
        );
        final winner = snaps[offer.id]!;
        // No tx.get(bookingRef) existence check (missing-doc read is
        // denied by published rules). One-winner safety comes from
        // the deterministic booking id + this transaction re-reading
        // the request: a concurrent accept flips it to booked and
        // the retry sees the block reason above.
        final sysSnap = await tx.get(_db.collection('settings').doc('system'));
        final bps = commissionBps(sysSnap.data()?['commissionBps']);
        final winnerId = winner['workerId'] as String? ?? '';
        if (winnerId.isEmpty ||
            winnerId == _uid ||
            winner['requestId'] != widget.requestId) {
          throw StateError('Winning bid is invalid.');
        }
        tx.set(
            bookingRef,
            bookingDocShape(
              requestId: widget.requestId,
              customerId: _uid!,
              workerId: winner['workerId'] as String? ?? '',
              workerName: winner['workerName'] as String? ?? '',
              category: req['category'] as String? ??
                  winner['category'] as String? ??
                  '',
              agreedPrice: agreedBidPrice(winner),
              commissionBps: bps,
              commissionPaisa: commissionPaisa(
                  agreedPricePkr: agreedBidPrice(winner).toInt(), bps: bps),
              offerId: offer.id,
              scheduledAt: req['scheduledAt'],
              createdAt: FieldValue.serverTimestamp(),
            ));
        tx.update(reqRef, {
          'status': 'booked',
          'bookingId': bookingRef.id,
          'assignedWorkerId': winner['workerId'],
        });
        plan.forEach((id, status) {
          tx.update(_db.collection('offers').doc(id), {'status': status});
        });
      });
      await sendNotification(
        userId: o['workerId'] as String? ?? '',
        type: 'offer_accepted',
        title: 'New booking received',
        body: '${o['category'] ?? ''} • ${pkr(agreedBidPrice(o))} — '
            'tap to view and accept the booking.',
        requestId: widget.requestId,
        bookingId: bookingRef.id,
      );
      if (mounted) context.go('/booking/${bookingRef.id}');
    } catch (e) {
      logLoadError('accept offer', e);
      if (mounted) {
        setState(() => _accepted = false);
        _snack(
            context,
            e is StateError
                ? e.message
                : e is FirebaseException && e.code == 'permission-denied'
                    ? 'Could not accept this offer: permission was denied. '
                        'Refresh the offers and try again.'
                    : 'Could not accept this offer. Check your connection and try again.');
      }
    }
  }

  // Rules are not filters: a worker querying every offer on the
  // request is denied wholesale because other workers' offers are
  // not readable. The customer (request owner) sees all offers; a
  // worker sees only their own offer on this request.
  Widget _realOffers({required bool isCustomer, required String customerId}) =>
      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        key: ValueKey(_retry),
        stream: isCustomer
            ? _db
                .collection('offers')
                .where('requestId', isEqualTo: widget.requestId)
                .limit(_limit)
                .snapshots()
            : _db
                .collection('offers')
                .where('requestId', isEqualTo: widget.requestId)
                .where('workerId', isEqualTo: _uid)
                .limit(_limit)
                .snapshots(),
        builder: (context, snap) {
          if (snap.hasError) {
            logLoadError('offers', snap.error!);
            return FriendlyEmpty(
              icon: Icons.cloud_off_outlined,
              title: 'Offers could not be loaded',
              subtitle: 'Check your internet connection and try again.',
              actionLabel: 'Retry',
              onAction: () => setState(() => _retry++),
            );
          }
          if (!snap.hasData) return const SkeletonList();
          // Pending-only: accepted/declined/withdrawn offers are gone
          // for good, and once one offer is accepted the rest of the
          // list disappears with it (v5.1.7).
          final docs = _accepted
              ? <QueryDocumentSnapshot<Map<String, dynamic>>>[]
              : (snap.data!.docs
                  .where((d) =>
                      !isCustomer ||
                      const {'pending', 'countered'}
                          .contains(d.data()['status'] ?? 'pending'))
                  .toList()
                ..sort((a, b) => ((a.data()['price'] as num?) ?? 0)
                    .compareTo((b.data()['price'] as num?) ?? 0)));
          if (docs.isEmpty && snap.data!.docs.isNotEmpty) {
            // Offers existed but every one is decided (accepted /
            // declined): show the empty state, never resurrect them.
            return const FriendlyEmpty(
              icon: Icons.handshake_outlined,
              title: 'No pending offers',
              subtitle:
                  'Accepted and declined offers do not come back. Your booking is in My requests.',
            );
          }
          if (docs.isEmpty) {
            return isCustomer
                ? const FriendlyEmpty(
                    icon: Icons.handshake_outlined,
                    title: 'No offers yet',
                    subtitle:
                        'Workers near you were notified. Offers will appear here live as soon as they arrive.',
                  )
                : FriendlyEmpty(
                    icon: Icons.handshake_outlined,
                    title: 'No offer sent yet',
                    subtitle: 'You have not sent an offer on this request yet.',
                    actionLabel: 'Go to new requests',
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
                    docs.length + (snap.data!.docs.length >= _limit ? 1 : 0),
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  if (i >= docs.length) {
                    return TextButton(
                      onPressed: () => setState(() => _limit += 50),
                      child: const Text('Load more'),
                    );
                  }
                  final d = docs[i];
                  final o = d.data();
                  return bookingOfferCard(
                    workerName: o['workerName'] as String? ?? 'Worker',
                    price: ((o['price'] as num?) ?? 0).toInt(),
                    message: o['message'] as String?,
                    etaMinutes: (o['etaMinutes'] as num?)?.toInt(),
                    status: o['status'] as String? ?? 'pending',
                    counterPrice: (o['counterPrice'] as num?)?.toInt(),
                    // The list is sorted by price, cheapest first.
                    lowest: isCustomer && i == 0 && docs.length > 1,
                    onChat: () => openChat(
                        context,
                        isCustomer
                            ? o['workerId'] as String? ?? ''
                            : customerId,
                        otherName: isCustomer
                            ? o['workerName'] as String? ?? ''
                            : 'Customer',
                        requestId: widget.requestId),
                    onCounter: !isCustomer
                        ? null
                        : () async {
                            final price = await _counterDialog(context,
                                initialPrice:
                                    ((o['price'] as num?) ?? 0).toInt());
                            if (price == null) return;
                            try {
                              // Re-counter MUST clear any earlier
                              // counterAccepted (rules require it),
                              // or the new counter would price the
                              // booking without worker acceptance.
                              await d.reference
                                  .update(counterOfferFields(price));
                              await sendNotification(
                                userId: o['workerId'] as String? ?? '',
                                type: 'offer_countered',
                                title: 'Customer sent a counter-offer',
                                body: '${o['category'] ?? ''} • ${pkr(price)}',
                                requestId: widget.requestId,
                              );
                              if (context.mounted)
                                _snack(context, 'Counter-offer sent.');
                            } catch (e) {
                              logLoadError('counter offer', e);
                              if (context.mounted) {
                                _snack(context,
                                    'Could not send the counter-offer.');
                              }
                            }
                          },
                    onAccept: isCustomer ? () => _acceptReal(d) : null,
                    onDecline: !isCustomer
                        ? null
                        : () async {
                            try {
                              await d.reference.update({'status': 'declined'});
                              await sendNotification(
                                userId: o['workerId'] as String? ?? '',
                                type: 'offer_declined',
                                title: 'Offer declined',
                                body:
                                    '${o['category'] ?? ''} • ${pkr(((o['price'] as num?) ?? 0).toInt())}',
                                requestId: widget.requestId,
                              );
                              if (context.mounted)
                                _snack(context, 'Offer declined.');
                            } catch (e) {
                              logLoadError('decline offer', e);
                              if (context.mounted) {
                                _snack(
                                    context, 'Could not decline this offer.');
                              }
                            }
                          },
                  );
                },
              ));
        },
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
            leading: const AppBackButton(fallback: '/home'),
            title: const Text('Offers')),
        body: !firebaseReady
            ? FriendlyEmpty(
                icon: Icons.cloud_off_outlined,
                title: 'Offers could not be loaded',
                subtitle:
                    'The server is not available right now. Check your connection and try again.',
                actionLabel: 'Retry',
                onAction: () => setState(() => _retry++),
              )
            : StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                key: ValueKey(_retry),
                stream: _db
                    .collection('requests')
                    .doc(widget.requestId)
                    .snapshots(),
                builder: (context, reqSnap) {
                  if (reqSnap.hasError) {
                    logLoadError('offers request', reqSnap.error!);
                    final denied = reqSnap.error is FirebaseException &&
                        (reqSnap.error as FirebaseException).code ==
                            'permission-denied';
                    return FriendlyEmpty(
                      icon: Icons.cloud_off_outlined,
                      title: denied
                          ? 'Request not available'
                          : 'Offers could not be loaded',
                      subtitle: denied
                          ? 'This request is not available to your account.'
                          : 'Check your internet connection and try again.',
                      actionLabel: denied ? 'Back' : 'Retry',
                      onAction: denied
                          ? () => context.go('/home')
                          : () => setState(() => _retry++),
                    );
                  }
                  if (!reqSnap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!reqSnap.data!.exists) {
                    return FriendlyEmpty(
                      icon: Icons.inbox_outlined,
                      title: 'Request not found',
                      subtitle:
                          'This request no longer exists or is not available to your account.',
                      actionLabel: 'Back to my requests',
                      onAction: () => context.go('/requests'),
                    );
                  }
                  // Once the request is booked/cancelled/finished, its
                  // offers are decided as a whole: never show the
                  // remaining pending offers again on reopen (v5.1.7).
                  // Firestore rules do not let the customer mark other
                  // workers' offers declined, so the request status is
                  // the persisted decision here.
                  final reqData = reqSnap.data?.data() ?? {};
                  final reqStatus = reqData['status'] as String?;
                  final customerId = reqData['customerId'] as String? ?? '';
                  final isCustomer = customerId == _uid;
                  if (isCustomer &&
                      const {'booked', 'cancelled', 'completed', 'expired'}
                          .contains(reqStatus)) {
                    return const FriendlyEmpty(
                      icon: Icons.handshake_outlined,
                      title: 'No pending offers',
                      subtitle:
                          'This request is already decided. Accepted and declined offers do not come back.',
                    );
                  }
                  return _realOffers(
                      isCustomer: isCustomer, customerId: customerId);
                },
              ));
  }
}

/// SCR-060/061/062/063 Booking detail with cancel / complete / chat.
class BookingDetailScreen extends StatefulWidget {
  const BookingDetailScreen({super.key, required this.bookingId});
  final String bookingId;
  @override
  State<BookingDetailScreen> createState() => _BookingDetailState();
}

class _BookingDetailState extends State<BookingDetailScreen> {
  int _retry = 0;

  String? _otherUid;
  String _category = '';

  String _status = 'awaiting_acceptance';
  bool _isCustomer = true;
  bool _busy = false;

  /// Authorized lifecycle transition (booking_logic table, mirrored
  /// in rules). Invalid/duplicate taps are rejected before any write;
  /// timestamps are server-side; agreed price is never touched.
  Future<void> _setStatus(String status,
      {Map<String, dynamic> extra = const {}}) async {
    if (_busy) return;
    if (!bookingTransitionAllowed(
        from: _status,
        to: status,
        isCustomer: _isCustomer,
        isWorker: !_isCustomer)) {
      if (mounted) {
        _snack(context,
            'This booking cannot move from ${statusLabel(_status)} to ${statusLabel(status)}.');
      }
      return;
    }
    setState(() => _busy = true);
    try {
      await _db.runTransaction((tx) async {
        final bRef = _db.collection('bookings').doc(widget.bookingId);
        final bSnap = await tx.get(bRef);
        final b = bSnap.data() ?? {};
        if (b['status'] != _status) throw StateError('stale-booking');
        final workerId = b['workerId'] as String? ?? '';
        final price = ((b['agreedPrice'] as num?) ?? 0).toInt();
        var commission = ((b['commissionPaisa'] as num?) ?? 0).toInt();
        var bps = ((b['commissionBps'] as num?) ?? 0).toInt();
        final walletRef = _db.collection('wallets').doc(workerId);
        WalletBalances? balances;
        String? ledgerType;
        if (status == 'booked') {
          final sys = await tx.get(_db.collection('settings').doc('system'));
          bps = commissionBps(sys.data()?['commissionBps']);
          commission = commissionPaisa(agreedPricePkr: price, bps: bps);
          final w = await tx.get(walletRef);
          balances = WalletBalances.from(w.data()).reserve(commission);
          ledgerType = 'commission_reserve';
        } else if (status == 'completed') {
          // Settle even at zero commission: deduction + earnings
          // ledger and commissionState deducted, exactly once.
          // A completed booking whose commission was never reserved
          // fails closed instead of skipping settlement.
          if (b['commissionState'] != 'reserved') {
            throw StateError('commission-not-reserved');
          }
          final w = await tx.get(walletRef);
          balances = WalletBalances.from(w.data()).deduct(commission);
          ledgerType = 'commission_deduction';
        } else if (status == 'cancelled' &&
            const {'booked', 'on_the_way'}.contains(_status) &&
            b['commissionState'] == 'reserved') {
          final w = await tx.get(walletRef);
          balances = WalletBalances.from(w.data()).release(commission);
          ledgerType = 'commission_release';
        }
        if (balances != null && ledgerType != null) {
          tx.set(
              walletRef,
              {
                'workerId': workerId,
                'availablePaisa': balances.availablePaisa,
                'reservedPaisa': balances.reservedPaisa,
                'currency': 'PKR',
                // Atomic binding checked by rules via getAfter():
                // this wallet move is valid only with the booking
                // transition + deterministic ledger in the same tx.
                'lastOp': ledgerType,
                'lastOpRef': widget.bookingId,
                'updatedAt': FieldValue.serverTimestamp(),
              },
              SetOptions(merge: true));
          tx.set(
              _db
                  .collection('walletTransactions')
                  .doc(ledgerDocId(widget.bookingId, ledgerType)),
              {
                'workerId': workerId,
                'type': ledgerType,
                'amountPaisa': commission,
                'currency': 'PKR',
                'status': 'completed',
                'reference': widget.bookingId,
                'bookingId': widget.bookingId,
                'commissionBps': bps,
                'agreedPricePkr': price,
                'actorId': _uid,
                'createdAt': FieldValue.serverTimestamp(),
              });
          if (ledgerType == 'commission_deduction') {
            tx.set(
                _db
                    .collection('walletTransactions')
                    .doc(ledgerDocId(widget.bookingId, 'earnings_record')),
                {
                  'workerId': workerId,
                  'type': 'earnings_record',
                  'amountPaisa': price * 100,
                  'currency': 'PKR',
                  'status': 'completed',
                  'reference': widget.bookingId,
                  'bookingId': widget.bookingId,
                  'actorId': _uid,
                  'createdAt': FieldValue.serverTimestamp(),
                });
          }
        }
        tx.update(bRef, {
          'status': status,
          'statusUpdatedAt': FieldValue.serverTimestamp(),
          if (status == 'booked') 'acceptedAt': FieldValue.serverTimestamp(),
          if (status == 'declined') 'declinedAt': FieldValue.serverTimestamp(),
          if (status == 'cancelled')
            'cancelledAt': FieldValue.serverTimestamp(),
          if (status == 'completed')
            'completedAt': FieldValue.serverTimestamp(),
          if (status == 'disputed') 'disputedAt': FieldValue.serverTimestamp(),
          if (status == 'booked') 'commissionPaisa': commission,
          if (status == 'booked') 'commissionBps': bps,
          if (ledgerType == 'commission_reserve') 'commissionState': 'reserved',
          if (ledgerType == 'commission_deduction')
            'commissionState': 'deducted',
          if (ledgerType == 'commission_release') 'commissionState': 'released',
          ...extra,
        });
      });
      await sendNotification(
        userId: _otherUid ?? '',
        type: 'booking_update',
        title: 'Booking update: ${statusLabel(status)}',
        body: _category,
        bookingId: widget.bookingId,
        dedupeEvent: status,
      );
      if (mounted) _snack(context, 'Booking: ${statusLabel(status)}.');
    } catch (e) {
      logLoadError('booking status', e);
      if (mounted) {
        _snack(context, bookingUpdateErrorMessage(e, status));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _updateBooking(
      Map<String, dynamic> fields, String message) async {
    if (_busy) return;
    _busy = true;
    try {
      await _db.collection('bookings').doc(widget.bookingId).update(fields);
      await sendNotification(
        userId: _otherUid ?? '',
        type: 'booking_update',
        title: message,
        body: _category,
        bookingId: widget.bookingId,
        dedupeEvent:
            'schedule_${fields['proposedScheduledAt'] ?? fields['scheduledAt'] ?? ''}',
      );
      if (mounted) _snack(context, message);
    } catch (e) {
      logLoadError('booking schedule', e);
      if (mounted) _snack(context, 'Could not update the schedule.');
    } finally {
      _busy = false;
    }
  }

  Future<void> _proposeReschedule() async {
    final now = DateTime.now();
    final date = await showDatePicker(
        context: context,
        initialDate: now.add(const Duration(days: 1)),
        firstDate: now,
        lastDate: now.add(const Duration(days: 90)));
    if (date == null || !mounted) return;
    final time = await showTimePicker(
        context: context, initialTime: const TimeOfDay(hour: 10, minute: 0));
    if (time == null || !mounted) return;
    final proposed =
        DateTime(date.year, date.month, date.day, time.hour, time.minute);
    if (!rescheduleProposalValid(
        status: _status, current: _scheduledAt, proposed: proposed, now: now)) {
      _snack(context, 'Choose a different future date and time.');
      return;
    }
    await _updateBooking({
      'proposedScheduledAt': Timestamp.fromDate(proposed.toUtc()),
      'proposedBy': _uid,
    }, 'Reschedule proposed — waiting for the other party to accept.');
  }

  DateTime? _scheduledAt;
  DateTime? _completedAt;

  Widget _bookingBody({
    required String category,
    required String workerName,
    required int price,
    required String status,
    required bool isCustomer,
    required void Function(String) setStatus,
    VoidCallback? onChat,
    DateTime? scheduledAt,
    DateTime? proposedScheduledAt,
    bool proposedByMe = false,
    DateTime? completedAt,
    VoidCallback? onProposeReschedule,
    VoidCallback? onAcceptReschedule,
    VoidCallback? onRejectReschedule,
    VoidCallback? onDispute,
    Map<String, String> details = const {},
    bool busy = false,
    String address = '',
    String landmark = '',
  }) {
    const fmt = _dateTimeLabel;

    Widget infoRow(IconData icon, String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: AppColors.tint,
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, size: 18, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(label,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary)),
                  Text(value,
                      style: const TextStyle(
                          fontSize: 14.5, fontWeight: FontWeight.w600)),
                ])),
          ]),
        );

    final awaitingWorker = !isCustomer && status == 'awaiting_acceptance';
    final large = usesLargeText(context);
    final agreed = Column(
        crossAxisAlignment:
            large ? CrossAxisAlignment.start : CrossAxisAlignment.end,
        children: [
          if (large) const SizedBox(height: AppSpace.sm),
          const Text('Agreed price',
              style: TextStyle(color: Colors.white, fontSize: 12)),
          Text(pkr(price),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w800)),
        ]);
    return ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        children: [
          // Premium header: service, person, status chip, agreed price.
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryPressed],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(20),
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .18),
                      borderRadius: BorderRadius.circular(14)),
                  child: const Icon(Icons.handyman_outlined,
                      color: Colors.white, size: 24),
                ),
                const SizedBox(width: 13),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(category,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w800)),
                      Text(isCustomer ? workerName : 'Customer booking',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: .85),
                              fontSize: 13.5)),
                      if (large) agreed,
                    ])),
                if (!large) agreed,
              ]),
              const SizedBox(height: 14),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.circle, size: 8, color: AppColors.primary),
                  const SizedBox(width: 7),
                  Flexible(
                      child: Text(statusLabel(status),
                          style: const TextStyle(
                              color: AppColors.primaryPressed,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700))),
                ]),
              ),
              if (awaitingWorker) ...[
                const SizedBox(height: 12),
                Text(
                    'A customer booked you. Accept to confirm the job, '
                    'or decline if you cannot take it.',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: .9),
                        fontSize: 13)),
              ],
            ]),
          ),
          if (BookingProgress.stepOf(status) != null) ...[
            const SizedBox(height: AppSpace.md),
            BookingProgress(status: status),
          ],
          const SizedBox(height: AppSpace.md),
          Card(
              child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Column(children: [
              if (scheduledAt != null)
                infoRow(Icons.calendar_month_outlined, 'Scheduled',
                    fmt(scheduledAt)),
              if (proposedScheduledAt != null)
                infoRow(Icons.schedule_outlined, 'Reschedule proposed',
                    fmt(proposedScheduledAt)),
              if (status == 'completed' && completedAt != null)
                infoRow(Icons.gavel_outlined, 'Dispute window until',
                    fmt(disputeDeadline(completedAt)!)),
              if (scheduledAt == null &&
                  proposedScheduledAt == null &&
                  status != 'completed')
                infoRow(Icons.info_outline, 'Status', statusLabel(status)),
            ]),
          )),
          if (address.isNotEmpty) ...[
            const SizedBox(height: AppSpace.md),
            Card(
                child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(children: [
                Expanded(
                    child: infoRow(
                        Icons.place_outlined,
                        isCustomer ? 'Service address' : 'Customer address',
                        landmark.isEmpty
                            ? address
                            : '$address\nLandmark: $landmark')),
                IconButton(
                  key: const Key('copy-address'),
                  tooltip: 'Copy address',
                  icon: const Icon(Icons.content_copy_outlined),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(
                        text: landmark.isEmpty
                            ? address
                            : '$address (Landmark: $landmark)'));
                    if (mounted) _snack(context, 'Address copied.');
                  },
                ),
              ]),
            )),
          ],
          const SizedBox(height: 18),
          if (awaitingWorker) ...[
            ActionRow(children: [
              PrimaryButton(
                  label: 'Accept booking',
                  loading: busy,
                  onPressed: busy ? null : () => setStatus('booked')),
              ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 54),
                  child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.danger,
                          side: const BorderSide(
                              color: AppColors.danger, width: 1.4),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14))),
                      onPressed: busy
                          ? null
                          : () async {
                              final ok = await showDialog<bool>(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text('Decline this booking?'),
                                  content: const Text(
                                      'The customer will be notified and '
                                      'this booking will close.'),
                                  actions: [
                                    TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context, false),
                                        child: const Text('Keep booking')),
                                    FilledButton(
                                        onPressed: () =>
                                            Navigator.pop(context, true),
                                        child: const Text('Decline booking')),
                                  ],
                                ),
                              );
                              if (ok == true) setStatus('declined');
                            },
                      child: const Text('Decline',
                          style: TextStyle(fontWeight: FontWeight.w700)))),
            ]),
            const SizedBox(height: 10),
          ],
          if (!isCustomer && status == 'booked')
            PrimaryButton(
                label: 'I am on the way',
                loading: busy,
                onPressed: busy ? null : () => setStatus('on_the_way')),
          if (!isCustomer && status == 'on_the_way')
            PrimaryButton(
                label: 'Start job',
                loading: busy,
                onPressed: busy ? null : () => setStatus('in_progress')),
          if (!isCustomer &&
              (status == 'in_progress' || status == 'done_by_worker'))
            PrimaryButton(
                label: 'Mark completed',
                loading: busy,
                onPressed: busy ? null : () => setStatus('completed')),
          if (isCustomer && status == 'completed') ...[
            PrimaryButton(
                label: 'Write a review',
                onPressed: () =>
                    context.push('/booking/${widget.bookingId}/review')),
            if (onDispute != null &&
                disputeWindowOpen(completedAt, DateTime.now())) ...[
              const SizedBox(height: 10),
              OutlineButtonX(
                  label: 'Raise dispute (within 12 hours)',
                  icon: Icons.gavel_outlined,
                  onPressed: onDispute),
            ],
          ],
          if (proposedScheduledAt != null && !proposedByMe) ...[
            const SizedBox(height: 10),
            PrimaryButton(
                label: 'Accept new schedule',
                onPressed: onAcceptReschedule ?? () {}),
            const SizedBox(height: 10),
            OutlineButtonX(
                label: 'Keep original schedule',
                icon: Icons.schedule_outlined,
                onPressed: onRejectReschedule),
          ],
          const SizedBox(height: 10),
          ActionRow(children: [
            if (onChat != null)
              OutlineButtonX(
                  label: 'Chat',
                  icon: Icons.chat_bubble_outline,
                  onPressed: onChat),
            if (onProposeReschedule != null &&
                (status == 'awaiting_acceptance' || status == 'booked') &&
                proposedScheduledAt == null)
              OutlineButtonX(
                  label: 'New schedule',
                  icon: Icons.calendar_month_outlined,
                  onPressed: onProposeReschedule),
          ]),
          if (status == 'awaiting_acceptance' ||
              status == 'booked' ||
              status == 'on_the_way') ...[
            const SizedBox(height: 6),
            TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                onPressed: busy
                    ? null
                    : () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Cancel this booking?'),
                            actions: [
                              TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text('Keep booking')),
                              FilledButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Cancel booking')),
                            ],
                          ),
                        );
                        if (ok == true) setStatus('cancelled');
                      },
                icon: const Icon(Icons.cancel_outlined, size: 18),
                label: const Text('Cancel booking')),
          ],
          if (details.isNotEmpty) ...[
            const SizedBox(height: 14),
            Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Order information',
                            style: TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 15.5)),
                        const SizedBox(height: 6),
                        for (final e in details.entries) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                      width: 128,
                                      child: Text(e.key,
                                          style: const TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 12.5))),
                                  Expanded(
                                      child: Text(e.value,
                                          style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w500))),
                                ]),
                          ),
                          if (e.key != details.keys.last)
                            const Divider(height: 1),
                        ],
                      ]),
                )),
          ],
        ]);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            leading: const AppBackButton(fallback: '/home'),
            title: const Text('Booking')),
        body: !firebaseReady
            ? FriendlyEmpty(
                icon: Icons.cloud_off_outlined,
                title: 'Booking could not be loaded',
                subtitle:
                    'The server is not available right now. Check your connection and try again.',
                actionLabel: 'Retry',
                onAction: () => setState(() => _retry++),
              )
            : StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                key: ValueKey(_retry),
                stream: _db
                    .collection('bookings')
                    .doc(widget.bookingId)
                    .snapshots(),
                builder: (context, snap) {
                  if (snap.hasError) {
                    logLoadError('booking', snap.error!);
                    return FriendlyEmpty(
                      icon: Icons.cloud_off_outlined,
                      title: 'Booking could not be loaded',
                      subtitle:
                          'Check your internet connection and try again.\n${describeLoadError(snap.error!)}',
                      actionLabel: 'Retry',
                      onAction: () => setState(() => _retry++),
                    );
                  }
                  if (!snap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final m = snap.data!.data();
                  if (m == null) {
                    return FriendlyEmpty(
                      icon: Icons.event_busy,
                      title: 'Booking not found',
                      subtitle: 'View your requests.',
                      actionLabel: 'My requests',
                      onAction: () => context.go('/requests'),
                    );
                  }
                  final status = m['status'] as String? ?? 'booked';
                  final isCustomer = m['customerId'] == _uid;
                  final otherUid =
                      (isCustomer ? m['workerId'] : m['customerId']) as String?;
                  _otherUid = otherUid;
                  _category = m['category'] as String? ?? '';
                  _status = status;
                  _isCustomer = isCustomer;
                  DateTime? ts(Object? v) => v is Timestamp ? v.toDate() : null;
                  _scheduledAt = ts(m['scheduledAt']);
                  _completedAt = ts(m['completedAt']);
                  Widget render(Map<String, dynamic>? req) {
                    final addr = bookingAddressVisible(status)
                        ? bookingAddressOf(booking: m, request: req)
                        : (address: '', area: '', landmark: '');
                    return _bookingBody(
                      address: addr.address,
                      landmark: addr.landmark,
                      category: m['category'] as String? ?? 'Booking',
                      workerName: m['workerName'] as String? ?? 'Worker',
                      price: ((m['agreedPrice'] as num?) ?? 0).toInt(),
                      status: status,
                      isCustomer: isCustomer,
                      setStatus: (st) => _setStatus(st),
                      busy: _busy,
                      scheduledAt: _scheduledAt,
                      proposedScheduledAt: ts(m['proposedScheduledAt']),
                      proposedByMe: m['proposedBy'] == _uid,
                      completedAt: _completedAt,
                      details: {
                        'Order ID': widget.bookingId,
                        'Service': '${m['category'] ?? '-'}',
                        'Customer': '${m['customerName'] ?? 'Customer'}',
                        'Professional': '${m['workerName'] ?? 'Worker'}',
                        'Status': statusLabel(status),
                        'Agreed price': pkr(((m['agreedPrice'] as num?) ?? 0)),
                        if (m['commissionPaisa'] != null)
                          'Commission':
                              'Rs. ${(((m['commissionPaisa'] as num) / 100)).toStringAsFixed(2)}',
                        if (m['description'] != null &&
                            '${m['description']}'.isNotEmpty)
                          'Description': '${m['description']}',
                        if (_scheduledAt != null)
                          'Scheduled': _dateTimeLabel(_scheduledAt!),
                        if (ts(m['createdAt']) != null)
                          'Booked on': _dateTimeLabel(ts(m['createdAt'])!),
                        if (_completedAt != null)
                          'Completed': _dateTimeLabel(_completedAt!),
                        if (ts(m['cancelledAt']) != null)
                          'Cancelled': _dateTimeLabel(ts(m['cancelledAt'])!),
                      },
                      onProposeReschedule: _proposeReschedule,
                      onAcceptReschedule: () => _updateBooking({
                        'scheduledAt': m['proposedScheduledAt'],
                        'proposedScheduledAt': null,
                        'proposedBy': null,
                      }, 'Schedule updated.'),
                      onRejectReschedule: () => _updateBooking({
                        'proposedScheduledAt': null,
                        'proposedBy': null,
                      }, 'Original schedule kept.'),
                      onDispute: () async {
                        final ctrl = TextEditingController();
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Raise dispute'),
                            content: TextField(
                                controller: ctrl,
                                decoration:
                                    const InputDecoration(labelText: 'Reason')),
                            actions: [
                              TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text('Cancel')),
                              FilledButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Submit dispute')),
                            ],
                          ),
                        );
                        if (ok == true && validDisputeReason(ctrl.text)) {
                          try {
                            final batch = _db.batch();
                            batch.update(
                                _db
                                    .collection('bookings')
                                    .doc(widget.bookingId),
                                {
                                  'status': 'disputed',
                                  // Freeze: deducted commission stays
                                  // deducted; no wallet move is
                                  // possible from disputed in rules.
                                  'commissionState': 'deducted_frozen',
                                  'disputedAt': FieldValue.serverTimestamp(),
                                  'disputeReason': ctrl.text.trim(),
                                  'statusUpdatedAt':
                                      FieldValue.serverTimestamp(),
                                });
                            batch.set(
                                _db
                                    .collection('disputes')
                                    .doc(disputeDocId(widget.bookingId)),
                                {
                                  'bookingId': widget.bookingId,
                                  'customerId': _uid,
                                  'workerId': m['workerId'],
                                  'reason': ctrl.text.trim(),
                                  'status': 'open',
                                  'commissionState': 'deducted_frozen',
                                  'createdAt': FieldValue.serverTimestamp(),
                                });
                            await batch.commit();
                            await sendNotification(
                              userId: '${m['workerId'] ?? ''}',
                              type: 'booking_update',
                              title: 'Dispute raised on your booking',
                              body: _category,
                              bookingId: widget.bookingId,
                              dedupeEvent: 'disputed',
                            );
                            if (mounted)
                              _snack(context,
                                  'Dispute submitted for admin review.');
                          } catch (e) {
                            logLoadError('dispute', e);
                            if (mounted)
                              _snack(context,
                                  'Could not submit dispute (window may have closed).');
                          }
                        }
                      },
                      // Chat ends when the service completes.
                      onChat:
                          otherUid == null || chatClosedForBookingStatus(status)
                              ? null
                              : () => openChat(context, otherUid,
                                  otherName: m['workerName'] as String? ?? '',
                                  bookingId: widget.bookingId),
                    );
                  }

                  final reqId = m['requestId'] as String? ?? '';
                  if (!bookingAddressVisible(status) || reqId.isEmpty) {
                    return render(null);
                  }
                  // Address was never copied onto the booking; the
                  // assigned worker + customer can read the request.
                  return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                    stream: _db.collection('requests').doc(reqId).snapshots(),
                    builder: (_, rs) => render(rs.data?.data()),
                  );
                },
              ),
      );
}

/// SCR-066/169 Write review after a completed booking.
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, required this.bookingId});
  final String bookingId;
  @override
  State<ReviewScreen> createState() => _ReviewState();
}

class _ReviewState extends State<ReviewScreen> {
  int _rating = 5;
  final _text = TextEditingController();
  bool _busy = false;

  Future<void> _submit() async {
    if (!firebaseReady || _uid == null) {
      _snack(context,
          'Sign in and check your connection, then try again. Nothing was saved.');
      return;
    }
    setState(() => _busy = true);
    try {
      if (!validReview(_rating, _text.text)) throw StateError('invalid review');
      final me = await _db.collection('users').doc(_uid).get();
      final myName = me.data()?['name'] ?? 'Customer';
      // Stage 4: review + booking flag + worker rating aggregate in
      // ONE transaction. The deterministic review id makes a retry
      // after an ambiguous failure safe: if the review already
      // exists the transaction is a no-op success, so the aggregate
      // can never be counted twice for one booking. Rules bind the
      // worker aggregate delta to this exact review document
      // (lastReviewId + getAfter), so no client can inflate ratings.
      String? reviewedWorkerId;
      await _db.runTransaction((tx) async {
        final bookingRef = _db.collection('bookings').doc(widget.bookingId);
        final reviewRef =
            _db.collection('reviews').doc(reviewDocId(widget.bookingId));
        final booking = await tx.get(bookingRef);
        if (!booking.exists) throw StateError('booking not found');
        final b = booking.data() ?? {};
        final existing = await tx.get(reviewRef);
        reviewedWorkerId = '${b['workerId'] ?? ''}';
        if (existing.exists) return; // already counted exactly once
        if (!reviewEligible(
            status: '${b['status']}',
            isCustomer: b['customerId'] == _uid,
            alreadyReviewed: b['reviewed'] == true)) {
          throw StateError('not eligible');
        }
        final workerRef = _db.collection('workers').doc('${b['workerId']}');
        final worker = await tx.get(workerRef);
        final w = worker.data() ?? {};
        final agg = nextRatingAggregate(
          ratingAvg: w['ratingAvg'] as num?,
          reviewCount: w['reviewCount'] as num?,
          ratingSum: w['ratingSum'] as num?,
          rating: _rating,
        );
        tx.set(reviewRef, {
          'bookingId': widget.bookingId,
          'workerId': b['workerId'],
          'customerId': _uid,
          'customerName': myName,
          'rating': _rating,
          'text': _text.text.trim(),
          'hidden': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
        tx.update(bookingRef, {'reviewed': true});
        tx.update(workerRef, {
          'ratingAvg': agg.ratingAvg,
          'reviewCount': agg.reviewCount,
          'ratingSum': agg.ratingSum,
          'lastReviewId': reviewDocId(widget.bookingId),
          'lastReviewBookingId': widget.bookingId,
        });
      });
      await sendNotification(
        userId: reviewedWorkerId ?? '',
        type: 'booking_update',
        title: 'You received a $_rating-star review',
        body: _text.text.trim(),
        bookingId: widget.bookingId,
        dedupeEvent: 'review',
      );
      if (mounted) {
        _snack(context, 'Thank you for your review.');
        context.go('/requests');
      }
    } catch (e) {
      logLoadError('review', e);
      if (mounted) {
        _snack(context, 'Could not save the review. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            leading: const AppBackButton(fallback: '/home'),
            title: const Text('Rate your worker')),
        body: ListView(
          padding: const EdgeInsets.all(AppSpace.lg),
          children: [
            const SizedBox(height: AppSpace.sm),
            const Text('How was the work?',
                textAlign: TextAlign.center, style: AppType.title),
            const SizedBox(height: AppSpace.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    iconSize: 36,
                    tooltip: '$i ${i == 1 ? 'star' : 'stars'}',
                    isSelected: i == _rating,
                    onPressed: () => setState(() => _rating = i),
                    icon: Icon(i <= _rating ? Icons.star : Icons.star_border,
                        color: AppColors.accent),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _text,
              maxLines: 4,
              maxLength: 500,
              decoration: const InputDecoration(
                  hintText: 'Write a few words about the work (optional)'),
            ),
          ],
        ),
        bottomNavigationBar: BottomBarButton(
            child: PrimaryButton(
                label: 'Submit review', loading: _busy, onPressed: _submit)),
      );
}

/// Notification / announcement detail: title + full content.
/// Opened by a single push from the notifications list (or banner
/// / push deep link), so one Back returns to Notifications and a
/// second Back exits it — no duplicate pages in the stack.
class NotificationDetailScreen extends StatelessWidget {
  const NotificationDetailScreen({super.key, this.announcementId, this.extra});
  final String? announcementId;

  /// Notification fields passed from the list/banner tap
  /// (title/body/type/createdAtMillis/workerMode).
  final Map<String, dynamic>? extra;

  @override
  Widget build(BuildContext context) {
    final workerMode = extra?['workerMode'] == true;
    final title = extra?['title'] as String?;
    if (title != null && title.isNotEmpty) {
      return _page(context, workerMode, extra!);
    }
    // Deep link without content (banner/push): load my own
    // notification for this announcement.
    final me = _uid;
    if (me == null || announcementId == null || announcementId == 'detail') {
      return _page(context, workerMode, const {
        'title': 'Announcement',
        'body': 'This announcement is no longer available.',
        'type': 'announcement',
      });
    }
    return FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
      future: _db
          .collection('notifications')
          .where('userId', isEqualTo: me)
          .where('announcementId', isEqualTo: announcementId)
          .limit(1)
          .get(),
      builder: (context, snap) {
        if (!snap.hasData && !snap.hasError) {
          return Scaffold(
              appBar: AppBar(
                  leading: AppBackButton(
                      fallback: workerMode
                          ? '/worker/notifications'
                          : '/notifications'),
                  title: const Text('Announcement')),
              body: const Center(child: CircularProgressIndicator()));
        }
        final doc = (snap.data?.docs.isNotEmpty ?? false)
            ? snap.data!.docs.first.data()
            : null;
        return _page(
            context,
            workerMode,
            doc ??
                const {
                  'title': 'Announcement',
                  'body': 'This announcement is no longer available.',
                  'type': 'announcement',
                });
      },
    );
  }

  Widget _page(BuildContext context, bool workerMode, Map<String, dynamic> n) {
    final isAnnouncement = n['type'] == 'announcement';
    final millis = n['createdAtMillis'] is int
        ? n['createdAtMillis'] as int
        : n['createdAt'] is Timestamp
            ? (n['createdAt'] as Timestamp).millisecondsSinceEpoch
            : null;
    return Scaffold(
      appBar: AppBar(
          leading: AppBackButton(
              fallback:
                  workerMode ? '/worker/notifications' : '/notifications'),
          title: Text(isAnnouncement ? 'Announcement' : 'Notification')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Icon(
            isAnnouncement
                ? Icons.campaign_outlined
                : Icons.notifications_outlined,
            size: 40,
            color: AppColors.primary),
        const SizedBox(height: 16),
        Text(n['title'] as String? ?? 'Notification',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        if (millis != null) ...[
          const SizedBox(height: 6),
          Text(_dateTimeLabel(DateTime.fromMillisecondsSinceEpoch(millis)),
              style: const TextStyle(color: AppColors.textSecondary)),
        ],
        const SizedBox(height: 16),
        SelectableText(n['body'] as String? ?? '',
            style: const TextStyle(fontSize: 16, height: 1.5)),
      ]),
    );
  }
}

/// SCR-088 Notification centre.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, this.workerMode = false});

  /// True when mounted under `/worker/notifications`: back
  /// fallback returns to Worker Home, never Customer Home.
  final bool workerMode;
  @override
  State<NotificationsScreen> createState() => _NotificationsState();
}

class _NotificationsState extends State<NotificationsScreen> {
  int _retry = 0;
  int _limit = 50;

  @override
  Widget build(BuildContext context) {
    final me = _uid;
    return Scaffold(
      appBar: AppBar(
          leading:
              AppBackButton(fallback: widget.workerMode ? '/worker' : '/home'),
          title: const Text('Notifications'),
          actions: [
            if (me != null)
              TextButton(
                onPressed: () async {
                  try {
                    final snap = await _db
                        .collection('notifications')
                        .where('userId', isEqualTo: me)
                        .where('read', isEqualTo: false)
                        .limit(400)
                        .get();
                    final batch = _db.batch();
                    for (final d in snap.docs) {
                      batch.update(d.reference, {
                        'read': true,
                        'readAt': FieldValue.serverTimestamp(),
                      });
                    }
                    await batch.commit();
                  } catch (e) {
                    logLoadError('mark all notifications read', e);
                    if (context.mounted) {
                      _snack(context,
                          'Could not mark notifications as read. Check your connection and try again.');
                    }
                  }
                },
                child: const Text('Mark all read'),
              ),
          ]),
      body: me == null
          ? FriendlyEmpty(
              icon: Icons.notifications_none,
              title: 'Sign in for notifications',
              subtitle: 'Sign in to see notifications.',
              actionLabel: 'Login',
              onAction: () => context.go('/login'),
            )
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              key: ValueKey(_retry),
              stream: _db
                  .collection('notifications')
                  .where('userId', isEqualTo: me)
                  .orderBy('createdAt', descending: true)
                  .limit(_limit)
                  .snapshots(),
              builder: (context, snap) {
                if (snap.hasError) {
                  logLoadError('notifications', snap.error!);
                  return FriendlyEmpty(
                    icon: Icons.cloud_off_outlined,
                    title: 'Notifications could not be loaded',
                    subtitle:
                        'Check your internet connection and try again.\n${describeLoadError(snap.error!)}',
                    actionLabel: 'Retry',
                    onAction: () => setState(() => _retry++),
                  );
                }
                if (!snap.hasData) return const SkeletonList(count: 5);
                final prefs = {
                  'notifyOffers': LocalProfile.instance.notifyOffers,
                  'notifyChat': LocalProfile.instance.notifyChat,
                  'notifyBookings': LocalProfile.instance.notifyBookings,
                };
                final docs = [...snap.data!.docs]
                    .where((d) => notificationAllowed(
                        prefs, d.data()['type'] as String? ?? ''))
                    .toList()
                  ..sort((a, b) {
                    DateTime at(Map<String, dynamic> m) =>
                        m['createdAt'] is Timestamp
                            ? (m['createdAt'] as Timestamp).toDate()
                            : DateTime.fromMillisecondsSinceEpoch(0);
                    return at(b.data()).compareTo(at(a.data()));
                  });
                if (docs.isEmpty) {
                  return const FriendlyEmpty(
                    icon: Icons.notifications_none,
                    title: 'No notifications yet',
                    subtitle:
                        'News about new offers and bookings will appear here.',
                  );
                }
                return HunarPullToRefresh(
                    onRefresh: () async {
                      if (mounted) setState(() {});
                    },
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      itemCount: docs.length +
                          (snap.data!.docs.length >= _limit ? 1 : 0),
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        if (i >= docs.length) {
                          return TextButton(
                            onPressed: () => setState(() => _limit += 50),
                            child: const Text('Load more'),
                          );
                        }
                        final n = docs[i].data();
                        final unread = n['read'] != true;
                        return Card(
                          child: ListTile(
                            onTap: () {
                              // Single tap, single push: subject
                              // screen, or detail page (title + full
                              // content) for announcements and types
                              // without a subject screen. Never push
                              // a duplicate Notifications page, so
                              // Back works once per page.
                              final route = notificationDeepLink(n);
                              if (route != '/notifications' &&
                                  route != '/worker/notifications') {
                                context.push(route,
                                    extra: notificationOpensDetail(n)
                                        ? {
                                            'title': n['title'],
                                            'body': n['body'],
                                            'type': n['type'],
                                            'workerMode': widget.workerMode,
                                            'createdAtMillis': n['createdAt']
                                                    is Timestamp
                                                ? (n['createdAt'] as Timestamp)
                                                    .millisecondsSinceEpoch
                                                : null,
                                          }
                                        : null);
                              }
                              if (unread) {
                                docs[i].reference.update({
                                  'read': true,
                                  'readAt': FieldValue.serverTimestamp(),
                                }).catchError((Object e) {
                                  logLoadError('mark notification read', e);
                                });
                              }
                            },
                            leading: Icon(
                                switch (n['type']) {
                                  'new_offer' ||
                                  'offer_countered' ||
                                  'offer_accepted' =>
                                    Icons.handshake_outlined,
                                  'new_request' => Icons.inbox_outlined,
                                  'booking_update' =>
                                    Icons.event_available_outlined,
                                  'chat_message' => Icons.chat_bubble_outline,
                                  'wallet_update' =>
                                    Icons.account_balance_wallet_outlined,
                                  'announcement' => Icons.campaign_outlined,
                                  'dispute_update' => Icons.gavel_outlined,
                                  'support_update' =>
                                    Icons.support_agent_outlined,
                                  _ => Icons.notifications_outlined,
                                },
                                color: unread
                                    ? AppColors.primary
                                    : AppColors.textSecondary),
                            title: Text(n['title'] as String? ?? 'Notification',
                                style: TextStyle(
                                    fontWeight: unread
                                        ? FontWeight.w800
                                        : FontWeight.w600)),
                            subtitle: Text(n['body'] as String? ?? ''),
                            trailing: unread
                                ? const Icon(Icons.circle,
                                    size: 10,
                                    color: AppColors.primary,
                                    semanticLabel: 'Unread')
                                : null,
                          ),
                        );
                      },
                    ));
              },
            ),
    );
  }
}

/// SCR-021 All categories.
class AllCategoriesScreen extends ConsumerWidget {
  const AllCategoriesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);
    final icons = ref.watch(categoryIconsProvider).valueOrNull ?? const {};
    return Scaffold(
      appBar: AppBar(
          leading: const AppBackButton(fallback: '/home'),
          title: const Text('All services')),
      body: categories.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => LoadErrorState(
            title: 'Services could not be loaded',
            errorLabel: describeLoadError(e),
            onRetry: () => ref.invalidate(categoriesProvider)),
        data: (live) => live.isEmpty
            ? const FriendlyEmpty(
                icon: Icons.handyman_outlined,
                title: 'No services yet',
                subtitle: 'No service categories have been configured yet.')
            : GridView.extent(
                maxCrossAxisExtent: 150,
                padding: AppSpace.page,
                mainAxisSpacing: AppSpace.md,
                crossAxisSpacing: AppSpace.md,
                childAspectRatio:
                    MediaQuery.textScalerOf(context).scale(1) > 1.3 ? .7 : .92,
                children: [
                  for (final name in live)
                    Semantics(
                      button: true,
                      child: Card(
                        child: InkWell(
                          onTap: () {
                            ref.read(selectedCategoryProvider.notifier).state =
                                name;
                            context.push('/search');
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpace.sm),
                            child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                      categoryIconFor(
                                          name, icons[name.toLowerCase()]),
                                      size: 32,
                                      color: AppColors.primary),
                                  const SizedBox(height: AppSpace.sm),
                                  Flexible(
                                    child: Text(name,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600)),
                                  ),
                                ]),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
