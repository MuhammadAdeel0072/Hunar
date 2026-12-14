import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../core/data/categories.dart';
import '../../core/data/providers.dart';
import '../../core/demo/demo_store.dart';
import '../../core/location/free_map.dart';
import '../../core/location/place_suggestions.dart';
import '../../core/location/suggestion_dropdown.dart';
import '../../core/models/models.dart';
import '../../core/profile_photo.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/widgets.dart';
import '../chat/chat_screens.dart' show openChat;
import '../profile/local_profile.dart';
import 'home_screens.dart' show CustomerNav, WorkerCard;

/// Google-Maps-style search screen (v5.1.1).
///
/// Full-screen real map that renders on the phone WITHOUT a Google API key:
/// OpenStreetMap standard tiles via flutter_map (free pilot/light use, with
/// visible attribution; see docs/FREE_MAP_LOCATION.md). Floating rounded
/// search bar, category chips, worker
/// pins with price labels, tap-a-pin bottom-sheet card, draggable nearby
/// list synced with the markers, my-location button and zoom controls.
///
/// Data: real approved workers from Firestore are always primary. Only
/// when there are zero real workers (live-but-empty, or the server cannot
/// be reached) do demo workers appear, in their own labelled "Demo
/// workers" section below the real empty/offline state — never mixed into
/// the real list. Real data replaces them automatically once it arrives.
class MapSearchScreen extends ConsumerStatefulWidget {
  const MapSearchScreen({super.key, this.debugWorkers, this.showTiles = true});

  /// Test hook: render these workers instead of querying Firestore.
  final List<Worker>? debugWorkers;

  /// Test hook: skip network tiles (markers/UI still render).
  final bool showTiles;

  @override
  ConsumerState<MapSearchScreen> createState() => _MapSearchState();
}

const _defaultCentre = LatLng(31.4697, 74.2728); // Johar Town, Lahore

class _MapSearchState extends ConsumerState<MapSearchScreen> {
  final _map = MapController();
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  bool _showSuggestions = false;
  String _cat = 'All';
  String _query = '';
  LatLng? _myPosition; // set only after a successful GPS fix
  bool _locating = false;
  String? _selectedId;
  LatLng _centre = _defaultCentre;
  double _zoom = 13.5;
  bool _catInit = false;
  bool _availableOnly = false;
  bool _topRated = false;
  bool _budget = false;

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(() {
      if (mounted) setState(() => _showSuggestions = _searchFocus.hasFocus);
    });
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _goToPlace(PlaceSuggestion place) {
    _searchFocus.unfocus();
    setState(() {
      _showSuggestions = false;
      _centre = place.point;
      _query = '';
      _search.clear();
    });
    _map.move(place.point, 15.5);
  }

  List<Worker> _filter(List<Worker> all) => searchWorkers(
        all,
        category: _cat,
        query: _query,
        availableOnly: _availableOnly,
        minRating: _topRated ? 4 : null,
        maxFee: _budget ? 1000 : null,
        loc: LocationPoint(lat: _centre.latitude, lng: _centre.longitude),
      );

  bool get _filtersActive =>
      _cat != 'All' ||
      _query.isNotEmpty ||
      _availableOnly ||
      _topRated ||
      _budget;

  void _clearFilters() => setState(() {
        _cat = 'All';
        _query = '';
        _search.clear();
        _availableOnly = _topRated = _budget = false;
      });

