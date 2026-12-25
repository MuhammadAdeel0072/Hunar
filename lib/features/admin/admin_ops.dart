import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/ui_kit.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/widgets.dart';
import '../../core/data/audit.dart';
import '../../core/data/server_operations.dart';
import '../../core/data/journey_logic.dart' show notificationDocShape;
import 'admin_core.dart';
import '../../core/widgets/pull_to_refresh.dart';
import '../../core/data/request_details.dart';

/// Operations admin modules (v5.1.2): requests, bookings, locations,
/// announcements, review moderation, reports, reported chats, admin
/// accounts, audit log, system settings and analytics. Real
/// Firestore data only: friendly empty states, and genuine error
/// states with retry when a stream/query fails.

void _detailSheet(
    BuildContext context, String title, List<(String, String)> rows) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            for (final (label, value) in rows)
              if (value.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                            width: 128,
                            child: Text(label,
                                style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13))),
                        Expanded(child: Text(value)),
                      ]),
                ),
          ]),
    ),
  );
}

/// Consistent, left-aligned filter tabs shared by Admin bookings,
/// requests and announcements. Every tab has the same height and
/// padding, the selected tab is a solid green pill with white bold
/// text, and the row scrolls horizontally instead of overflowing or
/// wrapping unevenly on narrow screens.
class AdminFilterTabs extends StatelessWidget {
  const AdminFilterTabs({
    super.key,
    required this.filters,
    required this.selected,
    required this.onSelected,
  });

  final List<(String, String)> filters;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 44,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: filters.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final (value, label) = filters[index];
            final isSelected = selected == value;
            return Semantics(
              button: true,
              selected: isSelected,
              label: label,
              child: Material(
                color: isSelected ? AppColors.primary : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                  side: BorderSide(
                    color:
                        isSelected ? AppColors.primary : AppColors.borderStrong,
                  ),
                ),
                child: InkWell(
                  onTap: () => onSelected(value),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 72),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      label,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            isSelected ? FontWeight.w800 : FontWeight.w600,
                        color:
                            isSelected ? Colors.white : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
}

Widget _filterChips(List<(String, String)> filters, String selected,
        ValueChanged<String> onSelected) =>
    AdminFilterTabs(
        filters: filters, selected: selected, onSelected: onSelected);

// ------------------------------------------------------------ requests

class AdminRequestsScreen extends StatefulWidget {
  const AdminRequestsScreen({super.key});
  @override
  State<AdminRequestsScreen> createState() => _AdminRequestsState();
}

class _AdminRequestsState extends State<AdminRequestsScreen> {
  String _q = '';
  String _filter = 'all';
  int _retry = 0;

  static const _filters = [
    ('all', 'All'),
    ('open', 'Open'),
    ('booked', 'Booked'),
    ('completed', 'Completed'),
    ('cancelled', 'Cancelled'),
    ('expired', 'Expired'),
  ];

  bool _matches(Map<String, dynamic> m) {
    if (_filter != 'all' && m['status'] != _filter) return false;
    if (_q.isEmpty) return true;
    return '${m['category']} ${m['description']} ${m['status']}'
        .toLowerCase()
        .contains(_q.toLowerCase());
  }

  String _area(Map<String, dynamic> m) {
    final loc = m['location'];
    if (loc is Map) return adminStr(loc.cast<String, dynamic>(), 'areaLabel');
    return adminStr(m, 'areaLabel');
  }

