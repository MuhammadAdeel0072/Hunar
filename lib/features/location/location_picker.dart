import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../core/data/providers.dart';
import '../../core/models/models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';

const _googleMapsConfigured =
    bool.fromEnvironment('GOOGLE_MAPS_CONFIGURED', defaultValue: false);

class _PlaceSuggestion {
  const _PlaceSuggestion({required this.label, required this.point});

  final String label;
  final LatLng point;
}

/// SCR-023 Location picker (open map-based selection, SRS CR-01 / FR-LOC-01..09).
/// Any point in Pakistan can be chosen. If no address exists (village), the pin is kept
/// and flagged "address unverified" (FR-LOC-06).
class LocationPickerScreen extends ConsumerStatefulWidget {
  const LocationPickerScreen({
    super.key,
    this.returnTo,
    this.workerMode = false,
    this.initialLocation,
  });
  final String? returnTo;
  final bool workerMode;
  final LocationPoint? initialLocation;
  @override
  ConsumerState<LocationPickerScreen> createState() => _LocationPickerState();
}

class _LocationPickerState extends ConsumerState<LocationPickerScreen> {
  static const _johar = LatLng(31.4697, 74.2728); // default Lahore, Johar Town
  GoogleMapController? _map;
  MapType _mapType = MapType.normal;
  LatLng _center = _johar;
  String _address = '', _area = '';
  bool _verified = true, _loading = false;
  bool _searching = false;
  bool _showCurrentLocation = false;
  double? _accuracy;
  final _search = TextEditingController(), _note = TextEditingController();
  List<_PlaceSuggestion> _searchResults = [];

  static const shortcuts = {
    'Johar Town': LatLng(31.4697, 74.2728),
    'DHA': LatLng(31.4800, 74.4000),
    'Gulberg': LatLng(31.5204, 74.3587),
    'F-7': LatLng(33.7215, 73.0540),
  };

  @override
  void initState() {
    super.initState();
    final saved = widget.workerMode
        ? widget.initialLocation
        : ref.read(selectedLocationProvider);
    if (saved != null) {
      _center = LatLng(saved.lat, saved.lng);
      _address = saved.address;
      _area = saved.areaLabel;
      _note.text = saved.landmark;
      _verified = saved.verified;
    }
  }