  /// One-shot current location: no background/continuous tracking, and the
  /// fix stays on-device (it only recentres this map). Every failure keeps
  /// the manual fallback — search, pan and zoom keep working.
  Future<void> _myLocation() async {
    if (_locating) return;
    setState(() => _locating = true);
    void show(CurrentLocationOutcome outcome) {
      final message = currentLocationMessage(outcome,
          manualFallback: 'Search for an area on the map instead.');
      if (message != null && mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    }

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      var perm = await Geolocator.checkPermission();
      if (serviceEnabled && perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      final outcome = currentLocationOutcome(
          serviceEnabled: serviceEnabled, permission: perm);
      if (outcome != CurrentLocationOutcome.granted) {
        show(outcome);
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
          locationSettings:
              const LocationSettings(accuracy: LocationAccuracy.high));
      final ll = LatLng(pos.latitude, pos.longitude);
      if (!mounted) return;
      setState(() {
        _myPosition = ll;
        _centre = ll;
      });
      _map.move(ll, 15);
    } catch (_) {
      show(CurrentLocationOutcome.failure);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _searchPlace(String q) async {
    if (q.trim().isEmpty) return;
    try {
      final r = await locationFromAddress('$q, Pakistan');
      if (r.isEmpty) return;
      final ll = LatLng(r.first.latitude, r.first.longitude);
      setState(() => _centre = ll);
      _map.move(ll, 14);
    } catch (_) {
      // Worker-name/service filtering already applied live; a failed place
      // lookup is not an error state.
    }
  }

  void _openWorkerCard(Worker w) {
    setState(() => _selectedId = w.id);
    if (w.lat != 0 || w.lng != 0) _map.move(LatLng(w.lat, w.lng), 15);
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(3))),
            const SizedBox(height: 12),
            WorkerCard(w: w),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                  child: OutlineButtonX(
                      label: w.isDemo ? 'Chat (Demo)' : 'Chat',
                      icon: Icons.chat_bubble_outline,
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        openChat(context, w.id, otherName: w.name);
                      })),
              const SizedBox(width: 10),
              Expanded(
                  child: OutlineButtonX(
                      label: 'View profile',
                      icon: Icons.person_outline,
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        context.push('/worker-profile/${w.id}');
                      })),
              const SizedBox(width: 10),
              Expanded(
                  child: PrimaryButton(
                      label: 'Send request',
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        ref.read(selectedCategoryProvider.notifier).state =
                            w.service;
                        ref.read(requestDraftProvider.notifier).state = ref
                            .read(requestDraftProvider)
                            .copyWith(
                                category: w.service, targetWorkerId: w.id);
                        context.push('/request/new');
                      })),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _marker(Worker w) {
    final selected = w.id == _selectedId;
    return GestureDetector(
      onTap: () => _openWorkerCard(w),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border:
                Border.all(color: AppColors.primary, width: selected ? 2 : 1.2),
            boxShadow: const [
              BoxShadow(blurRadius: 5, color: Color(0x33000000))
            ],
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.star,
                  size: 11, color: selected ? Colors.white : AppColors.accent),
              const SizedBox(width: 2),
              Text('${w.rating.toStringAsFixed(1)} · ${pkr(w.baseFee)}',
                  maxLines: 1,
                  style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: selected ? Colors.white : AppColors.text)),
            ]),
          ),
        ),
        Icon(Icons.location_on,
            size: selected ? 34 : 28,
            color: w.available ? AppColors.primary : Colors.grey),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_catInit) {
      _catInit = true;
      final fromHome = ref.read(selectedCategoryProvider);
      if (fromHome.isNotEmpty) _cat = fromHome;
      final loc = ref.read(selectedLocationProvider);
      if (loc != null) _centre = LatLng(loc.lat, loc.lng);
    }
    ref.listen(selectedLocationProvider, (_, loc) {
      if (loc == null) return;
      final ll = LatLng(loc.lat, loc.lng);
      setState(() => _centre = ll);
      _map.move(ll, 14.5);
    });
    final async =
        widget.debugWorkers != null ? null : ref.watch(workersProvider('All'));
    final connection = ref.watch(connectionStatusProvider);
    final real = widget.debugWorkers ?? async?.valueOrNull ?? const <Worker>[];
    final loading = async?.isLoading ?? false;
    // Demo only when there are genuinely zero real workers. A search or
    // category filter that matches no real worker shows "no match", never
    // demo rows mixed into the real list.
    final usingDemo = !loading && real.isEmpty;
    if (async?.hasError == true) {
      logLoadError('map workers', async!.error!);
    }
    final realWorkers = _filter(real);
    final demoWorkers = usingDemo
        ? _filter(demoWorkersNear(_centre.latitude, _centre.longitude))
        : const <Worker>[];
    final workers = usingDemo ? demoWorkers : realWorkers;
    final connected = async?.hasError == true
        ? false
        : (connection.valueOrNull?.isConnected ?? false);
    final loadErrorLabel = async?.hasError == true
        ? describeLoadError(async!.error!)
        : (!connected && (connection.valueOrNull?.detail.isNotEmpty ?? false)
            ? 'Code: ${connection.valueOrNull!.detail}'
            : null);
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(children: [
        Positioned.fill(
          child: FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: _centre,
              initialZoom: _zoom,
              minZoom: 5,
              maxZoom: 18,
              onPositionChanged: (camera, _) {
                _centre = camera.center;
                _zoom = camera.zoom;
              },
            ),
            children: [
              if (widget.showTiles)
                TileLayer(
                  urlTemplate: freeMapTileUrlTemplate,
                  userAgentPackageName: freeMapUserAgentPackageName,
                  maxNativeZoom: freeMapMaxNativeZoom,
                )
              else
                const ColoredBox(color: Color(0xFFE8F0E9)),
              CircleLayer(circles: [
                CircleMarker(
                    point: _centre,
                    radius: 2500,
                    useRadiusInMeter: true,
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderColor: AppColors.primary.withValues(alpha: 0.35),
                    borderStrokeWidth: 1.5),
              ]),
              MarkerLayer(markers: [
                // Blue my-location dot, shown only after a successful fix
                // at the reported position — never at the map centre.
                if (showCurrentLocationMarker(_myPosition))
                  Marker(
                    point: _myPosition!,
                    width: 76,
                    height: 76,
                    child: const CurrentLocationMarker(),
                  ),
                for (final w in workers)
                  if (w.lat != 0 || w.lng != 0)
                    Marker(
                        point: LatLng(w.lat, w.lng),
                        width: 118,
                        height: 58,
                        alignment: Alignment.topCenter,
                        child: _marker(w)),
              ]),
            ],
          ),
        ),
        // Floating search bar (Google Maps style)
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
            child: Column(children: [
              Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(28),
                child: TextField(
                  controller: _search,
                  focusNode: _searchFocus,
                  textInputAction: TextInputAction.search,
                  onChanged: (v) => setState(() => _query = v),
                  onSubmitted: _searchPlace,
                  decoration: InputDecoration(
                    hintText: 'Search here — area or service',
                    hintStyle: const TextStyle(fontSize: 14),
                    prefixIcon: const Icon(Icons.location_on,
                        color: AppColors.primary, size: 26),
                    suffixIcon: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(
                        icon: Icon(_query.isEmpty ? Icons.search : Icons.close,
                            color: AppColors.textSecondary),
                        tooltip: _query.isEmpty ? 'Search' : 'Clear search',
                        onPressed: () {
                          if (_query.isEmpty) {
                            _searchPlace(_search.text);
                          } else {
                            _search.clear();
                            setState(() => _query = '');
                          }
                        },
                      ),
                      GestureDetector(
                        onTap: () => context.go('/profile'),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: ListenableBuilder(
                            listenable: LocalProfile.instance,
                            builder: (_, __) => PhotoAvatar(
                                name: LocalProfile.instance.name,
                                photoBytes: LocalProfile.instance.photoBytes,
                                photoUrl: LocalProfile.instance.photoUrl,
                                radius: 16,
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white),
                          ),
                        ),
                      ),
                    ]),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: BorderSide.none),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide:
                            BorderSide(color: AppColors.primary, width: 1.6)),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Material(
                        elevation: 2,
                        borderRadius: BorderRadius.circular(19),
                        color: Colors.white,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(19),
                          onTap: () =>
                              context.push('/location-picker?returnTo=/search'),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 14),
                            child: Row(children: [
                              Icon(Icons.home_outlined, size: 18),
                              SizedBox(width: 6),
                              Text('Set home',
                                  style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600)),
                            ]),
                          ),
                        ),
                      ),
                    ),
                    for (final (name, icon) in [
                      ('All', Icons.grid_view),
                      for (final name
                          in (ref.watch(categoriesProvider).valueOrNull ??
                                  const <String>[])
                              .take(12))
                        (name, Icons.handyman_outlined),
                      if ((ref.watch(categoriesProvider).valueOrNull ??
                              const <String>[])
                          .isEmpty)
                        for (final c in fallbackCategories.take(8))
                          (c.name, Icons.handyman_outlined),
                      ('More', Icons.more_horiz),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Material(
                          elevation: 2,
                          borderRadius: BorderRadius.circular(19),
                          color: _cat == name ? AppColors.tint : Colors.white,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(19),
                            onTap: () {
                              if (name == 'More') {
                                context.push('/categories');
                                return;
                              }
                              setState(() {
                                _cat = name;
                                if (name != 'All') {
                                  ref
                                      .read(selectedCategoryProvider.notifier)
                                      .state = name;
                                }
                              });
                            },
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              child: Row(children: [
                                Icon(icon,
                                    size: 18,
                                    color: _cat == name
                                        ? AppColors.primary
                                        : AppColors.text),
                                const SizedBox(width: 6),
                                Text(name,
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: _cat == name
                                            ? AppColors.primaryPressed
                                            : AppColors.text)),
                              ]),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Wrap(spacing: 8, children: [
                FilterChip(
                    label: const Text('Available now'),
                    selected: _availableOnly,
                    onSelected: (v) => setState(() => _availableOnly = v)),
                FilterChip(
                    label: const Text('4★ & above'),
                    selected: _topRated,
                    onSelected: (v) => setState(() => _topRated = v)),
                FilterChip(
                    label: const Text('Under PKR 1,000'),
                    selected: _budget,
                    onSelected: (v) => setState(() => _budget = v)),
                if (_filtersActive)
                  ActionChip(
                      label: const Text('Clear filters'),
                      onPressed: _clearFilters),
              ]),
              if (usingDemo)
                const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                        padding: EdgeInsets.only(top: 8), child: DemoBadge())),
            ]),
          ),
        ),
        // Zoom card top-right below the chips. (No satellite/layers toggle:
        // the free OSM tile layer is the only basemap — see
        // docs/FREE_MAP_LOCATION.md.)
        Positioned(
          right: 14,
          top: MediaQuery.of(context).padding.top + 122,
          child: Column(children: [
            Material(
              elevation: 3,
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
              child: Column(children: [
                IconButton(
                    icon: const Icon(Icons.add),
                    tooltip: 'Zoom in',
                    onPressed: () =>
                        _map.move(_centre, (_zoom + 1).clamp(5, 18))),
                const Divider(height: 1, indent: 8, endIndent: 8),
                IconButton(
                    icon: const Icon(Icons.remove),
                    tooltip: 'Zoom out',
                    onPressed: () =>
                        _map.move(_centre, (_zoom - 1).clamp(5, 18))),
              ]),
            ),
          ]),
        ),
        // Right FAB stack above the sheet peek (reference layout): white
        // current-location rounded square, larger teal directions-style
        // action below it (Hunar: request a service).
        Positioned(
          right: 14,
          bottom: height * 0.22 + 16,
          child: Column(children: [
            Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(16),
              color: Colors.white,
              child: IconButton(
                iconSize: 28,
                icon: CurrentLocationIcon(
                    loading: _locating, color: AppColors.text),
                tooltip: 'Current location',
                onPressed: _locating ? null : _myLocation,
              ),
            ),
            const SizedBox(height: 12),
            Material(
              elevation: 5,
              borderRadius: BorderRadius.circular(18),
              color: const Color(0xFF0B7A75),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => context.push('/request/new'),
                child: const SizedBox(
                  width: 64,
                  height: 64,
                  child: Icon(Icons.directions, color: Colors.white, size: 32),
                ),
              ),
            ),
          ]),
        ),
        Positioned(
          left: 10,
          bottom: height * 0.22 + 6,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(6)),
            child: const Text(freeMapAttribution,
                style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
          ),
        ),
        if (_showSuggestions)
          Positioned(
            left: 14,
            right: 14,
            top: MediaQuery.of(context).padding.top + 76,
            child: SuggestionDropdown(
              query: _query,
              centre: _centre,
              onPlace: _goToPlace,
              onCurrentLocation: () {
                _searchFocus.unfocus();
                setState(() => _showSuggestions = false);
                _myLocation();
              },
              onService: (name) {
                _searchFocus.unfocus();
                setState(() {
                  _showSuggestions = false;
                  _cat = name;
                  _query = '';
                  _search.clear();
                });
                ref.read(selectedCategoryProvider.notifier).state = name;
              },
            ),
          ),
        // Draggable nearby-workers sheet, synced with the markers.
        DraggableScrollableSheet(
          initialChildSize: 0.34,
          minChildSize: 0.14,
          maxChildSize: 0.82,
          builder: (context, scrollController) => Container(
            decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                boxShadow: [
                  BoxShadow(blurRadius: 18, color: Color(0x26000000))
                ]),
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                Center(
                    child: Container(
                        width: 44,
                        height: 5,
                        decoration: BoxDecoration(
                            color: AppColors.border,
                            borderRadius: BorderRadius.circular(3)))),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                    child: Text(
                        _cat == 'All' ? 'Nearby workers' : '$_cat near you',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                  if (usingDemo) const DemoBadge(),
                  const SizedBox(width: 6),
                  Text('${workers.length}',
                      style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 10),
                if (loading)
                  const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()))
                else if (!usingDemo && realWorkers.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                        'No live workers match this search. Try another name or service.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondary)),
                  )
                else if (!usingDemo)
                  for (final w in realWorkers)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child:
                          WorkerCard(w: w, onRequest: () => _openWorkerCard(w)),
                    )
                else ...[
                  // Real state first, demo section below it (v5.1.8).
                  NoLiveWorkersCard(
                    compact: true,
                    connected: connected,
                    category: _cat,
                    errorLabel: loadErrorLabel,
                    onPostRequest: () => context.push('/request/new'),
                    onBecomeWorker: () => context.push('/worker/profile'),
                    onRetry: () {
                      ref.invalidate(connectionStatusProvider);
                      ref.invalidate(workersProvider('All'));
                    },
                  ),
                  const DemoSectionHeader(compact: true),
                  if (demoWorkers.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                          'No demo workers match this search. Try another name or service.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textSecondary)),
                    )
                  else
                    for (final w in demoWorkers)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: WorkerCard(
                            w: w, onRequest: () => _openWorkerCard(w)),
                      ),
                ],
                const SizedBox(height: 4),
                PrimaryButton(
                    label: 'Post a request',
                    onPressed: () {
                      if (_cat != 'All') {
                        ref.read(selectedCategoryProvider.notifier).state =
                            _cat;
                      }
                      context.push('/request/new');
                    }),
              ],
            ),
          ),
        ),
      ]),
      bottomNavigationBar: const CustomerNav(index: 1),
    );
  }
}