  Widget _card(Map<String, dynamic> m) {
    final category = adminStr(m, 'category', 'Request');
    final status = adminStr(m, 'status', 'open');
    return Card(
      child: ListTile(
        title: Text('$category • ${budgetLabel(m)}',
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text([
          adminStr(m, 'description'),
          if (_area(m).isNotEmpty) _area(m),
          '${adminNum(m, 'offerCount').toInt()} ${adminNum(m, 'offerCount').toInt() == 1 ? 'offer' : 'offers'}',
          if (fmtAdminDate(m['createdAt']).isNotEmpty)
            fmtAdminDate(m['createdAt']),
        ].join('\n')),
        trailing: AdminStatusChip(status),
        onTap: () => _detailSheet(context, category, [
          ('Status', status),
          ('Description', adminStr(m, 'description')),
          ('Budget', budgetLabel(m)),
          ('When', scheduleLabel(m)),
          ('Area', _area(m)),
          ('Offers', '${adminNum(m, 'offerCount').toInt()}'),
          ('Customer ID', adminStr(m, 'customerId')),
          ('Created', fmtAdminDate(m['createdAt'])),
          ('Request ID', '${m['id']}'),
        ]),
      ),
    );
  }

  Widget _header() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          AdminSearchField(
              hint: 'Search by category or description',
              onChanged: (v) => setState(() => _q = v)),
          const SizedBox(height: 10),
          _filterChips(_filters, _filter, (v) => setState(() => _filter = v)),
        ]),
      );

  Widget _list(List<Map<String, dynamic>> rows) => HunarPullToRefresh(
      onRefresh: () async {
        if (mounted) setState(() {});
      },
      child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            _header(),
            if (rows.isEmpty)
              const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('No request matches this filter.',
                      textAlign: TextAlign.center)),
            for (final m in rows)
              Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: _card(m)),
          ]));

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'requests',
        builder: (context) => Scaffold(
          appBar: adminBar(context, 'Requests', showBack: true),
          body: !adminBackendReady
              ? AdminBackendUnavailable(onRetry: () => setState(() => _retry++))
              : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  key: ValueKey(_retry),
                  stream: FirebaseFirestore.instance
                      .collection('requests')
                      .orderBy('createdAt', descending: true)
                      .limit(100)
                      .snapshots(),
                  builder: (context, snap) {
                    if (snap.hasError) {
                      logLoadError('admin requests', snap.error!);
                      return AdminLoadError(
                          title: 'Could not load requests',
                          error: snap.error,
                          onRetry: () => setState(() => _retry++));
                    }
                    if (!snap.hasData) return const SkeletonList();
                    if (snap.data!.docs.isEmpty) {
                      return const FriendlyEmpty(
                        icon: Icons.assignment_outlined,
                        title: 'No requests yet',
                        subtitle:
                            'Customer requests will appear here as soon as they arrive.',
                      );
                    }
                    final rows = snap.data!.docs
                        .map((d) => {...d.data(), 'id': d.id})
                        .where(_matches)
                        .toList();
                    return _list(rows);
                  },
                ),
          bottomNavigationBar: const AdminNav(index: 4),
        ),
      );
}

// ------------------------------------------------------------ bookings

/// Admin booking list card: title + price on the top row, worker/date
/// below, then one aligned bottom row — status chip bottom-left and
/// actions bottom-right sharing the same right edge. Extra actions
/// (Force complete / Cancel) sit on their own right-aligned row so
/// nothing scatters or overflows on narrow screens.
Widget adminBookingCard({
  required Map<String, dynamic> booking,
  required String status,
  required VoidCallback onDetails,
  VoidCallback? onForceComplete,
  VoidCallback? onCancel,
  // Shows Force complete switched off, with this explanation.
  String? forceCompleteNote,
}) {
  final category = adminStr(booking, 'category', 'Booking');
  final date = fmtAdminDate(booking['createdAt']);
  // Compact action buttons: no default min-size/padding, so the text
  // itself defines the right edge and every action lines up.
  ButtonStyle actionStyle({Color? color, bool last = false}) =>
      TextButton.styleFrom(
        foregroundColor: color,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        // Last action has no right padding: its text ends flush with
        // the price's right edge.
        padding: EdgeInsets.fromLTRB(10, 6, last ? 0 : 10, 6),
        textStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
      );
  final hasExtraActions =
      onForceComplete != null || onCancel != null || forceCompleteNote != null;
  return Card(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              child: Text(category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700))),
          const SizedBox(width: 12),
          Text(pkr(adminNum(booking, 'agreedPrice')),
              maxLines: 1,
              softWrap: false,
              textAlign: TextAlign.right,
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 3),
        Text(
            'Worker: ${adminStr(booking, 'workerName', '—')}'
            '${date.isEmpty ? '' : ' • $date'}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                fontSize: 12.5, color: AppColors.textSecondary)),
        const SizedBox(height: 12),
        const Divider(height: 1),
        const SizedBox(height: 10),
        // Footer bar: status pinned left, Details pill pinned right.
        Row(children: [
          Flexible(child: AdminStatusChip(status)),
          const SizedBox(width: 8),
          const Spacer(),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999)),
              textStyle:
                  const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
            ),
            onPressed: onDetails,
            child: const Text('Details'),
          ),
        ]),
        if (hasExtraActions) ...[
          const SizedBox(height: 4),
          SizedBox(
              width: double.infinity,
              child: Wrap(alignment: WrapAlignment.end, children: [
                if (onForceComplete != null || forceCompleteNote != null)
                  TextButton(
                      style: actionStyle(last: onCancel == null),
                      onPressed: onForceComplete,
                      child: const Text('Force complete')),
                if (onCancel != null)
                  TextButton(
                      style: actionStyle(color: AppColors.danger, last: true),
                      onPressed: onCancel,
                      child: const Text('Cancel')),
              ])),
          if (forceCompleteNote != null)
            Text(forceCompleteNote,
                textAlign: TextAlign.right,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary)),
        ],
      ]),
    ),
  );
}

