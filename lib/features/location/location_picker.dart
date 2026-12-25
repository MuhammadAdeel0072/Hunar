import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../core/data/providers.dart';
import '../../core/data/worker_private.dart';
import '../../core/location/free_map.dart';
import '../../core/location/place_suggestions.dart';
import '../../core/location/suggestion_dropdown.dart';
import '../../core/models/models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/widgets.dart';

/// SCR-023 Location picker (open map-based selection, SRS CR-01 / FR-LOC-01..09).
///
/// Real map tiles that render without a Google API key — OpenStreetMap
/// standard tiles via flutter_map (free pilot/light use, visible
/// attribution; see docs/FREE_MAP_LOCATION.md), Google-
/// Maps-style floating search bar, centre pin (map moves under it), zoom and
/// my-location controls. Any point in Pakistan can be chosen. If no address
/// exists (village), the pin is kept and flagged "address unverified"
/// (FR-LOC-06).
class LocationPickerScreen extends ConsumerStatefulWidget {
  const LocationPickerScreen(
      {super.key, this.returnTo, this.purpose, this.showTiles = true});
  final String? returnTo;

  /// 'workerBase' saves the point as the worker's base point.
  final String? purpose;

  /// Test hook: skip network tiles.
  final bool showTiles;
  @override
  ConsumerState<LocationPickerScreen> createState() => _LocationPickerState();
}

class _LocationPickerState extends ConsumerState<LocationPickerScreen> {
  static const _johar = LatLng(31.4697, 74.2728); // default Lahore, Johar Town
  final _map = MapController();
  LatLng _center = _johar;
  double _zoom = 15;
  String _address = '', _area = '';
  /// True once the person placed the pin: the starting point of the map
  /// is never saved as somebody's address.
  bool _chosen = false;
  bool _verified = true, _loading = false, _locating = false;
  LatLng? _myPosition; // set only after a successful GPS fix
  double? _accuracy;
  final _search = TextEditingController(), _note = TextEditingController(),
      _manual = TextEditingController();
  int _reverseGen = 0;
  final _searchFocus = FocusNode();
  bool _showSuggestions = false;
  String _query = '';


  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(() {
      if (mounted) setState(() => _showSuggestions = _searchFocus.hasFocus);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _reverse());
  }

  @override
  void dispose() {
    _search.dispose();
    _note.dispose();
    _manual.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _goToPlace(PlaceSuggestion place) {
    _searchFocus.unfocus();
    setState(() {
      _showSuggestions = false;
      _query = '';
      _search.clear();
      _address = place.address.isEmpty
          ? place.name
          : '${place.name}, ${place.address}';
      _area = place.name;
      _verified = true;
    });
    _chosen = true;
    _center = place.point;
    _map.move(place.point, 16);
  }

  Future<void> _reverse() async {
    final gen = ++_reverseGen;
    final point = _center;
    if (mounted) setState(() => _loading = true);
    // Nominatim first: platform geocoding is unavailable on web,
    // which previously produced "Address not found" for valid pins.
    final geo = await reverseGeocode(point);
    if (gen != _reverseGen) return; // stale: pin moved again
    if (geo != null) {
      _address = geo.address; _area = geo.area; _verified = true;
    } else {
      try {
        final pm = (await placemarkFromCoordinates(
                point.latitude, point.longitude)).first;
        if (gen != _reverseGen) return;
        _address = [pm.street, pm.subLocality, pm.locality]
            .where((e) => e != null && e.isNotEmpty).join(', ');
        _area = pm.subLocality?.isNotEmpty == true
            ? pm.subLocality! : (pm.locality ?? '');
        _verified = _address.isNotEmpty;
      } catch (_) {
        _address = ''; _area = ''; _verified = false;
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _searchPlace(String q) async {
    if (q.trim().isEmpty) return;
    try {
      final r = await locationFromAddress('$q, Pakistan');
      if (r.isEmpty) throw StateError('not found');
      _move(LatLng(r.first.latitude, r.first.longitude));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'Place not found. Move the pin on the map to choose a location.')));
      }
    }
  }

