import 'package:flutter/material.dart';
import '../../core/branding.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/data/category_icons.dart';
import '../../core/data/providers.dart';
import '../../core/models/models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/ui_kit.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/side_switch.dart';
import '../../core/widgets/widgets.dart';
import '../../core/widgets/actor_nav.dart';
import '../../core/widgets/notification_badge.dart';

export '../../core/widgets/actor_nav.dart' show CustomerNav;
import '../../core/profile_photo.dart';
import '../auth/profile_sync_banner.dart';
import '../profile/local_profile.dart';
import 'map_search_screen.dart';
import '../../core/widgets/pull_to_refresh.dart';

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
                  PhotoAvatar(
                      name: w.name,
                      photoData: w.photoData,
                      photoUrl: w.photoUrl,
                      radius: 26,
                      backgroundColor: AppColors.tint,
                      foregroundColor: AppColors.primaryPressed),
                  Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                          width: 13,
                          height: 13,
                          decoration: BoxDecoration(
                              color:
                                  w.available ? AppColors.online : Colors.grey,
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
                            // A new professional has no rating yet; "0.0"
                            // would read as a bad score.
                            if (w.reviewCount > 0) ...[
                              const Icon(Icons.star,
                                  size: 14, color: AppColors.accent),
                              const SizedBox(width: 3),
                              Text(w.rating.toStringAsFixed(1),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12.5)),
                            ],
                            Text(
                                w.reviewCount > 0
                                    ? '  (${w.reviewCount} ${w.reviewCount == 1 ? 'review' : 'reviews'})'
                                    : 'No reviews yet',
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
              SizedBox(
                  width: double.infinity,
                  child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        StatusBadge(
                            label: w.available ? 'Available now' : 'Busy',
                            tone: w.available
                                ? AppTone.success
                                : AppTone.neutral),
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
                      ])),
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
    // Account photo/profile sync on entry: a photo set on another
    // device appears here after sign-in (v5.1.11).
    LocalProfile.instance.syncWithFirestore();
    final loc = ref.watch(selectedLocationProvider);
    final cat = ref.watch(selectedCategoryProvider);
    final workers = ref.watch(workersProvider(cat));
    final connection = ref.watch(connectionStatusProvider);
    // Live admin-edited categories only; empty means none configured.
    final liveCategories =
        ref.watch(categoriesProvider).valueOrNull ?? const <String>[];
    final homeCategories = liveCategories.take(8).toList();
    return Scaffold(
      body: HunarPullToRefresh(
          onRefresh: () async {
            ref.invalidate(workersProvider);
            ref.invalidate(categoriesProvider);
          },
          child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              children: [
                _HomeHeader(areaLabel: loc?.areaLabel ?? ''),
                const ProfileSyncBanner(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpace.lg, AppSpace.sm, AppSpace.sm, 0),
                  child: SectionHeader(
                      title: 'Explore services',
                      actionLabel: 'View all',
                      onAction: () => context.push('/categories')),
                ),
                if (homeCategories.isNotEmpty)
                  _HomeCategories(
                      names: homeCategories,
                      onSelected: (name) {
                        ref.read(selectedCategoryProvider.notifier).state =
                            name;
                        context.push('/search');
                      }),
                const _PostRequestCard(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpace.lg, AppSpace.sm, AppSpace.sm, 0),
                  child: SectionHeader(
                      title: 'Top rated near you',
                      actionLabel: 'See all',
                      onAction: () => context.push('/search')),
                ),
                // Real Firestore workers only. When there are none, show the
                // genuine empty/offline state with real actions and retry.
                workers.when(
                  loading: () => const SkeletonList(
                      padding: EdgeInsets.symmetric(horizontal: AppSpace.lg)),
                  error: (e, _) {
                    logLoadError('home workers', e);
                    return _noLiveWorkers(context, ref, cat,
                        connected: false, errorLabel: describeLoadError(e));
                  },
                  data: (list) {
                    if (list.isNotEmpty) {
                      return Column(children: [
                        for (final w in list.take(8))
                          Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                              child: WorkerCard(w: w))
                      ]);
                    }
                    return connection.when(
                      loading: () => const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: CircularProgressIndicator())),
                      error: (e, _) => _noLiveWorkers(context, ref, cat,
                          connected: false, errorLabel: describeLoadError(e)),
                      data: (s) => _noLiveWorkers(context, ref, cat,
                          connected: s.isConnected,
                          errorLabel: s.isConnected || s.detail.isEmpty
                              ? null
                              : 'Code: ${s.detail}'),
                    );
                  },
                ),
              ])),
      bottomNavigationBar: const CustomerNav(index: 0),
    );
  }
}