class AdminBookingsScreen extends StatefulWidget {
  const AdminBookingsScreen({super.key});
  @override
  State<AdminBookingsScreen> createState() => _AdminBookingsState();
}

class _AdminBookingsState extends State<AdminBookingsScreen> {
  String _q = '';
  String _filter = 'all';
  int _retry = 0;
  final Map<String, String> _statusOverride = {};

  static const _filters = [
    ('all', 'All'),
    ('booked', 'Booked'),
    ('on_the_way', 'On the way'),
    ('in_progress', 'In progress'),
    ('completed', 'Completed'),
    ('cancelled', 'Cancelled'),
  ];

  bool _matches(Map<String, dynamic> m) {
    if (_filter != 'all' && m['status'] != _filter) return false;
    if (_q.isEmpty) return true;
    return '${m['category']} ${m['workerName']} ${m['status']}'
        .toLowerCase()
        .contains(_q.toLowerCase());
  }

  Future<void> _action(Map<String, dynamic> m, String action) async {
    final label = action == 'cancel' ? 'Cancel booking' : 'Force complete';
    final reason = await promptReason(context,
        title: '$label?', hint: 'Enter a reason (kept in the record)');
    if (reason == null || !mounted) return;
    final newStatus = action == 'cancel' ? 'cancelled' : 'completed';
    if (!await ensureStepUp(context) || !mounted) return;
    setState(() => _statusOverride['${m['id']}'] = newStatus);
    final ok = await adminCall(context, 'adminBookingAction',
        {'bookingId': m['id'], 'action': action, 'reason': reason},
        doneMessage: 'Booking updated.');
    if (!ok && mounted) {
      setState(() => _statusOverride.remove('${m['id']}'));
    }
  }

  Widget _card(Map<String, dynamic> m) {
    final category = adminStr(m, 'category', 'Booking');
    final status =
        _statusOverride['${m['id']}'] ?? adminStr(m, 'status', 'booked');
    final active =
        status == 'booked' || status == 'on_the_way' || status == 'in_progress';
    final serverReady = criticalBackend == CriticalBackend.functions;
    return adminBookingCard(
      booking: m,
      status: status,
      onDetails: () => _detailSheet(context, category, [
        ('Status', status),
        ('Worker', adminStr(m, 'workerName')),
        ('Agreed price', pkr(adminNum(m, 'agreedPrice'))),
        ('Customer ID', adminStr(m, 'customerId')),
        ('Worker ID', adminStr(m, 'workerId')),
        ('Request ID', adminStr(m, 'requestId')),
        ('Created', fmtAdminDate(m['createdAt'])),
        ('Booking ID', '${m['id']}'),
      ]),
      onForceComplete:
          active && serverReady ? () => _action(m, 'forceComplete') : null,
      forceCompleteNote:
          active && !serverReady ? forceCompleteUnavailable : null,
      // Before acceptance nothing is reserved, so cancelling is safe.
      onCancel: active || status == 'awaiting_acceptance'
          ? () => _action(m, 'cancel')
          : null,
    );
  }

