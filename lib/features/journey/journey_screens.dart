import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/data/bidding_logic.dart';
import '../../core/data/booking_logic.dart';
import '../../core/data/dispute_logic.dart';
import '../../core/data/journey_logic.dart' show bookingDocShape, statusLabel;
import '../../core/data/notification_logic.dart';
import '../../core/data/notifications.dart';
import '../profile/local_profile.dart';
import '../../core/data/wallet_logic.dart';
import '../../core/data/providers.dart';
import '../../core/demo/demo_store.dart';
import '../../core/models/models.dart';
import '../../core/profile_photo.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/widgets.dart';
import '../chat/chat_screens.dart' show openChat;
import '../profile/profile_extras.dart' show FavouriteButton;

export '../chat/chat_screens.dart'
    show ChatInboxScreen, ChatRoomScreen, openChat;

FirebaseFirestore get _db => FirebaseFirestore.instance;
String? get _uid =>
    firebaseReady ? FirebaseAuth.instance.currentUser?.uid : null;

void _snack(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

Widget _workerHeader({
  required String name,
  required String service,
  required String area,
  required double rating,
  required int reviews,
  required bool available,
  required bool verified,
  bool isDemo = false,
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
          if (isDemo)
            const Padding(
                padding: EdgeInsets.only(left: 6), child: DemoBadge()),
        ]),
        Text('$service • $area',
            style: const TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: 4),
        Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
          const Icon(Icons.star, size: 16, color: AppColors.accent),
          const SizedBox(width: 3),
          Text(rating.toStringAsFixed(1),
              style: const TextStyle(fontWeight: FontWeight.w700)),
          Text('  ($reviews reviews)',
              style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(width: 8),
          Text(available ? 'Available now' : 'Busy',
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color:
                      available ? AppColors.primary : AppColors.textSecondary)),
        ]),
      ])),
    ]);

/// SCR-037/038/039/040 Worker profile, portfolio, reviews, services.
class WorkerProfileScreen extends ConsumerWidget {
  const WorkerProfileScreen({super.key, required this.workerId});
  final String workerId;

