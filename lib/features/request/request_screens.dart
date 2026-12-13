import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/data/providers.dart';
import '../../core/models/models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';
import '../home/home_screens.dart' show CustomerNav;

class RequestRepository {
  /// Creates the request. A Cloud Function (onRequestCreated) finds eligible workers,
  /// writes notifications and sends FCM push (SRS 9.4, FR-NOT-01).
  Future<String> create(RequestDraft d, int minGuide) async {
    final u = FirebaseAuth.instance.currentUser!;
    final ref = await FirebaseFirestore.instance.collection('requests').add({
      'customerId': u.uid,
      'category': d.category,
      'subService': d.subService,
      'description': d.description,
      'location': d.location!.toMap(),
      'geo': GeoPoint(d.location!.lat, d.location!.lng),
      'proposedPrice': d.price,
      'scheduledAt': d.scheduledAt,
      'status': 'open',
      'offerCount': 0,
      'expiresAt':
          Timestamp.fromDate(DateTime.now().add(const Duration(minutes: 15))),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }
}

Widget _top(BuildContext c, int step, String label) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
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
  const CreateRequestScreen({super.key});
  @override
  ConsumerState<CreateRequestScreen> createState() => _CreateState();
}

class _CreateState extends ConsumerState<CreateRequestScreen> {
  final _desc = TextEditingController();
  String _sub = 'Fan repair';
  @override
  Widget build(BuildContext context) {
    final cat = ref.watch(selectedCategoryProvider);
    final loc = ref.watch(selectedLocationProvider);
    return Scaffold(
      appBar: AppBar(
          title: const Text('New request',
              style: TextStyle(fontWeight: FontWeight.w700))),
      body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
        _top(context, 1, 'Details'),
        Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side:
                        const BorderSide(color: AppColors.primary, width: 1.5)),
                child: ListTile(
                    title: Text(cat,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: const Text(
                        'Negotiable price • guide Rs. 300 to Rs. 800'),
                    trailing: const Text('Change',
                        style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600))))),
        const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('What do you need?',
                style: TextStyle(fontWeight: FontWeight.w700))),
        Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              for (final s in [
                'Fan repair',
                'Wiring',
                'Breaker',
                'UPS and generator'
              ])
                SelectChip(
                    label: s,
                    selected: _sub == s,
                    onTap: () => setState(() => _sub = s)),
            ])),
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
          onTap: () => context.push('/location-picker?returnTo=/request/new'),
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
                        subService: _sub,
                        description: _desc.text.trim(),
                        location: loc);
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
  bool _busy = false;
  static const min = 300, max = 800;
  Future<void> _submit() async {
    setState(() => _busy = true);
    try {
      final draft = ref.read(requestDraftProvider).copyWith(price: _price);
      final id = await RequestRepository().create(draft, min);
      if (mounted) context.go('/request/waiting/$id');
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Could not send the request. Please try again.')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: const Text('New request',
                style: TextStyle(fontWeight: FontWeight.w700))),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          _top(context, 4, 'Your price'),
          const SizedBox(height: 16),
          const Center(
              child: Text('What price do you offer?',
                  style: TextStyle(fontWeight: FontWeight.w600))),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            IconButton.outlined(
                onPressed: () =>
                    setState(() => _price = (_price - 50).clamp(100, 5000)),
                icon: const Icon(Icons.remove)),
            Text(pkr(_price),
                style: const TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary)),
            IconButton.outlined(
                onPressed: () => setState(() => _price += 50),
                icon: const Icon(Icons.add)),
          ]),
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
                        color: AppColors.warning,
                        fontWeight: FontWeight.w600))),
          const SizedBox(height: 12),
          const Text(
              'Workers can accept your price or send a counter-offer. The request expires in 15 minutes if nobody accepts.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        ]),
        bottomNavigationBar: BottomBarButton(
            child: PrimaryButton(
                label: 'Send request', loading: _busy, onPressed: _submit)),
      );
}