  @override
  void dispose() {
    _search.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _reverse() async {
    setState(() => _loading = true);
    try {
      final p =
          (await placemarkFromCoordinates(_center.latitude, _center.longitude))
              .first;
      final parts = [p.street, p.subLocality, p.locality]
          .where((e) => e != null && e.isNotEmpty)
          .toList();
      _address = parts.join(', ');
      _area = p.subLocality?.isNotEmpty == true
          ? p.subLocality!
          : (p.locality ?? '');
      _verified = _address.isNotEmpty;
    } catch (_) {
      _address = '';
      _area = '';
      _verified = false; // rural / unmapped area
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _searchPlace(String query) async {
    final q = query.trim();
    if (q.isEmpty || _searching) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _searching = true;
      _searchResults = [];
    });
    try {
      final address = q.toLowerCase().contains('pakistan') ? q : '$q, Pakistan';
      final locations = await locationFromAddress(address);
      final matches = locations
          .where((location) =>
              location.latitude >= 23.5 &&
              location.latitude <= 37.2 &&
              location.longitude >= 60.8 &&
              location.longitude <= 77.9)
          .take(5);
      final suggestions = await Future.wait(matches.map((location) async {
        final placemarks = await placemarkFromCoordinates(
            location.latitude, location.longitude);
        final placemark = placemarks.isEmpty ? null : placemarks.first;
        final parts = [
          placemark?.name,
          placemark?.street,
          placemark?.subLocality,
          placemark?.locality,
          placemark?.administrativeArea,
        ].whereType<String>().where((part) => part.trim().isNotEmpty).toSet();
        return _PlaceSuggestion(
          label: parts.isEmpty
              ? '${location.latitude.toStringAsFixed(5)}, ${location.longitude.toStringAsFixed(5)}'
              : parts.join(', '),
          point: LatLng(location.latitude, location.longitude),
        );
      }));
      if (!mounted) return;
      if (suggestions.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('No places found in Pakistan. Try another search.')));
        return;
      }
      setState(() => _searchResults = suggestions);
    } catch (error) {
      debugPrint('Place search failed: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Could not search this place. Please try again.')));
      }
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  void _selectSuggestion(_PlaceSuggestion suggestion) {
    setState(() {
      _search.text = suggestion.label;
      _searchResults = [];
    });
    _move(suggestion.point);
  }

  Future<void> _useGps() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text(
                  'Location permission denied. Search a place or move the pin.')));
        }
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
          locationSettings:
              const LocationSettings(accuracy: LocationAccuracy.high));
      if (!mounted) return;
      setState(() {
        _accuracy = pos.accuracy;
        _showCurrentLocation = true;
      });
      _move(LatLng(pos.latitude, pos.longitude));
    } catch (error) {
      debugPrint('Current location lookup failed: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'Could not get your location. Search for a place or move the map pin.')));
      }
    }
  }

  void _move(LatLng ll) {
    _map?.animateCamera(CameraUpdate.newLatLngZoom(ll, 16));
    _center = ll;
    _reverse();
  }

  void _toggleMapType() {
    setState(() {
      _mapType =
          _mapType == MapType.normal ? MapType.satellite : MapType.normal;
    });
  }

  void _confirm() {
    if (_accuracy != null && _accuracy! > 100) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'GPS accuracy is low. Please adjust the pin before confirming.')));
      _accuracy = null;
      return;
    }
    final point = LocationPoint(
        lat: _center.latitude,
        lng: _center.longitude,
        address: _address,
        areaLabel: _area,
        landmark: _note.text.trim(),
        verified: _verified);
    if (!widget.workerMode) {
      ref.read(selectedLocationProvider.notifier).state = point;
    }
    if (context.canPop()) {
      context.pop(point);
    } else {
      context.go(
        widget.returnTo ?? (widget.workerMode ? '/screen/37' : '/home'),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Column(children: [
          Expanded(
            child: Stack(children: [
              if (_googleMapsConfigured)
                GoogleMap(
                  initialCameraPosition:
                      CameraPosition(target: _center, zoom: 15),
                  mapType: _mapType,
                  minMaxZoomPreference: const MinMaxZoomPreference(4, 20),
                  cameraTargetBounds: CameraTargetBounds(LatLngBounds(
                      southwest: const LatLng(23.5, 60.8),
                      northeast: const LatLng(37.2, 77.9))),
                  myLocationEnabled: _showCurrentLocation,
                  myLocationButtonEnabled: false,
                  compassEnabled: true,
                  zoomControlsEnabled: false,
                  mapToolbarEnabled: false,
                  onMapCreated: (c) {
                    _map = c;
                    _reverse();
                  },
                  onCameraMove: (p) => _center = p.target,
                  onCameraIdle: _reverse,
                )
              else
                Container(
                  color: const Color(0xFFEAF3EE),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(32),
                  child:
                      const Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.map_outlined,
                        size: 52, color: AppColors.primary),
                    SizedBox(height: 12),
                    Text(
                        'Google map is unavailable until its Android Maps key is configured. You can still search for a place and choose a result.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 14)),
                  ]),
                ),
              // centre pin (the map moves under it)
              if (_googleMapsConfigured)
                const Center(
                    child: Padding(
                        padding: EdgeInsets.only(bottom: 36),
                        child: Icon(Icons.location_on,
                            size: 48, color: AppColors.primary))),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Material(
                          elevation: 5,
                          borderRadius: BorderRadius.circular(28),
                          child: TextField(
                            controller: _search,
                            textInputAction: TextInputAction.search,
                            onSubmitted: _searchPlace,
                            onChanged: (_) {
                              if (_searchResults.isNotEmpty) {
                                setState(() => _searchResults = []);
                              }
                            },
                            decoration: InputDecoration(
                                hintText: 'Search any place in Pakistan',
                                prefixIcon: RouteBackButton(
                                    fallbackLocation:
                                        widget.returnTo ?? '/home'),
                                suffixIcon: IconButton(
                                  tooltip: 'Search places',
                                  onPressed: _searching
                                      ? null
                                      : () => _searchPlace(_search.text),
                                  icon: _searching
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2))
                                      : const Icon(Icons.arrow_forward),
                                ),
                                contentPadding:
                                    const EdgeInsets.symmetric(vertical: 15),
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(28),
                                    borderSide: BorderSide.none)),
                          ),
                        ),
                        if (_searchResults.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Material(
                            elevation: 4,
                            borderRadius: BorderRadius.circular(16),
                            clipBehavior: Clip.antiAlias,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxHeight: 240),
                              child: ListView.separated(
                                shrinkWrap: true,
                                itemCount: _searchResults.length,
                                separatorBuilder: (_, __) =>
                                    const Divider(height: 1),
                                itemBuilder: (context, index) {
                                  final result = _searchResults[index];
                                  return ListTile(
                                    dense: true,
                                    leading: const Icon(Icons.location_on,
                                        color: AppColors.primary),
                                    title: Text(result.label,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis),
                                    onTap: () => _selectSuggestion(result),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 38,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              for (final e in shortcuts.entries)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ActionChip(
                                    avatar: const Icon(Icons.place_outlined,
                                        size: 17),
                                    label: Text(e.key),
                                    labelStyle: const TextStyle(
                                        fontWeight: FontWeight.w600),
                                    backgroundColor: Colors.white,
                                    side: BorderSide.none,
                                    elevation: 3,
                                    onPressed: () => _move(e.value),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ]),
                ),
              ),
              if (_googleMapsConfigured)
                Positioned(
                  top: 154,
                  right: 16,
                  child: Material(
                    color: Colors.white,
                    elevation: 4,
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: _mapType == MapType.normal
                          ? 'Satellite view'
                          : 'Map view',
                      onPressed: _toggleMapType,
                      icon: Icon(_mapType == MapType.normal
                          ? Icons.layers_outlined
                          : Icons.map_outlined),
                    ),
                  ),
                ),
              Positioned(
                  right: 16,
                  bottom: 16,
                  child: FloatingActionButton(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      onPressed: _useGps,
                      child: const Icon(Icons.my_location))),
              const Positioned(
                  left: 8,
                  bottom: 4,
                  child: Text('Map data © Google',
                      style: TextStyle(
                          fontSize: 10, color: AppColors.textSecondary))),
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
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDADCE0),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    Row(children: [
                      const Icon(Icons.place_outlined,
                          color: AppColors.primary),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text(
                              _loading
                                  ? 'Finding address…'
                                  : (_address.isEmpty
                                      ? 'Address not found. Your pin is saved.'
                                      : _address),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 15))),
                    ]),
                    if (!_verified)
                      const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Text(
                              'Marked as address unverified. Your request still works.',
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