  Widget _list(List<Map<String, dynamic>> rows) => HunarPullToRefresh(
      onRefresh: () async {
        if (mounted) setState(() {});
      },
      child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AdminSearchField(
                        hint: 'Search by category or worker',
                        onChanged: (v) => setState(() => _q = v)),
                    const SizedBox(height: 10),
                    _filterChips(
                        _filters, _filter, (v) => setState(() => _filter = v)),
                  ]),
            ),
            if (rows.isEmpty)
              const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('No booking matches this filter.',
                      textAlign: TextAlign.center)),
            for (final m in rows)
              Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: _card(m)),
          ]));

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'bookings',
        builder: (context) => Scaffold(
          appBar: adminBar(context, 'Bookings', showBack: true),
          body: !adminBackendReady
              ? AdminBackendUnavailable(onRetry: () => setState(() => _retry++))
              : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  key: ValueKey(_retry),
                  stream: FirebaseFirestore.instance
                      .collection('bookings')
                      .orderBy('createdAt', descending: true)
                      .limit(100)
                      .snapshots(),
                  builder: (context, snap) {
                    if (snap.hasError) {
                      logLoadError('admin bookings', snap.error!);
                      return AdminLoadError(
                          title: 'Could not load bookings',
                          error: snap.error,
                          onRetry: () => setState(() => _retry++));
                    }
                    if (!snap.hasData) return const SkeletonList();
                    if (snap.data!.docs.isEmpty) {
                      return const FriendlyEmpty(
                        icon: Icons.event_available_outlined,
                        title: 'No bookings yet',
                        subtitle:
                            'Bookings will appear here as soon as they are created.',
                      );
                    }
                    final rows = snap.data!.docs
                        .map((d) => {...d.data(), 'id': d.id})
                        .where(_matches)
                        .toList();
                    return _list(rows);
                  },
                ),
          bottomNavigationBar: const AdminNav(index: 4),
        ),
      );
}

// ------------------------------------------------------------ locations

/// Popular areas / location shortcuts, stored as one settings doc:
/// `settings/popularAreas` = {areas: [{name, lat, lng, sortOrder}]}.
class AdminLocationsScreen extends StatefulWidget {
  const AdminLocationsScreen({super.key});
  @override
  State<AdminLocationsScreen> createState() => _AdminLocationsState();
}