/// SCR-049 Request sent: waiting for offers (live counter from Firestore)
class WaitingScreen extends StatelessWidget {
  const WaitingScreen({super.key, required this.requestId});
  final String requestId;
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('requests')
                .doc(requestId)
                .snapshots(),
            builder: (context, snap) {
              final m = snap.data?.data() ?? {};
              final offers = (m['offerCount'] ?? 0) as int;
              final notified = (m['notifiedCount'] ?? 0) as int;
              final exp = (m['expiresAt'] as Timestamp?)?.toDate();
              final left =
                  exp == null ? Duration.zero : exp.difference(DateTime.now());
              return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(children: [
                    const Spacer(),
                    Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primary.withOpacity(.14)),
                        child: Center(
                            child: Container(
                                width: 96,
                                height: 96,
                                decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.primary),
                                child: Center(
                                    child: Text(
                                        left.isNegative
                                            ? '0:00'
                                            : '${left.inMinutes}:${(left.inSeconds % 60).toString().padLeft(2, '0')}',
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 22,
                                            fontWeight: FontWeight.w700)))))),
                    const SizedBox(height: 20),
                    const Text('Looking for workers',
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(
                        notified > 0
                            ? '$notified workers near you were notified. Offers appear here live.'
                            : 'Notifying workers near you…',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.textSecondary)),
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
                            trailing: Chip(
                                label: Text('$offers offers'),
                                backgroundColor: AppColors.tint))),
                    const Spacer(),
                    PrimaryButton(
                        label: 'View offers',
                        onPressed: () => context.push('/screen/54')),
                    const SizedBox(height: 10),
                    OutlineButtonX(
                        label: 'Cancel request',
                        onPressed: () async {
                          await FirebaseFirestore.instance
                              .collection('requests')
                              .doc(requestId)
                              .update({'status': 'cancelled'});
                          if (context.mounted) context.go('/home');
                        }),
                  ]));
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
  static const _tabs = ['Open', 'Offers', 'Booked', 'Done'];
  int _selectedTab = 0;

  bool _matchesTab(Map<String, dynamic> request) {
    final status = (request['status'] as String? ?? 'open').toLowerCase();
    final offers = (request['offerCount'] as num?)?.toInt() ?? 0;
    switch (_selectedTab) {
      case 1:
        return offers > 0 || status == 'offered' || status == 'offers';
      case 2:
        return const {'booked', 'accepted', 'confirmed', 'in_progress'}
            .contains(status);
      case 3:
        return const {'completed', 'done', 'cancelled', 'expired'}
            .contains(status);
      default:
        return const {'open', 'pending', 'waiting'}.contains(status) &&
            offers == 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return Scaffold(
      appBar: AppBar(
        leading: const RouteBackButton(fallbackLocation: '/home'),
        title: const Text('My requests'),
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
                    stream: FirebaseFirestore.instance
                        .collection('requests')
                        .where('customerId', isEqualTo: uid)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              'Could not load your requests: ${snapshot.error}',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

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
                                if (_selectedTab == 0) ...[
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

                      return ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: requests.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final doc = requests[index];
                          final request = doc.data();
                          final status =
                              (request['status'] as String? ?? 'open')
                                  .toLowerCase();
                          final category = request['category'] as String? ??
                              request['subService'] as String? ??
                              'Service request';
                          final description =
                              request['description'] as String? ?? '';
                          final price =
                              (request['proposedPrice'] as num?)?.toInt() ?? 0;
                          final offers =
                              (request['offerCount'] as num?)?.toInt() ?? 0;
                          final canOpen = const {
                            'open',
                            'pending',
                            'waiting',
                            'offered'
                          }.contains(status);

                          return Card(
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              title: Text(
                                category,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (description.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      description,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                  const SizedBox(height: 6),
                                  Text(
                                    '${pkr(price)}  •  $offers ${offers == 1 ? 'offer' : 'offers'}',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: canOpen
                                  ? () =>
                                      context.push('/request/waiting/${doc.id}')
                                  : null,
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: const CustomerNav(index: 2),
    );
  }
}