/// Compact header: brand, location, notifications and search, so services
/// are visible without scrolling on a small phone.
class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.areaLabel});
  final String areaLabel;

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.fromLTRB(
            AppSpace.lg,
            MediaQuery.paddingOf(context).top + AppSpace.md,
            AppSpace.lg,
            AppSpace.lg),
        decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primaryPressed, AppColors.primary],
            ),
            borderRadius:
                BorderRadius.vertical(bottom: Radius.circular(AppRadius.xl))),
        child: Column(children: [
          Row(children: [
            const BrandingLogo(size: 40),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Semantics(
                button: true,
                hint: 'Change your location',
                child: InkWell(
                  borderRadius: AppRadius.smAll,
                  onTap: () => context.push('/location-picker'),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const BrandingAppName(
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600)),
                          Row(children: [
                            Flexible(
                              child: Text(
                                areaLabel.isEmpty
                                    ? 'Choose your location'
                                    : areaLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700),
                              ),
                            ),
                            const Icon(Icons.keyboard_arrow_down,
                                color: Colors.white, size: 20),
                          ]),
                        ]),
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Notifications',
              onPressed: () => context.push('/notifications'),
              icon: const NotificationBadgeIcon(
                  icon: Icons.notifications_none,
                  color: Colors.white,
                  size: 24),
            ),
            // Own synced photo; tap opens Profile.
            Semantics(
              button: true,
              label: 'Your profile',
              excludeSemantics: true,
              onTap: () => context.go('/profile'),
              child: InkResponse(
                onTap: () => context.go('/profile'),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpace.xs),
                  child: ListenableBuilder(
                    listenable: LocalProfile.instance,
                    builder: (_, __) => ProfileAvatar(
                        name: LocalProfile.instance.name,
                        radius: 20,
                        onDark: true),
                  ),
                ),
              ),
            ),
          ]),
          const SizedBox(height: AppSpace.md),
          Semantics(
            button: true,
            child: Material(
              color: Colors.white,
              borderRadius: AppRadius.mdAll,
              child: InkWell(
                borderRadius: AppRadius.mdAll,
                onTap: () => context.push('/search'),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 52),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14),
                    child: Row(children: [
                      Icon(Icons.search, color: AppColors.primary, size: 22),
                      SizedBox(width: 10),
                      Expanded(
                          child: Text('Search service or place',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 15,
                                  color: AppColors.textSecondary))),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ]),
      );
}

/// Service shortcuts: four per row on phones, more on wide screens, and
/// taller cells when the device text size is larger.
class _HomeCategories extends ConsumerWidget {
  const _HomeCategories({required this.names, required this.onSelected});
  final List<String> names;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final icons = ref.watch(categoryIconsProvider).valueOrNull ?? const {};
    final scaler = MediaQuery.textScalerOf(context);
    final labelHeight = scaler.scale(12) * 1.25 * 2;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: scaler.scale(1) > 1.3 ? 130 : 104,
          mainAxisExtent: 52 + 6 + labelHeight + 14,
          mainAxisSpacing: AppSpace.xs,
          crossAxisSpacing: AppSpace.xs),
      itemCount: names.length,
      itemBuilder: (context, i) => Semantics(
        button: true,
        child: InkWell(
          borderRadius: AppRadius.lgAll,
          onTap: () => onSelected(names[i]),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
            child: Column(children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                    color: AppColors.tint, borderRadius: AppRadius.lgAll),
                child: Icon(
                    categoryIconFor(names[i], icons[names[i].toLowerCase()]),
                    color: AppColors.primary),
              ),
              const SizedBox(height: 6),
              Text(names[i],
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12, height: 1.25, fontWeight: FontWeight.w600)),
            ]),
          ),
        ),
      ),
    );
  }
}

/// The other way to find someone: describe the job and receive offers.
class _PostRequestCard extends StatelessWidget {
  const _PostRequestCard();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(
            AppSpace.lg, AppSpace.md, AppSpace.lg, AppSpace.xs),
        child: Semantics(
          button: true,
          child: Card(
            child: InkWell(
              onTap: () => context.push('/request/new'),
              child: const Padding(
                padding: EdgeInsets.all(AppSpace.lg),
                child: Row(children: [
                  Icon(Icons.post_add_outlined,
                      color: AppColors.primary, size: 28),
                  SizedBox(width: AppSpace.md),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Need a skilled professional?',
                              style: AppType.bodyStrong),
                          SizedBox(height: 2),
                          Text('Post a request and get offers',
                              style: AppType.caption),
                        ]),
                  ),
                  Icon(Icons.chevron_right, color: AppColors.primary),
                ]),
              ),
            ),
          ),
        ),
      );
}

/// Genuine empty/offline state with real actions and retry.
Widget _noLiveWorkers(
  BuildContext context,
  WidgetRef ref,
  String cat, {
  required bool connected,
  String? errorLabel,
}) {
  void retry() {
    ref.invalidate(connectionStatusProvider);
    ref.invalidate(workersProvider(cat));
  }

  return NoLiveWorkersCard(
    connected: connected,
    category: cat,
    errorLabel: errorLabel,
    onPostRequest: () => context.push('/request/new'),
    onBecomeWorker: () async {
      if (await confirmConvertToWorker(context)) {
        if (context.mounted) context.push('/worker/profile');
      }
    },
    onRetry: retry,
  );
}

/// SCR-032/033 Search + live map: Google-Maps-style full-screen map with
/// worker pins and a draggable nearby list (see map_search_screen.dart).
typedef SearchScreen = MapSearchScreen;