  Widget _demoProfile(BuildContext context, WidgetRef ref, Worker w,
          {VoidCallback? onRetry}) =>
      Scaffold(
        appBar: AppBar(
            leading: const AppBackButton(fallback: '/home'),
            title: const Text('Worker profile'),
            actions: [FavouriteButton(workerId: w.id)]),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          DemoBanner(onRetry: onRetry),
          const SizedBox(height: 12),
          _workerHeader(
              name: w.name,
              service: w.service,
              area: w.areaLabel,
              rating: w.rating,
              reviews: w.reviewCount,
              available: w.available,
              verified: w.verified,
              isDemo: true,
              photoData: w.photoData,
              photoUrl: w.photoUrl),
          const SizedBox(height: 16),
          Card(
              child: ListTile(
            title: const Text('Base fee'),
            trailing: Text(pkr(w.baseFee),
                style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary)),
            subtitle: Text(
                'Covers up to ${w.radiusKm.round()} km from ${w.areaLabel}'),
          )),
          const SizedBox(height: 14),
          const Text('About',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 4),
          Text('${w.name} provides ${w.service} services in ${w.areaLabel}. '
              'This is a demo profile; the real profile will appear after server setup.'),
          const SizedBox(height: 14),
          const Row(children: [
            Text('Portfolio · Work photos',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            SizedBox(width: 8),
            DemoBadge(),
          ]),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: [
              for (final icon in [
                Icons.build_outlined,
                Icons.home_repair_service_outlined,
                Icons.handyman_outlined
              ])
                Container(
                  decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(14)),
                  child: Icon(icon, size: 34, color: AppColors.primary),
                ),
            ],
          ),
          const SizedBox(height: 14),
          const Row(children: [
            Text('Reviews',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            SizedBox(width: 8),
            DemoBadge(),
          ]),
          const SizedBox(height: 6),
          for (final r in demoReviews)
            Card(
                child: ListTile(
              leading: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.star, size: 15, color: AppColors.accent),
                Text(' ${r.$2}'),
              ]),
              title: Text(r.$1),
              subtitle: Text(r.$3),
            )),
          const SizedBox(height: 80),
        ]),
        bottomNavigationBar:
            _profileActions(context, ref, w.id, w.name, service: w.service),
      );

  Widget _profileActions(
          BuildContext context, WidgetRef ref, String id, String name,
          {String? service}) =>
      BottomBarButton(
        child: Row(children: [
          Expanded(
              child: OutlineButtonX(
                  label: 'Chat',
                  icon: Icons.chat_bubble_outline,
                  onPressed: () => openChat(context, id, otherName: name))),
          const SizedBox(width: 10),
          Expanded(
              flex: 2,
              child: PrimaryButton(
                  label: 'Request this worker',
                  onPressed: () {
                    if (service != null) {
                      ref.read(selectedCategoryProvider.notifier).state =
                          service;
                    }
                    ref.read(requestDraftProvider.notifier).state = ref
                        .read(requestDraftProvider)
                        .copyWith(targetWorkerId: id, category: service);
                    context.push('/request/new');
                  })),
        ]),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (isDemoId(workerId) || !firebaseReady) {
      return _demoProfile(
          context, ref, demoWorkerById(workerId) ?? demoWorkers.first);
    }
    return Scaffold(
      appBar: AppBar(
          leading: const AppBackButton(fallback: '/home'),
          title: const Text('Worker profile')),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _db.collection('workers').doc(workerId).snapshots(),
        builder: (context, snap) {
          if (snap.hasError) {
            logLoadError('worker profile', snap.error!);
            return FriendlyEmpty(
              icon: Icons.cloud_off_outlined,
              title: 'Could not load profile',
              subtitle:
                  'Check your internet connection or the server setup and try again.'
                  '\nCode: ${snap.error}',
              actionLabel: 'Try again',
              onAction: () =>
                  context.pushReplacement('/worker-profile/$workerId'),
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
              const Text('Services and prices',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              for (final s in services)
                if (s is Map)
                  ListTile(
                    dense: true,
                    title: Text('${s['name'] ?? ''}'),
                    trailing: Text(pkr((s['price'] as num?) ?? 0)),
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
              stream: _db
                  .collection('reviews')
                  .where('workerId', isEqualTo: workerId)
                  // Admin-hidden reviews are excluded by rules; the
                  // query must prove it only asks for visible ones.
                  .where('hidden', isEqualTo: false)
                  .limit(20)
                  .snapshots(),
              builder: (context, rs) {
                if (rs.hasError) logLoadError('reviews', rs.error!);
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
                            size: 15, color: AppColors.accent),
                        Text(' ${d.data()['rating'] ?? ''}'),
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

/// Bottom actions for a real worker profile, with the worker's real
/// name/trade from Firestore (v5.1.5 — was empty name + stale category).
class _RealProfileActions extends ConsumerWidget {
  const _RealProfileActions({required this.workerId});
  final String workerId;
  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _db.collection('workers').doc(workerId).snapshots(),
        builder: (context, snap) {
          final m = snap.data?.data();
          final name = (m?['displayName'] as String?) ?? 'Worker';
          final service = m?['mainTrade'] as String?;
          return BottomBarButton(
            child: Row(children: [
              FavouriteButton(workerId: workerId),
              Expanded(
                  child: OutlineButtonX(
                      label: 'Chat',
                      icon: Icons.chat_bubble_outline,
                      onPressed: () =>
                          openChat(context, workerId, otherName: name))),
              const SizedBox(width: 10),
              Expanded(
                  flex: 2,
                  child: PrimaryButton(
                      label: 'Request this worker',
                      onPressed: () {
                        if (service != null && service.isNotEmpty) {
                          ref.read(selectedCategoryProvider.notifier).state =
                              service;
                        }
                        ref.read(requestDraftProvider.notifier).state = ref
                            .read(requestDraftProvider)
                            .copyWith(
                                targetWorkerId: workerId, category: service);
                        context.push('/request/new');
                      })),
            ]),
          );
        },
      );
}

Widget _offerCard({
  required String workerName,
  required int price,
  String? message,
  int? etaMinutes,
  required String status,
  int? counterPrice,
  bool isDemo = false,
  VoidCallback? onAccept,
  VoidCallback? onCounter,
  VoidCallback? onChat,
  VoidCallback? onDecline,
}) =>
    Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Expanded(
                child: Row(children: [
              Flexible(
                  child: Text(workerName,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 16))),
              if (isDemo)
                const Padding(
                    padding: EdgeInsets.only(left: 6), child: DemoBadge()),
            ])),
            Text(pkr(price),
                style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                    color: AppColors.primary)),
          ]),
          if (message != null && message.isNotEmpty)
            Padding(
                padding: const EdgeInsets.only(top: 4), child: Text(message)),
          if (etaMinutes != null)
            Text('Can arrive in about $etaMinutes minutes',
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12.5)),
          if (status == 'countered' && counterPrice != null)
            Text('Your counter-offer: ${pkr(counterPrice)}',
                style: const TextStyle(
                    color: AppColors.warning, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          if (status == 'pending' || status == 'countered') ...[
            Row(children: [
              if (onChat != null) ...[
                IconButton.outlined(
                    onPressed: onChat,
                    icon: const Icon(Icons.chat_bubble_outline)),
                const SizedBox(width: 8),
              ],
              Expanded(
                  child: OutlinedButton(
                      onPressed: onCounter, child: const Text('Counter'))),
              const SizedBox(width: 10),
              Expanded(
                  child: FilledButton(
                      onPressed: onAccept, child: const Text('Accept'))),
            ]),
            if (onDecline != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                    onPressed: onDecline,
                    style:
                        TextButton.styleFrom(foregroundColor: AppColors.danger),
                    child: const Text('Decline offer')),
              ),
          ] else
            Text('Status: ${statusLabel(status)}',
                style: const TextStyle(color: AppColors.textSecondary)),
        ]),
      ),
    );

