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

/// SCR-023 Location picker (open map-based selection, SRS CR-01 / FR-LOC-01..09).
/// Any point in Pakistan can be chosen. If no address exists (village), the pin is kept
/// and flagged "address unverified" (FR-LOC-06).
class LocationPickerScreen extends ConsumerStatefulWidget {
  const LocationPickerScreen({super.key, this.returnTo});
  final String? returnTo;
  @override
  ConsumerState<LocationPickerScreen> createState() => _LocationPickerState();
}

class _LocationPickerState extends ConsumerState<LocationPickerScreen> {
  static const _johar = LatLng(31.4697, 74.2728); // default Lahore, Johar Town
  GoogleMapController? _map;
  LatLng _center = _johar;
  String _address = '', _area = '';
  bool _verified = true, _loading = false;
  double? _accuracy;
  final _search = TextEditingController(), _note = TextEditingController();

  static const shortcuts = {
    'Johar Town': LatLng(31.4697, 74.2728),
    'DHA': LatLng(31.4800, 74.4000),
    'Gulberg': LatLng(31.5204, 74.3587),
    'F-7': LatLng(33.7215, 73.0540),
  };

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

  Future<void> _searchPlace(String q) async {
    if (q.trim().isEmpty) return;
    try {
      final r = await locationFromAddress('$q, Pakistan');
      if (r.isEmpty) return;
      _move(LatLng(r.first.latitude, r.first.longitude));
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content:
                Text('Place not found. Move the pin on the map instead.')));
    }
  }

  Future<void> _useGps() async {
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied)
      perm = await Geolocator.requestPermission();
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'Location permission denied. Search a place or move the pin.')));
      return;
    }
    final pos = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.high));
    _accuracy = pos.accuracy;
    _move(LatLng(pos.latitude, pos.longitude));
  }

  void _move(LatLng ll) {
    _map?.animateCamera(CameraUpdate.newLatLngZoom(ll, 16));
    _center = ll;
    _reverse();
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
    ref.read(selectedLocationProvider.notifier).state = point;
    context.go(widget.returnTo ?? '/home');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Column(children: [
          Expanded(
            child: Stack(children: [
              if (_googleMapsConfigured)
                GoogleMap(
                  initialCameraPosition:
                      const CameraPosition(target: _johar, zoom: 15),
                  minMaxZoomPreference: const MinMaxZoomPreference(4, 20),
                  cameraTargetBounds: CameraTargetBounds(LatLngBounds(
                      southwest: const LatLng(23.5, 60.8),
                      northeast: const LatLng(37.2, 77.9))),
                  myLocationEnabled: false,
                  myLocationButtonEnabled: false,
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
                        'Map is not configured yet. Search for a place or choose a saved area below.',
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
                          elevation: 3,
                          borderRadius: BorderRadius.circular(26),
                          child: TextField(
                            controller: _search,
                            textInputAction: TextInputAction.search,
                            onSubmitted: _searchPlace,
                            decoration: InputDecoration(
                                hintText: 'Search any place in Pakistan',
                                prefixIcon: const Icon(Icons.search),
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(26),
                                    borderSide: BorderSide.none)),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(spacing: 8, children: [
                          for (final e in shortcuts.entries)
                            ActionChip(
                                label: Text(e.key),
                                backgroundColor: Colors.white,
                                elevation: 2,
                                onPressed: () => _move(e.value)),
                        ]),
                      ]),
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