class _AdminLocationsState extends State<AdminLocationsScreen> {
  List<AdminRow>? _areas;
  Object? _loadError;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    if (!adminBackendReady) {
      setState(() => _loading = false);
      return;
    }
    try {
      final doc = await FirebaseFirestore.instance
          .collection('settings')
          .doc('popularAreas')
          .get();
      final raw = doc.data()?['areas'];
      final areas = raw is List
          ? raw.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList()
          : <AdminRow>[];
      areas.sort((a, b) =>
          adminNum(a, 'sortOrder').compareTo(adminNum(b, 'sortOrder')));
      if (!mounted) return;
      setState(() {
        _areas = areas;
        _loading = false;
      });
    } catch (e) {
      logLoadError('admin locations', e);
      if (!mounted) return;
      setState(() {
        _areas = null;
        _loadError = e;
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    final areas = _areas!;
    for (var i = 0; i < areas.length; i++) {
      areas[i]['sortOrder'] = i + 1;
    }
    if (!adminBackendReady) {
      adminSnack(context,
          'Admin backend is not configured, so areas cannot be saved.');
      return;
    }
    if (!await ensureStepUp(context) || !mounted) return;
    try {
      await auditedWrite(
          FirebaseFirestore.instance.collection('settings').doc('popularAreas'),
          {
        'areas': [
          for (final a in areas)
            {
              'name': a['name'],
              'lat': a['lat'],
              'lng': a['lng'],
              'sortOrder': a['sortOrder'],
            }
        ],
        'updatedAt': FieldValue.serverTimestamp(),
      }, action: 'popular_areas_change');
      if (mounted) {
        adminSnack(context, 'Popular areas saved.');
      }
    } catch (e) {
      logLoadError('admin locations save', e);
      if (mounted) {
        adminSnack(
            context, 'Could not save. Check the server setup and permissions.');
      }
    }
  }

  Future<void> _edit([AdminRow? existing]) async {
    final name = TextEditingController(text: adminStr(existing, 'name'));
    final lat = TextEditingController(
        text: existing == null ? '' : '${adminNum(existing, 'lat')}');
    final lng = TextEditingController(
        text: existing == null ? '' : '${adminNum(existing, 'lng')}');
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(existing == null ? 'New popular area' : 'Edit area'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: name,
              decoration: const InputDecoration(
                  labelText: 'Area name', hintText: 'Johar Town, Lahore')),
          TextField(
              controller: lat,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Latitude')),
          TextField(
              controller: lng,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Longitude')),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Save')),
        ],
      ),
    );
    if (ok != true || name.text.trim().isEmpty || !mounted) return;
    setState(() {
      if (existing == null) {
        _areas!.add({
          'id': 'area-${DateTime.now().millisecondsSinceEpoch}',
          'name': name.text.trim(),
          'lat': double.tryParse(lat.text.trim()) ?? 0,
          'lng': double.tryParse(lng.text.trim()) ?? 0,
          'sortOrder': _areas!.length + 1,
        });
      } else {
        existing['name'] = name.text.trim();
        existing['lat'] = double.tryParse(lat.text.trim()) ?? existing['lat'];
        existing['lng'] = double.tryParse(lng.text.trim()) ?? existing['lng'];
      }
    });
    await _save();
  }

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'locations',
        builder: (context) => Scaffold(
          appBar: adminBar(context, 'Popular areas', showBack: true),
          body: _loading
              ? const Center(child: CircularProgressIndicator())
              : !adminBackendReady
                  ? AdminBackendUnavailable(onRetry: _load)
                  : _loadError != null
                      ? AdminLoadError(
                          title: 'Could not load popular areas',
                          error: _loadError,
                          onRetry: _load)
                      : ListView(
                          padding: const EdgeInsets.only(bottom: 16),
                          children: [
                              const Padding(
                                padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
                                child: Text(
                                    'These areas appear as shortcuts in location search. '
                                    'Use up/down to change the order.',
                                    style: TextStyle(
                                        color: AppColors.textSecondary)),
                              ),
                              if (_areas!.isEmpty)
                                const Padding(
                                    padding: EdgeInsets.all(24),
                                    child: Text(
                                        'No popular areas yet. Tap + to add the first one.',
                                        textAlign: TextAlign.center)),
                              for (var i = 0; i < _areas!.length; i++)
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 8, 16, 0),
                                  child: Card(
                                    child: ListTile(
                                      leading: const Icon(Icons.place_outlined,
                                          color: AppColors.primary),
                                      title: Text(adminStr(_areas![i], 'name'),
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700)),
                                      subtitle: Text(
                                          '${adminNum(_areas![i], 'lat')}, ${adminNum(_areas![i], 'lng')}'),
                                      trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                                icon: const Icon(
                                                    Icons.arrow_upward,
                                                    size: 19),
                                                visualDensity:
                                                    VisualDensity.compact,
                                                constraints:
                                                    const BoxConstraints(
                                                        minWidth: 32,
                                                        minHeight: 40),
                                                onPressed: i == 0
                                                    ? null
                                                    : () async {
                                                        setState(() {
                                                          final a = _areas!
                                                              .removeAt(i);
                                                          _areas!
                                                              .insert(i - 1, a);
                                                        });
                                                        await _save();
                                                      }),
                                            IconButton(
                                                icon: const Icon(
                                                    Icons.arrow_downward,
                                                    size: 19),
                                                visualDensity:
                                                    VisualDensity.compact,
                                                constraints:
                                                    const BoxConstraints(
                                                        minWidth: 32,
                                                        minHeight: 40),
                                                onPressed: i ==
                                                        _areas!.length - 1
                                                    ? null
                                                    : () async {
                                                        setState(() {
                                                          final a = _areas!
                                                              .removeAt(i);
                                                          _areas!
                                                              .insert(i + 1, a);
                                                        });
                                                        await _save();
                                                      }),
                                            PopupMenuButton<String>(
                                              icon: const Icon(Icons.more_vert,
                                                  size: 20),
                                              onSelected: (v) async {
                                                if (v == 'edit') {
                                                  await _edit(_areas![i]);
                                                } else if (v == 'delete' &&
                                                    await confirmAdminAction(
                                                        context,
                                                        title: 'Delete area?',
                                                        body:
                                                            '${adminStr(_areas![i], 'name')} will be removed from shortcuts.',
                                                        confirmLabel: 'Delete',
                                                        danger: true) &&
                                                    mounted) {
                                                  setState(() =>
                                                      _areas!.removeAt(i));
                                                  await _save();
                                                }
                                              },
                                              itemBuilder: (_) => const [
                                                PopupMenuItem(
                                                    value: 'edit',
                                                    child: Text('Edit area')),
                                                PopupMenuItem(
                                                    value: 'delete',
                                                    child: Text('Delete area')),
                                              ],
                                            ),
                                          ]),
                                    ),
                                  ),
                                ),
                            ]),
          floatingActionButton:
              !_loading && adminBackendReady && _loadError == null
                  ? FloatingActionButton(
                      onPressed: () => _edit(), child: const Icon(Icons.add))
                  : null,
          bottomNavigationBar: const AdminNav(index: 4),
        ),
      );
}