Future<int?> _counterDialog(BuildContext context) async {
  final ctrl = TextEditingController();
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Counter-offer'),
      content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
              labelText: 'Your price (Rs.)', prefixText: 'Rs. ')),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel')),
        FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Send')),
      ],
    ),
  );
  final price = int.tryParse(ctrl.text.trim());
  return (ok == true && price != null && price > 0) ? price : null;
}

/// SCR-054/056 Offers on one of my requests; accept creates the booking.
/// v5.1.1: backend error -> labelled demo offers (accept/counter work
/// on-phone); empty -> friendly state with demo preview option.
class OffersScreen extends StatefulWidget {
  const OffersScreen({super.key, required this.requestId});
  final String requestId;
  @override
  State<OffersScreen> createState() => _OffersState();
}

class _OffersState extends State<OffersScreen> {
  bool _showDemo = false;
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
          .get();
      await _db.runTransaction((tx) async {
        final reqRef = _db.collection('requests').doc(widget.requestId);
        final reqSnap = await tx.get(reqRef);
        final req = reqSnap.data() ?? {};
        final exp = req['expiresAt'];
        final reqMap = {
          ...req,
          if (exp is Timestamp) 'expiresAt': exp.toDate()
        };
        if (req['customerId'] != _uid || !biddingOpen(reqMap, DateTime.now())) {
          throw StateError('Request is no longer open for selection.');
        }
        final snaps = <String, Map<String, dynamic>>{};
        for (final d in all.docs) {
          snaps[d.id] = (await tx.get(d.reference)).data() ?? {};
        }
        final plan = winnerSelectionPlan(
          offers: [
            for (final e in snaps.entries) (id: e.key, data: e.value)
          ],
          winnerOfferId: offer.id,
        );
        final winner = snaps[offer.id]!;
        tx.set(
            bookingRef,
            bookingDocShape(
              requestId: widget.requestId,
              customerId: _uid!,
              workerId: winner['workerId'] as String? ?? '',
              workerName: winner['workerName'] as String? ?? '',
              category: winner['category'] as String? ?? '',
              agreedPrice: agreedBidPrice(winner),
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
        title: 'Your offer was accepted',
        body: '${o['category'] ?? ''} • ${pkr(agreedBidPrice(o))}',
        requestId: widget.requestId,
        bookingId: bookingRef.id,
      );
      if (mounted) context.go('/booking/${bookingRef.id}');
    } catch (e) {
      logLoadError('accept offer', e);
      if (mounted) {
        setState(() => _accepted = false);
        _snack(context,
            'Could not accept this offer — it may have expired or already been decided. Refresh and try again.');
      }
    }
  }

  Widget _demoOffers({VoidCallback? onRetry}) => ListenableBuilder(
        listenable: DemoStore.instance,
        builder: (context, _) {
          // Pending-only: accepted/declined demo offers never return.
          final pending = DemoStore.instance.pendingOffers(
              category: DemoStore.instance
                  .requests()
                  .where((r) => r.id == widget.requestId)
                  .firstOrNull
                  ?.category);
          return ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              DemoBanner(onRetry: onRetry),
              const SizedBox(height: 8),
              if (pending.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                      'No pending offers. Accepted and declined offers do not come back.',
                      textAlign: TextAlign.center),
                ),
              for (final o in pending)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: _offerCard(
                    workerName: o.workerName,
                    price: o.price,
                    message: o.message,
                    etaMinutes: o.etaMinutes,
                    status: o.status,
                    counterPrice: o.counterPrice,
                    isDemo: true,
                    onChat: () =>
                        openChat(context, o.workerId, otherName: o.workerName),
                    onCounter: () async {
                      final price = await _counterDialog(context);
                      if (price != null) {
                        DemoStore.instance.counterOffer(o, price);
                        if (context.mounted) {
                          _snack(context, 'Demo counter-offer sent.');
                        }
                      }
                    },
                    onAccept: () {
                      final booking = DemoStore.instance.acceptOffer(o);
                      context.go('/booking/${booking.id}');
                    },
                    onDecline: () {
                      DemoStore.instance.declineOffer(o);
                      _snack(context, 'Demo offer declined.');
                    },
                  ),
                ),
            ],
          );
        },
      );

  Widget _realOffers() => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        key: ValueKey(_retry),
        stream: _db
            .collection('offers')
            .where('requestId', isEqualTo: widget.requestId)
            .snapshots(),
        builder: (context, snap) {
          if (snap.hasError) {
            logLoadError('offers', snap.error!);
            return _demoOffers(onRetry: () => setState(() => _retry++));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          // Pending-only: accepted/declined/withdrawn offers are gone
          // for good, and once one offer is accepted the rest of the
          // list disappears with it (v5.1.7).
          final docs = _accepted
              ? <QueryDocumentSnapshot<Map<String, dynamic>>>[]
              : (snap.data!.docs
                  .where((d) => const {'pending', 'countered'}
                      .contains(d.data()['status'] ?? 'pending'))
                  .toList()
                ..sort((a, b) => ((a.data()['price'] as num?) ?? 0)
                    .compareTo((b.data()['price'] as num?) ?? 0)));
          if (docs.isEmpty && snap.data!.docs.isNotEmpty) {
            // Offers existed but every one is decided (accepted /
            // declined): show the empty state, never resurrect them
            // and never fall back to demo offers here.
            return const FriendlyEmpty(
              icon: Icons.handshake_outlined,
              title: 'No pending offers',
              subtitle:
                  'Accepted and declined offers do not come back. Your booking is in My requests.',
            );
          }
          if (docs.isEmpty) {
            // No real offers yet: say so plainly. Demo offers are an
            // explicit opt-in, never mixed into the real list, so a
            // live request is never mistaken for demo data (v5.1.8).
            return FriendlyEmpty(
              icon: Icons.handshake_outlined,
              title: 'No offers yet',
              subtitle:
                  'Workers near you were notified. Offers will appear here live as soon as they arrive.',
              demoLabel: 'View demo offers',
              onDemo: () => setState(() => _showDemo = true),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length + (snap.data!.docs.length >= _limit ? 1 : 0),
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final d = docs[i];
              final o = d.data();
              return _offerCard(
                workerName: o['workerName'] as String? ?? 'Worker',
                price: ((o['price'] as num?) ?? 0).toInt(),
                message: o['message'] as String?,
                etaMinutes: (o['etaMinutes'] as num?)?.toInt(),
                status: o['status'] as String? ?? 'pending',
                counterPrice: (o['counterPrice'] as num?)?.toInt(),
                onChat: () => openChat(context, o['workerId'] as String? ?? '',
                    otherName: o['workerName'] as String? ?? '',
                    requestId: widget.requestId),
                onCounter: () async {
                  final price = await _counterDialog(context);
                  if (price == null) return;
                  try {
                    await d.reference
                        .update({'counterPrice': price, 'status': 'countered'});
                    await sendNotification(
                      userId: o['workerId'] as String? ?? '',
                      type: 'offer_countered',
                      title: 'Customer sent a counter-offer',
                      body: '${o['category'] ?? ''} • ${pkr(price)}',
                      requestId: widget.requestId,
                    );
                    if (context.mounted) _snack(context, 'Counter-offer sent.');
                  } catch (e) {
                    logLoadError('counter offer', e);
                    if (context.mounted) {
                      _snack(context, 'Could not send the counter-offer.');
                    }
                  }
                },
                onAccept: () => _acceptReal(d),
                onDecline: () async {
                  try {
                    await d.reference.update({'status': 'declined'});
                    if (context.mounted) _snack(context, 'Offer declined.');
                  } catch (e) {
                    logLoadError('decline offer', e);
                    if (context.mounted) {
                      _snack(context, 'Could not decline this offer.');
                    }
                  }
                },
              );
            },
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    if (isDemoId(widget.requestId) || _showDemo || !firebaseReady) {
      return Scaffold(
          appBar: AppBar(
              leading: const AppBackButton(fallback: '/home'),
              title: const Text('Offers')),
          body: _demoOffers(
              onRetry: _showDemo
                  ? () => setState(() {
                        _showDemo = false;
                        _retry++;
                      })
                  : null));
    }
    return Scaffold(
        appBar: AppBar(
            leading: const AppBackButton(fallback: '/home'),
            title: const Text('Offers')),
        body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: _db.collection('requests').doc(widget.requestId).snapshots(),
          builder: (context, reqSnap) {
            // Once the request is booked/cancelled/finished, its offers
            // are decided as a whole: never show the remaining pending
            // offers again on reopen (v5.1.7). Firestore rules do not
            // let the customer mark other workers' offers declined, so
            // the request status is the persisted decision here.
            final reqStatus = reqSnap.data?.data()?['status'] as String?;
            if (const {'booked', 'cancelled', 'completed', 'expired'}
                .contains(reqStatus)) {
              return const FriendlyEmpty(
                icon: Icons.handshake_outlined,
                title: 'No pending offers',
                subtitle:
                    'This request is already decided. Accepted and declined offers do not come back.',
              );
            }
            return _realOffers();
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
    _busy = true;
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
        } else if (status == 'completed' && commission > 0) {
          final w = await tx.get(walletRef);
          balances = WalletBalances.from(w.data()).deduct(commission);
          ledgerType = 'commission_deduction';
        } else if ((status == 'cancelled' || status == 'declined') &&
            commission > 0 &&
            b['commissionState'] == 'reserved') {
          final w = await tx.get(walletRef);
          balances = WalletBalances.from(w.data()).release(commission);
          ledgerType = 'commission_release';
        }
        if (balances != null && ledgerType != null) {
          tx.set(walletRef, {
            'workerId': workerId,
            'availablePaisa': balances.availablePaisa,
            'reservedPaisa': balances.reservedPaisa,
            'currency': 'PKR',
            'updatedAt': FieldValue.serverTimestamp(),
          });
          tx.set(
              _db.collection('walletTransactions')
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
          if (status == 'completed') {
            tx.set(
                _db.collection('walletTransactions')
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
          if (status == 'declined')
            'declinedAt': FieldValue.serverTimestamp(),
          if (status == 'cancelled')
            'cancelledAt': FieldValue.serverTimestamp(),
          if (status == 'completed')
            'completedAt': FieldValue.serverTimestamp(),
          if (status == 'disputed')
            'disputedAt': FieldValue.serverTimestamp(),
          if (status == 'booked') 'commissionPaisa': commission,
          if (status == 'booked') 'commissionBps': bps,
          if (ledgerType == 'commission_reserve')
            'commissionState': 'reserved',
          if (ledgerType == 'commission_deduction')
            'commissionState': 'deducted',
          if (ledgerType == 'commission_release')
            'commissionState': 'released',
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
        _snack(context, e.toString().contains('insufficient') ? 'Insufficient wallet balance to reserve commission. Top up your wallet first.' : 'Could not update the booking.\nCode: $e');
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> _updateBooking(Map<String, dynamic> fields,
      String message) async {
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
        status: _status,
        current: _scheduledAt,
        proposed: proposed,
        now: now)) {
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
    required bool isDemo,
    required void Function(String) setStatus,
    VoidCallback? onChat,
    VoidCallback? onRetry,
    DateTime? scheduledAt,
    DateTime? proposedScheduledAt,
    bool proposedByMe = false,
    DateTime? completedAt,
    VoidCallback? onProposeReschedule,
    VoidCallback? onAcceptReschedule,
    VoidCallback? onRejectReschedule,
    VoidCallback? onDispute,
  }) =>
      ListView(padding: const EdgeInsets.only(bottom: 16), children: [
        if (isDemo) DemoBanner(onRetry: onRetry),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(children: [
            Card(
                child: ListTile(
              title: Row(children: [
                Flexible(
                    child: Text(category,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 17))),
                if (isDemo)
                  const Padding(
                      padding: EdgeInsets.only(left: 6), child: DemoBadge()),
              ]),
              subtitle: Text(
                  '${isCustomer ? workerName : 'Customer'} • Status: ${statusLabel(status)}'
                  '${scheduledAt == null ? '' : '\nScheduled: ${scheduledAt.toLocal()}'}'
                  '${proposedScheduledAt == null ? '' : '\nReschedule proposed: ${proposedScheduledAt.toLocal()}'}'
                  '${status == 'completed' && completedAt != null ? '\nDispute window until: ${disputeDeadline(completedAt)!.toLocal()}' : ''}'),
              trailing: Text(pkr(price),
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                      color: AppColors.primary)),
            )),
            const SizedBox(height: 14),
            if (onChat != null)
              OutlineButtonX(
                  label: 'Chat',
                  icon: Icons.chat_bubble_outline,
                  onPressed: onChat),
            const SizedBox(height: 10),
            if (!isCustomer && status == 'awaiting_acceptance') ...[
              PrimaryButton(
                  label: 'Accept booking',
                  onPressed: () => setStatus('booked')),
              const SizedBox(height: 8),
              OutlinedButton(
                  onPressed: () => setStatus('declined'),
                  child: const Text('Decline booking')),
              const SizedBox(height: 8),
            ],
            if (!isCustomer && status == 'booked')
              PrimaryButton(
                  label: 'I am on the way',
                  onPressed: () => setStatus('on_the_way')),
            if (!isCustomer && status == 'on_the_way')
              PrimaryButton(
                  label: 'Start job',
                  onPressed: () => setStatus('in_progress')),
            if (!isCustomer &&
                (status == 'in_progress' || status == 'done_by_worker'))
              PrimaryButton(
                  label: 'Mark completed',
                  onPressed: () => setStatus('completed')),
            if (isCustomer && status == 'completed') ...[
              PrimaryButton(
                  label: 'Write a review',
                  onPressed: () =>
                      context.push('/booking/${widget.bookingId}/review')),
              if (onDispute != null &&
                  disputeWindowOpen(completedAt, DateTime.now())) ...[
                const SizedBox(height: 8),
                OutlinedButton(
                    onPressed: onDispute,
                    child: const Text('Raise dispute (within 12 hours)')),
              ],
            ],
            if (onProposeReschedule != null &&
                (status == 'awaiting_acceptance' || status == 'booked') &&
                proposedScheduledAt == null) ...[
              const SizedBox(height: 8),
              OutlinedButton(
                  onPressed: onProposeReschedule,
                  child: const Text('Propose new schedule')),
            ],
            if (proposedScheduledAt != null && !proposedByMe) ...[
              const SizedBox(height: 8),
              PrimaryButton(
                  label: 'Accept new schedule',
                  onPressed: onAcceptReschedule ?? () {}),
              const SizedBox(height: 8),
              OutlinedButton(
                  onPressed: onRejectReschedule,
                  child: const Text('Keep original schedule')),
            ],
            const SizedBox(height: 10),
            if (status == 'awaiting_acceptance' ||
                status == 'booked' ||
                status == 'on_the_way')
              OutlinedButton(
                  style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger),
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Cancel this booking?'),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Keep booking')),
                          FilledButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Cancel booking')),
                        ],
                      ),
                    );
                    if (ok == true) setStatus('cancelled');
                  },
                  child: const Text('Cancel booking')),
          ]),
        ),
      ]);

  Widget _demoBooking({VoidCallback? onRetry}) => ListenableBuilder(
        listenable: DemoStore.instance,
        builder: (context, _) {
          final b = DemoStore.instance.bookingById(widget.bookingId) ??
              DemoStore.instance.bookings().first;
          return _bookingBody(
            category: b.category,
            workerName: b.workerName,
            price: b.price,
            status: b.status,
            isCustomer: true,
            isDemo: true,
            onRetry: onRetry,
            setStatus: (s) => DemoStore.instance.setBookingStatus(b.id, s),
            onChat: () => openChat(context,
                'demo_w_${b.workerName.split(' ').first.toLowerCase()}',
                otherName: b.workerName),
          );
        },
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            leading: const AppBackButton(fallback: '/home'),
            title: const Text('Booking')),
        body: isDemoId(widget.bookingId) || !firebaseReady
            ? _demoBooking()
            : StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                key: ValueKey(_retry),
                stream: _db
                    .collection('bookings')
                    .doc(widget.bookingId)
                    .snapshots(),
                builder: (context, snap) {
                  if (snap.hasError) {
                    logLoadError('booking', snap.error!);
                    return _demoBooking(
                        onRetry: () => setState(() => _retry++));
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
                  DateTime? ts(Object? v) =>
                      v is Timestamp ? v.toDate() : null;
                  _scheduledAt = ts(m['scheduledAt']);
                  _completedAt = ts(m['completedAt']);
                  return _bookingBody(
                    category: m['category'] as String? ?? 'Booking',
                    workerName: m['workerName'] as String? ?? 'Worker',
                    price: ((m['agreedPrice'] as num?) ?? 0).toInt(),
                    status: status,
                    isCustomer: isCustomer,
                    isDemo: false,
                    setStatus: (st) => _setStatus(st),
                    scheduledAt: _scheduledAt,
                    proposedScheduledAt: ts(m['proposedScheduledAt']),
                    proposedByMe: m['proposedBy'] == _uid,
                    completedAt: _completedAt,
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
                              decoration: const InputDecoration(
                                  labelText: 'Reason')),
                          actions: [
                            TextButton(
                                onPressed: () =>
                                    Navigator.pop(context, false),
                                child: const Text('Cancel')),
                            FilledButton(
                                onPressed: () =>
                                    Navigator.pop(context, true),
                                child: const Text('Submit dispute')),
                          ],
                        ),
                      );
                      if (ok == true && validDisputeReason(ctrl.text)) {
                        try {
                          final batch = _db.batch();
                          batch.update(_db.collection('bookings').doc(widget.bookingId), {
                            'status': 'disputed',
                            'disputedAt': FieldValue.serverTimestamp(),
                            'disputeReason': ctrl.text.trim(),
                            'statusUpdatedAt': FieldValue.serverTimestamp(),
                          });
                          batch.set(_db.collection('disputes').doc(disputeDocId(widget.bookingId)), {
                            'bookingId': widget.bookingId,
                            'customerId': _uid,
                            'workerId': m['workerId'],
                            'reason': ctrl.text.trim(),
                            'status': 'open',
                            'commissionState': 'deducted_frozen',
                            'createdAt': FieldValue.serverTimestamp(),
                          });
                          await batch.commit();
                          if (mounted) _snack(context, 'Dispute submitted for admin review.');
                        } catch (e) {
                          logLoadError('dispute', e);
                          if (mounted) _snack(context, 'Could not submit dispute (window may have closed).');
                        }
                      }
                    },
                    onChat: otherUid == null
                        ? null
                        : () => openChat(context, otherUid,
                            otherName: m['workerName'] as String? ?? '',
                            bookingId: widget.bookingId),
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
    if (isDemoId(widget.bookingId)) {
      DemoStore.instance.addReview(widget.bookingId, _rating, _text.text);
      _snack(context, 'Thank you! Demo review saved.');
      context.go('/requests');
      return;
    }
    setState(() => _busy = true);
    try {
      if (!validReview(_rating, _text.text)) throw StateError('invalid review');
      final booking =
          await _db.collection('bookings').doc(widget.bookingId).get();
      final b = booking.data() ?? {};
      if (!reviewEligible(status: '${b['status']}', isCustomer: b['customerId'] == _uid, alreadyReviewed: b['reviewed'] == true)) {
        throw StateError('not eligible');
      }
      final me = await _db.collection('users').doc(_uid).get();
      await _db.collection('reviews').doc(reviewDocId(widget.bookingId)).set({
        'bookingId': widget.bookingId,
        'workerId': b['workerId'],
        'customerId': _uid,
        'customerName': me.data()?['name'] ?? 'Customer',
        'rating': _rating,
        'text': _text.text.trim(),
        'hidden': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await _db
          .collection('bookings')
          .doc(widget.bookingId)
          .update({'reviewed': true});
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
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            if (isDemoId(widget.bookingId)) const DemoBadge(),
            const SizedBox(height: 8),
            const Text('How was the work?',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    iconSize: 40,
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
            const Spacer(),
            PrimaryButton(
                label: 'Submit review', loading: _busy, onPressed: _submit),
          ]),
        ),
      );
}

