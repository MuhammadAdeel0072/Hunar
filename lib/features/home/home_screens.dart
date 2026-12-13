import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/data/categories.dart';
import '../../core/data/providers.dart';
import '../../core/models/models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/customer_nav.dart';
import '../../core/widgets/widgets.dart';
import '../chat/chat_screens.dart';

/// Worker card used on Home and Search (SRS FR-SRCH-05).
class WorkerCard extends StatelessWidget {
  const WorkerCard({super.key, required this.w, this.onRequest, this.onChat});
  final Worker w;
  final VoidCallback? onRequest;
  final VoidCallback? onChat;
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Stack(children: [
                CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.tint,
                    child: Text(w.name.isEmpty ? '?' : w.name[0],
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                            color: AppColors.primaryPressed))),
                Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                        width: 13,
                        height: 13,
                        decoration: BoxDecoration(
                            color: w.available
                                ? const Color(0xFF1FA45F)
                                : Colors.grey,
                            shape: BoxShape.circle,
                            border:
                                Border.all(color: Colors.white, width: 2)))),
              ]),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Row(children: [
                      Flexible(
                          child: Text(w.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 15))),
                      if (w.verified)
                        const Padding(
                            padding: EdgeInsets.only(left: 4),
                            child: Icon(Icons.verified,
                                size: 16, color: AppColors.primary))
                    ]),
                    Text('${w.service} • ${w.areaLabel}',
                        style: const TextStyle(
                            fontSize: 12.5, color: AppColors.textSecondary)),
                    const SizedBox(height: 4),
                    Row(children: [
                      const Icon(Icons.star, size: 14, color: AppColors.accent),
                      const SizedBox(width: 3),
                      Text(w.rating.toStringAsFixed(1),
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 12.5)),
                      Text('  (${w.reviewCount} reviews)',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textSecondary)),
                      if (w.distanceKm != null)
                        Text('  •  ~${w.distanceKm!.toStringAsFixed(1)} km',
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textSecondary)),
                    ]),
                  ])),
            ]),
            const Divider(height: 20),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: w.available
                          ? AppColors.tint
                          : const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(10)),
                  child: Text(w.available ? 'Available now' : 'Busy',
                      style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: w.available
                              ? AppColors.primaryPressed
                              : AppColors.textSecondary))),
              Text.rich(TextSpan(
                  text: 'Base fee ',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary),
                  children: [
                    TextSpan(
                        text: pkr(w.baseFee),
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary))
                  ])),
            ]),
            if (onChat != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: onChat,
                  icon: const Icon(Icons.chat_bubble_outline, size: 18),
                  label: const Text('Chat'),
                ),
              ),
            ],
          ]),
        ),
      );
}

/// SCR-020 Customer home
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = ref.watch(selectedLocationProvider);
    final cat = ref.watch(selectedCategoryProvider);
    final workers = ref.watch(workersProvider(cat));
    return Scaffold(
      body: ListView(padding: EdgeInsets.zero, children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 52, 16, 20),
          decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24))),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            GestureDetector(
              onTap: () => context.push('/location-picker'),
              child: Row(children: [
                const Icon(Icons.place_outlined, color: Colors.white),
                const SizedBox(width: 6),
                Expanded(
                    child: Text(
                        loc == null || loc.areaLabel.isEmpty
                            ? 'Choose your location'
                            : loc.areaLabel,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700))),
                const Icon(Icons.keyboard_arrow_down, color: Colors.white),
                const Icon(Icons.notifications_none, color: Colors.white),
              ]),
            ),
            const SizedBox(height: 12),
            const Text('Find trusted skilled\nprofessionals near you',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    height: 1.25)),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => context.push('/search'),
              child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14)),
                  child: const Row(children: [
                    Icon(Icons.search, color: AppColors.textSecondary),
                    SizedBox(width: 10),
                    Text('Search service or place',
                        style: TextStyle(color: AppColors.textSecondary))
                  ])),
            ),
          ]),
        ),
        const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('Services',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 4,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          childAspectRatio: 0.85,
          children: [
            for (final c in fallbackCategories.take(8))
              GestureDetector(
                onTap: () {
                  ref.read(selectedCategoryProvider.notifier).state = c.name;
                  context.push('/search');
                },
                child: Column(children: [
                  Image.asset(c.asset, width: 56, height: 56),
                  const SizedBox(height: 4),
                  Text(c.name,
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w500))
                ]),
              ),
          ],
        ),
        const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text('Top rated near you',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
        workers.when(
          loading: () => const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator())),
          error: (error, stackTrace) {
            debugPrint('Could not load workers for $cat: $error\n$stackTrace');
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text('Could not load workers. Check your connection.'),
                  TextButton(
                    onPressed: () => ref.invalidate(workersProvider(cat)),
                    child: const Text('Try again'),
                  ),
                ],
              ),
            );
          },
          data: (list) => list.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                      'No approved, available workers match this service yet.',
                      style: TextStyle(color: AppColors.textSecondary)))
              : Column(children: [
                  for (final w in list.take(3))
                    Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                        child: WorkerCard(
                            w: w,
                            onChat: () => openWorkerChat(context, ref, w)))
                ]),
        ),
      ]),
      bottomNavigationBar: const CustomerNav(index: 0),
    );
  }
}

/// SCR-032 Search results (list). Map view = SCR-033 (todo).
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});
  @override
  ConsumerState<SearchScreen> createState() => _SearchState();
}

class _SearchState extends ConsumerState<SearchScreen> {
  String _sort = 'Best match';
  @override
  Widget build(BuildContext context) {
    final cat = ref.watch(selectedCategoryProvider);
    final res = ref.watch(workersProvider(cat));
    return Scaffold(
      appBar: AppBar(
          leading: const RouteBackButton(fallbackLocation: '/home'),
          title:
              Text(cat, style: const TextStyle(fontWeight: FontWeight.w700))),
      body: Column(children: [
        SizedBox(
            height: 50,
            child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final s in [
                    'Best match',
                    'Nearest',
                    'Highest rated',
                    'Lowest price'
                  ])
                    Padding(
                        padding:
                            const EdgeInsets.only(right: 8, top: 6, bottom: 6),
                        child: SelectChip(
                            label: s,
                            selected: _sort == s,
                            onTap: () => setState(() => _sort = s))),
                ])),
        Expanded(
          child: res.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) {
              debugPrint(
                  'Could not load workers for $cat: $error\n$stackTrace');
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                        'Could not load workers. Check your connection.'),
                    TextButton(
                      onPressed: () => ref.invalidate(workersProvider(cat)),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              );
            },
            data: (list) {
              final l = [...list];
              if (_sort == 'Highest rated')
                l.sort((a, b) => b.rating.compareTo(a.rating));
              if (_sort == 'Lowest price')
                l.sort((a, b) => a.baseFee.compareTo(b.baseFee));
              if (l.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          'No approved, available workers match this service and location yet.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      TextButton(
                        onPressed: () => ref.invalidate(workersProvider(cat)),
                        child: const Text('Refresh'),
                      ),
                    ],
                  ),
                );
              }
              return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: l.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => WorkerCard(
                      w: l[i],
                      onChat: () => openWorkerChat(context, ref, l[i])));
            },
          ),
        ),
      ]),
      floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.push('/request/new'),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          label: const Text('Post a request'),
          icon: const Icon(Icons.add)),
      bottomNavigationBar: const CustomerNav(index: 1),
    );
  }
}