// ------------------------------------------------------------ announcements

/// Announcement limits enforced by firestore.rules (announcements +
/// notifications). Validated here so the admin gets a plain message
/// instead of a bare permission-denied from the rules.
const announcementTitleMax = 120;
const announcementBodyMax = 1000;

/// Plain-English validation error, or null when sendable.
String? announcementValidationError(String title, String body) {
  if (title.trim().isEmpty || body.trim().isEmpty) {
    return 'Enter both a title and a message.';
  }
  if (title.trim().length > announcementTitleMax) {
    return 'Title is too long. Keep it under $announcementTitleMax characters.';
  }
  if (body.trim().length > announcementBodyMax) {
    return 'Message is too long. Keep it under $announcementBodyMax characters.';
  }
  return null;
}

/// Recipients for an announcement segment. Suspended AND deleted
/// accounts are excluded: rules refuse a notification to either
/// (accountActive), and one such recipient in a batch denies the
/// whole batch, so nobody would receive the announcement.
List<String> announcementRecipients(
  Iterable<MapEntry<String, Map<String, dynamic>>> users, {
  required String segment,
  required String selfId,
}) {
  final role = switch (segment) {
    'customers' => 'customer',
    'workers' => 'worker',
    _ => null,
  };
  return [
    for (final e in users)
      if (e.key != selfId &&
          e.value['status'] != 'suspended' &&
          e.value['status'] != 'deleted' &&
          (role == null ||
              (e.value['roles'] is List &&
                  (e.value['roles'] as List).contains(role))))
        e.key,
  ];
}

/// Groups for announcement fan-out. Each notification is written as
/// its OWN request (never a Firestore batch): rules evaluate
/// typeBindingOk() plus get()/exists() recipient+announcement checks
/// per document, and a batch shares Firestore's per-request rules
/// access-call (20) and expression (1000) budgets across ALL its
/// documents — a batch to more than a handful of users is denied
/// wholesale with permission-denied even though every single
/// notification is rule-compliant on its own. Groups only bound
/// client concurrency; writes inside a group are independent, so one
/// bad recipient can no longer block delivery to everyone else.
List<List<String>> announcementFanoutGroups(List<String> recipients,
    {int concurrency = 10}) {
  return [
    for (var i = 0; i < recipients.length; i += concurrency)
      recipients.skip(i).take(concurrency).toList(),
  ];
}

/// Friendly wording for an announcement failure; never raw codes.
String announcementErrorMessage(Object e, {required bool saved}) {
  final code = e is FirebaseException ? e.code : '';
  if (code == 'permission-denied') {
    return saved
        ? 'Announcement was saved, but notifications could not be '
            'delivered. Your account may not have the announcements '
            'permission for this group. Ask the SuperAdmin to check '
            'your admin modules, refresh, and try again.'
        : 'You do not have permission to send announcements to this '
            'group. Ask the SuperAdmin to check your admin modules, '
            'refresh, and try again.';
  }
  return saved
      ? 'Announcement was saved, but notifications could not be '
          'delivered. Check your connection and try again.'
      : 'Could not send the announcement. Check your connection and try again.';
}

class AdminAnnouncementsScreen extends StatefulWidget {
  const AdminAnnouncementsScreen({super.key});
  @override
  State<AdminAnnouncementsScreen> createState() => _AdminAnnouncementsState();
}