  /// One-shot current location: no background/continuous tracking, and the
  /// fix stays on-device (it only moves this picker). Every failure keeps
  /// the manual fallback — search or move the pin.
  Future<void> _useGps() async {
    if (_locating) return;
    setState(() => _locating = true);
    void show(CurrentLocationOutcome outcome) {
      final message = currentLocationMessage(outcome,
          manualFallback: 'Search for a place or move the pin.');
      if (message != null && mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    }

    try {
      final result = await fetchCurrentPosition();
      if (result.outcome != CurrentLocationOutcome.granted ||
          result.position == null) {
        show(result.outcome);
        return;
      }
      final pos = result.position!;
      _accuracy = pos.accuracy;
      final ll = LatLng(pos.latitude, pos.longitude);
      if (mounted) setState(() => _myPosition = ll);
      _move(ll);
    } catch (_) {
      show(CurrentLocationOutcome.failure);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _move(LatLng ll) {
    _chosen = true;
    _center = ll;
    _map.move(ll, 16);
    _reverse();
  }

  Future<void> _confirm() async {
    if (!_chosen) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Move the map, search, or use your current location first.')));
      return;
    }
    if (_accuracy != null && _accuracy! > 100) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'GPS accuracy is low. Place the pin on the exact spot and confirm.')));
      _accuracy = null;
      return;
    }
    final point = LocationPoint(
        lat: _center.latitude,
        lng: _center.longitude,
        address: resolveLocationAddress(geocoded: _address, manual: _manual.text),
        areaLabel: _area,
        landmark: _note.text.trim(),
        verified: _verified);
    ref.read(selectedLocationProvider.notifier).state = point;
    // Persist so the choice survives app restarts (best effort; demo/offline
    // use still works because the point is kept in app state).
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        if (widget.purpose == 'workerBase') {
          // The exact point is private; the profile gets a rounded one.
          await WorkerPrivate(uid).saveBase(
              lat: point.lat,
              lng: point.lng,
              areaLabel: point.areaLabel,
              // First save by someone who is becoming a professional.
              draft: {
                'displayName': '',
                'mainTrade': '',
                'status': 'draft',
                'available': false,
                'ratingAvg': 0,
                'reviewCount': 0,
                'ratingSum': 0,
                'baseFee': 0,
                'radiusKm': 10,
                'areaLabel': point.areaLabel,
                'bio': '',
                'feeStatus': 'unpaid',
                'createdAt': FieldValue.serverTimestamp(),
              });
        } else {
          // update() only: a merge-set could create a partial
          // profile document and block registration (v5.1.8).
          await FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .update({'savedLocation': point.toMap()});
        }
      }
    } catch (e) {
      logLoadError('save location', e);
      // A base point is required, so its failure must not look saved.
      if (widget.purpose == 'workerBase') {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('Your base point could not be saved. Check your '
                  'connection and try again.')));
        }
        return;
      }
    }
    if (!mounted) return;
    // Return to the screen that opened the picker when possible so
    // the back stack (and form state) survives (v5.1.5).
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(widget.returnTo ?? '/home');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Column(children: [
          Expanded(
            child: Stack(children: [
              Positioned.fill(
                child: FlutterMap(
                  mapController: _map,
                  options: MapOptions(
                    initialCenter: _johar,
                    initialZoom: _zoom,
                    minZoom: 5,
                    maxZoom: 18,
                    cameraConstraint: CameraConstraint.contain(
                        bounds: LatLngBounds(const LatLng(23.5, 60.8),
                            const LatLng(37.2, 77.9))),
                    onPositionChanged: (camera, hasGesture) {
                      _center = camera.center;
                      _zoom = camera.zoom;
                      if (hasGesture) _chosen = true;
                    },
                    onMapEvent: (event) {
                      if (event is MapEventMoveEnd) _reverse();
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
                    // Blue my-location dot, only after a successful fix;
                    // the centre pin remains the chosen point.
                    if (showCurrentLocationMarker(_myPosition))
                      MarkerLayer(markers: [
                        Marker(
                          point: _myPosition!,
                          width: 76,
                          height: 76,
                          child: const CurrentLocationMarker(),
                        ),
                      ]),
                  ],
                ),
              ),
              // Centre pin: the map moves under it (Google Maps style).
              const IgnorePointer(
                child: Center(
                    child: Padding(
                        padding: EdgeInsets.only(bottom: 40),
                        child: Icon(Icons.location_on,
                            size: 48, color: AppColors.primary))),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Material(
                            elevation: 4,
                            shape: const CircleBorder(),
                            color: Colors.white,
                            child: const AppBackButton(fallback: '/home'),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Material(
                              elevation: 4,
                              borderRadius: BorderRadius.circular(28),
                              child: TextField(
                                controller: _search,
                                focusNode: _searchFocus,
                                textInputAction: TextInputAction.search,
                                onChanged: (v) => setState(() => _query = v),
                                onSubmitted: _searchPlace,
                                decoration: InputDecoration(
                                    hintText: 'Search here — find a place',
                                    hintStyle: const TextStyle(fontSize: 13.5),
                                    prefixIcon: const Icon(Icons.location_on,
                                        color: AppColors.primary, size: 26),
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(28),
                                        borderSide: BorderSide.none),
                                    enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(28),
                                        borderSide: BorderSide.none),
                                    focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(28),
                                        borderSide: BorderSide(
                                            color: AppColors.primary,
                                            width: 1.6))),
                              ),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 36,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              for (final e in (ref.watch(popularAreasProvider).valueOrNull ?? const <String, LatLng>{}).entries)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ActionChip(
                                      label: Text(e.key),
                                      backgroundColor: Colors.white,
                                      elevation: 2,
                                      onPressed: () => _move(e.value)),
                                ),
                            ],
                          ),
                        ),
                      ]),
                ),
              ),
              Positioned(
                right: 14,
                bottom: 96,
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
                              _map.move(_center, (_zoom + 1).clamp(5, 18))),
                      const Divider(height: 1, indent: 8, endIndent: 8),
                      IconButton(
                          icon: const Icon(Icons.remove),
                          tooltip: 'Zoom out',
                          onPressed: () =>
                              _map.move(_center, (_zoom - 1).clamp(5, 18))),
                    ]),
                  ),
                ]),
              ),
              Positioned(
                  right: 14,
                  bottom: 16,
                  child: FloatingActionButton(
                      heroTag: 'pickerMyLocation',
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF1A73E8),
                      tooltip: 'Current location',
                      onPressed: _locating ? null : _useGps,
                      child: CurrentLocationIcon(
                          loading: _locating, color: const Color(0xFF1A73E8)))),
              Positioned(
                  left: 8,
                  bottom: 6,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(6)),
                    child: const Text(freeMapAttribution,
                        style: TextStyle(
                            fontSize: 10, color: AppColors.textSecondary)),
                  )),
              if (_showSuggestions)
                Positioned(
                  left: 12,
                  right: 12,
                  top: MediaQuery.of(context).padding.top + 76,
                  child: SuggestionDropdown(
                    query: _query,
                    centre: _center,
                    popularAreas: ref.watch(popularAreasProvider).valueOrNull ?? const {},
                    onPlace: _goToPlace,
                    onCurrentLocation: () {
                      _searchFocus.unfocus();
                      setState(() => _showSuggestions = false);
                      _useGps();
                    },
                  ),
                ),
            ]),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(blurRadius: 16, color: Color(0x1F000000))
                ]),
            child: SafeArea(
              top: false,
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.place_outlined,
                          color: AppColors.primary),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text(
                              _loading
                                  ? 'Finding address…'
                                  : (_address.isEmpty
                                      ? 'Pinned location selected '
                                          '(${_center.latitude.toStringAsFixed(5)}, '
                                          '${_center.longitude.toStringAsFixed(5)}). '
                                          'Enter the address manually below (optional).'
                                      : _address),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 15))),
                    ]),
                    if (!_verified && !_loading)
                      const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Text(
                              'The address will be marked unverified, but the request will still go through.',
                              style: TextStyle(
                                  fontSize: 12, color: AppColors.warning))),
                    if (_accuracy != null)
                      Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text('GPS accuracy: ${_accuracy!.round()} m',
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary))),
                    const SizedBox(height: 10),
                    if (_address.isEmpty && !_loading) ...[
                      TextField(
                          controller: _manual,
                          decoration: const InputDecoration(
                              hintText: 'Address (manual entry, optional)')),
                      const SizedBox(height: 10),
                    ],
                    TextField(
                        controller: _note,
                        decoration: const InputDecoration(
                            hintText: 'Landmark note (optional)')),
                    const SizedBox(height: 12),
                    PrimaryButton(
                        label: 'Confirm location', onPressed: _confirm),
                  ]),
            ),
          ),
        ]),
      );
}