/// SCR-088 Notification centre.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsState();
}

class _NotificationsState extends State<NotificationsScreen> {
  bool _showDemo = false;
  int _retry = 0;
  int _limit = 50;

  Widget _demoList({VoidCallback? onRetry}) => ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          DemoBanner(onRetry: onRetry),
          const SizedBox(height: 8),
          for (final n in DemoStore.instance.notifications())
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Card(
                child: ListTile(
                  onTap: () => context.push('/requests'),
                  leading: const Icon(Icons.notifications_outlined,
                      color: AppColors.primary),
                  title: Row(children: [
                    Flexible(
                        child: Text(n.title,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700))),
                    const Padding(
                        padding: EdgeInsets.only(left: 6), child: DemoBadge()),
                  ]),
                  subtitle: Text(n.body),
                ),
              ),
            ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final me = _uid;
    return Scaffold(
      appBar: AppBar(
          leading: const AppBackButton(fallback: '/home'),
          title: const Text('Notifications'),
          actions: [
            if (me != null)
              TextButton(
                onPressed: () async {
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
                },
                child: const Text('Mark all read'),
              ),
          ]),
      body: _showDemo
          ? _demoList(
              onRetry: () => setState(() {
                    _showDemo = false;
                    _retry++;
                  }))
          : me == null
              ? FriendlyEmpty(
                  icon: Icons.notifications_none,
                  title: 'Sign in for notifications',
                  subtitle: 'Sign in to see notifications.',
                  actionLabel: 'Login',
                  onAction: () => context.go('/login'),
                  demoLabel: 'View demo notifications',
                  onDemo: () => setState(() => _showDemo = true),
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
                      return _demoList(onRetry: () => setState(() => _retry++));
                    }
                    if (!snap.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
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
                      return FriendlyEmpty(
                        icon: Icons.notifications_none,
                        title: 'No notifications yet',
                        subtitle:
                            'News about new offers and bookings will appear here.',
                        demoLabel: 'View demo notifications',
                        onDemo: () => setState(() => _showDemo = true),
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: docs.length + (snap.data!.docs.length >= _limit ? 1 : 0),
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
                            onTap: () async {
                              if (unread) {
                                try {
                                  await docs[i].reference.update({
                                    'read': true,
                                    'readAt': FieldValue.serverTimestamp(),
                                  });
                                } catch (e) {
                                  logLoadError('mark notification read', e);
                                }
                              }
                              if (!context.mounted) return;
                              context.push(notificationDeepLink(n));
                            },
                            leading: Icon(
                                unread
                                    ? Icons.notifications_active_outlined
                                    : Icons.notifications_outlined,
                                color: AppColors.primary),
                            title: Text(n['title'] as String? ?? 'Notification',
                                style: TextStyle(
                                    fontWeight: unread
                                        ? FontWeight.w800
                                        : FontWeight.w600)),
                            subtitle: Text(n['body'] as String? ?? ''),
                            trailing: unread
                                ? const Icon(Icons.circle,
                                    size: 10, color: AppColors.primary)
                                : null,
                          ),
                        );
                      },
                    );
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
    final live = ref.watch(categoriesProvider).valueOrNull ?? const [];
    return Scaffold(
      appBar: AppBar(
          leading: const AppBackButton(fallback: '/home'),
          title: const Text('All services')),
      body: GridView.count(
        crossAxisCount: 3,
        padding: const EdgeInsets.all(14),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.92,
        children: [
          for (final name in (live.isNotEmpty
              ? live
              : const [
                  'Electrician',
                  'Plumber',
                  'AC Repair',
                  'Mechanic',
                  'Painter',
                  'Carpenter',
                  'Cleaning',
                  'Tutor',
                  'Tailor',
                  'Cook',
                  'Gardener'
                ]))
            GestureDetector(
              onTap: () {
                ref.read(selectedCategoryProvider.notifier).state = name;
                context.push('/search');
              },
              child: Container(
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border)),
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.handyman_outlined,
                          size: 34, color: AppColors.primary),
                      const SizedBox(height: 8),
                      Text(name,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ]),
              ),
            ),
        ],
      ),
    );
  }
}
