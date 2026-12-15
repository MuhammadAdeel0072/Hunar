import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../theme/app_colors.dart';
import '../widgets/states.dart';
import 'place_suggestions.dart';

/// Google-Maps-style suggestion dropdown shown directly under the floating
/// search pill (v5.1.1).
///
/// - Empty query: "Use my current location", the user's recents, and
///   caller-supplied [SuggestionDropdown.popularAreas] only (e.g. the
///   admin-configured `settings/popularAreas`); there is no hardcoded
///   "popular" list, so nothing is presented as popular by default.
/// - Typing (>=3 chars): debounced Nominatim place rows (pin icon, bold
///   name, grey address, distance right) plus visually distinct service
///   rows when the text matches a caller-supplied live category
///   ([SuggestionDropdown.serviceCategories]); no bundled categories.
/// - No results / offline: one plain row; manual pin drop always works.
class SuggestionDropdown extends StatefulWidget {
  const SuggestionDropdown({
    super.key,
    required this.query,
    required this.centre,
    required this.onPlace,
    required this.onCurrentLocation,
    this.onService,
    this.service,
    this.popularAreas = const {},
    this.serviceCategories = const [],
  });

  final String query;
  final LatLng centre;
  final void Function(PlaceSuggestion place) onPlace;
  final VoidCallback onCurrentLocation;
  final void Function(String category)? onService;

  /// Injectable for tests (mock HTTP; never hammer the live API in tests).
  final PlaceSuggestionService? service;

  /// Admin-configured shortcut areas supplied by the caller; empty by
  /// default, in which case no "Popular area" rows are shown.
  final Map<String, LatLng> popularAreas;

  /// Live category names supplied by the caller for service rows;
  /// empty by default, in which case no service rows are shown.
  final List<String> serviceCategories;

  @override
  State<SuggestionDropdown> createState() => _SuggestionDropdownState();
}

class _SuggestionDropdownState extends State<SuggestionDropdown> {
  late final PlaceSuggestionService _service =
      widget.service ?? PlaceSuggestionService();
  final _debouncer = SuggestionDebouncer();
  List<PlaceSuggestion> _results = const [];
  List<PlaceSuggestion> _recents = const [];
  bool _loading = false;
  bool _failed = false;
  bool _searched = false;

  @override
  void initState() {
    super.initState();
    RecentPlaces.load().then((r) {
      if (mounted) setState(() => _recents = r);
    });
    _schedule();
  }

  @override
  void didUpdateWidget(SuggestionDropdown old) {
    super.didUpdateWidget(old);
    if (old.query != widget.query) _schedule();
  }

  @override
  void dispose() {
    _debouncer.cancel();
    super.dispose();
  }

  void _schedule() {
    final q = widget.query.trim();
    if (q.length < 3) {
      _debouncer.cancel();
      setState(() {
        _results = const [];
        _loading = false;
        _failed = false;
        _searched = false;
      });
      return;
    }
    setState(() => _loading = true);
    _debouncer.run((generation) async {
      try {
        final results = await _service.search(q, widget.centre);
        if (!mounted || !_debouncer.isCurrent(generation)) return;
        setState(() {
          _results = results;
          _loading = false;
          _failed = false;
          _searched = true;
        });
      } catch (e) {
        logLoadError('place suggestions', e);
        if (!mounted || !_debouncer.isCurrent(generation)) return;
        setState(() {
          _results = const [];
          _loading = false;
          _failed = true;
          _searched = true;
        });
      }
    });
  }

  List<String> get _serviceMatches {
    final q = widget.query.trim().toLowerCase();
    if (q.length < 3 || widget.onService == null) return const [];
    return widget.serviceCategories
        .where((name) => name != 'More' && name.toLowerCase().contains(q))
        .toList();
  }

  Widget _row({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    String? trailing,
    required VoidCallback onTap,
  }) =>
      InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle),
              child: Icon(icon, size: 19, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14.5)),
                    if (subtitle != null && subtitle.isNotEmpty)
                      Text(subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 12.5, color: AppColors.textSecondary)),
                  ]),
            ),
            if (trailing != null)
              Text(trailing,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary)),
          ]),
        ),
      );

  String _distance(double? km) {
    if (km == null) return '';
    return km < 1 ? '${(km * 1000).round()} m' : '${km.toStringAsFixed(1)} km';
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.query.trim();
    final maxHeight = MediaQuery.of(context).size.height * 0.48;
    final rows = <Widget>[];

    if (q.length < 3) {
      rows.add(_row(
        icon: Icons.my_location,
        iconColor: const Color(0xFF1A73E8),
        title: 'Use my current location',
        subtitle: 'GPS location',
        onTap: widget.onCurrentLocation,
      ));
      for (final r in _recents) {
        rows.add(const Divider(height: 1, indent: 64));
        rows.add(_row(
          icon: Icons.history,
          iconColor: AppColors.textSecondary,
          title: r.name,
          subtitle: r.address,
          onTap: () => widget.onPlace(r),
        ));
      }
      for (final e in widget.popularAreas.entries) {
        rows.add(const Divider(height: 1, indent: 64));
        rows.add(_row(
          icon: Icons.place_outlined,
          iconColor: AppColors.primary,
          title: e.key,
          subtitle: 'Popular area',
          onTap: () => widget.onPlace(PlaceSuggestion(
              name: e.key.split(',').first, address: e.key, point: e.value)),
        ));
      }
    } else {
      for (final name in _serviceMatches) {
        rows.add(_row(
          icon: Icons.handyman_outlined,
          iconColor: AppColors.primary,
          title: name,
          subtitle: 'Service · View workers for this service',
          onTap: () => widget.onService!(name),
        ));
        rows.add(const Divider(height: 1, indent: 64));
      }
      if (_loading) {
        rows.add(const Padding(
          padding: EdgeInsets.all(18),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2.5)),
            SizedBox(width: 10),
            Flexible(
              child: Text('Searching for places…',
                  style: TextStyle(color: AppColors.textSecondary)),
            ),
          ]),
        ));
      } else if (_results.isEmpty && _searched) {
        rows.add(Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            const Icon(Icons.location_off_outlined,
                color: AppColors.textSecondary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _failed
                    ? 'Could not load places. Drop the pin on the map.'
                    : 'No place found. Drop the pin on the map.',
                style: const TextStyle(
                    color: AppColors.textSecondary, height: 1.35),
              ),
            ),
          ]),
        ));
      } else {
        for (var i = 0; i < _results.length; i++) {
          final r = _results[i];
          if (i > 0) rows.add(const Divider(height: 1, indent: 64));
          rows.add(_row(
            icon: Icons.place,
            iconColor: const Color(0xFF5F6368),
            title: r.name,
            subtitle: r.address,
            trailing: _distance(r.distanceKm),
            onTap: () {
              RecentPlaces.add(r);
              widget.onPlace(r);
            },
          ));
        }
      }
    }

    return Material(
      elevation: 6,
      borderRadius: BorderRadius.circular(18),
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SizedBox(
          width: double.infinity,
          child: SingleChildScrollView(child: Column(children: rows)),
        ),
      ),
    );
  }
}