class _AdminAnnouncementsState extends State<AdminAnnouncementsScreen> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  String _segment = 'all';
  bool _busy = false;

  Future<void> _send() async {
    final title = _title.text.trim();
    final body = _body.text.trim();
    final invalid = announcementValidationError(title, body);
    if (invalid != null) {
      adminSnack(context, invalid);
      return;
    }
    if (!adminBackendReady) {
      adminSnack(context,
          'Admin backend is not configured, so the announcement was not sent.');
      return;
    }
    if (!await confirmAdminAction(context,
            title: 'Send announcement?',
            body: 'Segment: $_segment\n$title\n\nThis will go to real users.',
            confirmLabel: 'Send') ||
        !mounted) {
      return;
    }
    // No step-up password for announcements: the admin is already in an
    // unlocked session (owner decision). Step-up stays on sensitive
    // wallet/settings/booking actions.
    setState(() => _busy = true);
    var saved = false;
    try {
      // Sent directly here (not via admin_core's adminSendAnnouncement)
      // so suspended/deleted recipients are filtered out: rules deny a
      // notification to them, and one in the batch denied the whole
      // fan-out with permission-denied. Rules still enforce the
      // announcements module on both writes.
      final db = FirebaseFirestore.instance;
      final me = FirebaseAuth.instance.currentUser?.uid ?? '';
      Query<Map<String, dynamic>> q = db.collection('users').limit(500);
      if (_segment == 'customers') {
        q = db
            .collection('users')
            .where('roles', arrayContains: 'customer')
            .limit(500);
      } else if (_segment == 'workers') {
        q = db
            .collection('users')
            .where('roles', arrayContains: 'worker')
            .limit(500);
      }
      final snap = await q.get();
      final recipients = announcementRecipients(
        snap.docs.map((d) => MapEntry(d.id, d.data())),
        segment: _segment,
        selfId: me,
      );
      final announcementRef = db.collection('announcements').doc();
      await auditedWrite(announcementRef, {
        'segment': _segment,
        'segmentValue': null,
        'title': title,
        'body': body,
        'sentBy': me,
        'sentCount': recipients.length,
        'createdAt': FieldValue.serverTimestamp(),
      }, action: 'announcement_send');
      saved = true;
      // Individual writes, NOT a batch (see announcementFanoutGroups):
      // a batch fan-out exceeds the rules access/expression budget
      // shared across the batch and is denied for everyone.
      var delivered = 0;
      Object? firstError;
      for (final group in announcementFanoutGroups(recipients)) {
        final results = await Future.wait(group.map((userId) async {
          try {
            await db.collection('notifications').doc().set(
                  notificationDocShape(
                    userId: userId,
                    senderId: me,
                    type: 'announcement',
                    title: title,
                    body: body,
                    announcementId: announcementRef.id,
                    createdAt: FieldValue.serverTimestamp(),
                  ),
                );
            return true;
          } catch (e) {
            firstError ??= e;
            return false;
          }
        }));
        delivered += results.where((ok) => ok).length;
      }
      if (recipients.isNotEmpty && delivered == 0) {
        throw firstError ??
            StateError('Announcement notifications were not delivered.');
      }
      if (mounted) {
        adminSnack(
            context,
            recipients.isEmpty
                ? 'Announcement saved. No active users in this group yet.'
                : delivered < recipients.length
                    ? 'Announcement sent to $delivered of '
                        '${recipients.length} users. '
                        '${recipients.length - delivered} could not be '
                        'delivered.'
                    : 'Announcement sent. It reached ${recipients.length} users.');
        _title.clear();
        _body.clear();
      }
    } catch (e) {
      logLoadError('admin announcement send', e);
      if (mounted) {
        adminSnack(context, announcementErrorMessage(e, saved: saved));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'announcements',
        builder: (context) => Scaffold(
          appBar: adminBar(context, 'Announcements', showBack: true),
          body: !adminBackendReady
              ? const AdminBackendUnavailable()
              : ListView(padding: const EdgeInsets.all(16), children: [
                  const Text('Who should receive it?',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 8),
                  _filterChips(const [
                    ('all', 'All users'),
                    ('customers', 'Customers'),
                    ('workers', 'Workers'),
                  ], _segment, (v) => setState(() => _segment = v)),
                  const SizedBox(height: 16),
                  LabeledField(
                      label: 'Title',
                      child: AppField(
                          controller: _title,
                          hint: 'Announcement title',
                          icon: Icons.campaign_outlined)),
                  const SizedBox(height: 12),
                  LabeledField(
                      label: 'Message',
                      child: AppField(
                          controller: _body,
                          hint: 'Enter a message',
                          maxLines: 4)),
                  const SizedBox(height: 16),
                  PrimaryButton(
                      label: 'Send announcement',
                      trailing: Icons.send_outlined,
                      loading: _busy,
                      onPressed: _busy ? null : _send),
                ]),
          bottomNavigationBar: const AdminNav(index: 4),
        ),
      );
}
