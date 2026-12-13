import 'package:flutter/material.dart';
import '../../core/branding.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/data/categories.dart';
import '../../core/data/providers.dart';
import '../../core/models/models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/demo/demo_store.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/widgets.dart';
import '../auth/profile_sync_banner.dart';
import 'map_search_screen.dart';

/// Worker card used on Home and Search (SRS FR-SRCH-05).
class WorkerCard extends StatelessWidget {
  const WorkerCard({super.key, required this.w, this.onRequest});
  final Worker w;
  final VoidCallback? onRequest;
  @override
  Widget build(BuildContext context) => Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onRequest ?? () => context.push('/worker-profile/${w.id}'),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Stack(children: [
                  CircleAvatar(
                      radius: 26,
                      backgroundColor: AppColors.tint,
                      backgroundImage:
                          (w.photoUrl != null && w.photoUrl!.startsWith('http'))
                              ? NetworkImage(w.photoUrl!)
                              : null,
                      child:
                          (w.photoUrl != null && w.photoUrl!.startsWith('http'))
                              ? null
                              : Text(w.name.isEmpty ? '?' : w.name[0],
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
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15))),
                        if (w.verified)
                          const Padding(
                              padding: EdgeInsets.only(left: 4),
                              child: Icon(Icons.verified,
                                  size: 16, color: AppColors.primary)),
                        if (w.isDemo)
                          const Padding(
                              padding: EdgeInsets.only(left: 6),
                              child: DemoBadge())
                      ]),
                      Text('${w.service} • ${w.areaLabel}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 12.5, color: AppColors.textSecondary)),
                      const SizedBox(height: 4),
                      Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Icon(Icons.star,
                                size: 14, color: AppColors.accent),
                            const SizedBox(width: 3),
                            Text(w.rating.toStringAsFixed(1),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5)),
                            Text('  (${w.reviewCount} reviews)',
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary)),
                            if (w.distanceKm != null)
                              Text(
                                  '  •  ~${w.distanceKm!.toStringAsFixed(1)} km',
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary)),
                          ]),
                    ])),
              ]),
              const Divider(height: 20),
              Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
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
            ]),
          ),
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
            Row(children: [
              BrandingLogo(size: 40),
              const SizedBox(width: 10),
              const Text('Hunar Near Me',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700)),
            ]),
            const SizedBox(height: 14),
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
                IconButton(
                    onPressed: () => context.push('/notifications'),
                    icon: const Icon(Icons.notifications_none,
                        color: Colors.white)),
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
                    Flexible(
                        child: Text('Search service or place',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: AppColors.textSecondary)))
                  ])),
            ),
          ]),
        ),
        const ProfileSyncBanner(),
        Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Services',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  TextButton(
                      onPressed: () => context.push('/categories'),
                      child: const Text('View all')),
                ])),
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
          // Backend empty/not set up: labelled demo workers, never a
          // "Could not load" dead end (v5.1.1).
          error: (e, _) {
            logLoadError('home workers', e);
            return _demoWorkers(cat,
                lat: loc?.lat,
                lng: loc?.lng,
                onRetry: () => ref.invalidate(workersProvider(cat)));
          },
          data: (list) => list.isEmpty
              ? _demoWorkers(cat,
                  lat: loc?.lat,
                  lng: loc?.lng,
                  onRetry: () => ref.invalidate(workersProvider(cat)))
              : Column(children: [
                  for (final w in list.take(8))
                    Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                        child: WorkerCard(w: w))
                ]),
        ),
      ]),
      bottomNavigationBar: const CustomerNav(index: 0),
    );
  }
}

Widget _demoWorkers(String cat,
        {required VoidCallback onRetry, double? lat, double? lng}) =>
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoBanner(onRetry: onRetry),
        const SizedBox(height: 8),
        for (final w in (lat != null && lng != null
                ? demoWorkersNear(lat, lng)
                    .where((w) => cat == 'All' || w.service == cat)
                    .toList()
                : DemoStore.instance.workersFor(cat))
            .take(8))
          Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: WorkerCard(w: w)),
      ],
    );

class CustomerNav extends StatelessWidget {
  const CustomerNav({super.key, required this.index});
  final int index;
  @override
  Widget build(BuildContext context) => NavigationBar(
        selectedIndex: index,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.tint,
        onDestinationSelected: (i) => context
            .go(['/home', '/search', '/requests', '/chats', '/profile'][i]),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: AppColors.primary),
              label: 'Home'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(
              icon: Icon(Icons.inbox_outlined), label: 'Requests'),
          NavigationDestination(
              icon: Icon(Icons.chat_bubble_outline), label: 'Chats'),
          NavigationDestination(
              icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      );
}

/// SCR-032/033 Search + live map: Google-Maps-style full-screen map with
/// worker pins and a draggable nearby list (see map_search_screen.dart).
typedef SearchScreen = MapSearchScreen;
