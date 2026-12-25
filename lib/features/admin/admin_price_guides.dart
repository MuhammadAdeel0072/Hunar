import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../core/data/request_details.dart';
import '../../core/data/request_options.dart';
import '../../core/widgets/states.dart';
import '../../core/data/audit.dart';
import 'admin_core.dart';

/// Indicative price range for each service of a trade, from a chosen
/// date (FR-ADM-012). A service without one shows nothing to customers.
class AdminPriceGuidesScreen extends StatefulWidget {
  const AdminPriceGuidesScreen(
      {super.key, required this.categoryId, required this.category, this.save});
  final String categoryId;
  final Map<String, dynamic> category;

  /// Test hook; saves to Firestore otherwise.
  final Future<void> Function(Map<String, dynamic> guides)? save;
  @override
  State<AdminPriceGuidesScreen> createState() => _AdminPriceGuidesState();
}

class _AdminPriceGuidesState extends State<AdminPriceGuidesScreen> {
  late Map<String, dynamic> _guides = {
    ...?(widget.category['priceGuides'] as Map?)?.cast<String, dynamic>()
  };

  String get _name => '${widget.category['name'] ?? ''}';

  Future<void> _store(String service, Map<String, dynamic>? guide) async {
    final next = {..._guides}..remove(service);
    if (guide != null) next[service] = guide;
    try {
      if (widget.save != null) {
        await widget.save!(next);
      } else {
        if (!await ensureStepUp(context) || !mounted) return;
        await auditedWrite(
            FirebaseFirestore.instance
                .collection('categories')
                .doc(widget.categoryId),
            {'priceGuides': next},
            action:
                guide == null ? 'price_guide_removed' : 'price_guide_changed',
            details: {
              'service': service,
              if (guide != null) ...{
                'minPkr': guide['minPkr'],
                'maxPkr': guide['maxPkr'],
              },
            },
            // Replaces the map, so a removed guide really goes away.
            update: true);
      }
      if (!mounted) return;
      setState(() => _guides = next);
      adminSnack(context, 'Price guide saved.');
    } catch (e) {
      logLoadError('price guide', e);
      if (mounted) adminSnack(context, friendlyAdminError(e));
    }
  }

  Future<void> _edit(String service) async {
    final current = _guides[service] as Map?;
    final min = TextEditingController(text: '${current?['minPkr'] ?? ''}');
    final max = TextEditingController(text: '${current?['maxPkr'] ?? ''}');
    final unit =
        TextEditingController(text: '${current?['unit'] ?? 'per visit'}');
    var from = (current?['from'] as Timestamp?)?.toDate() ?? DateTime.now();
    String? error;
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (dialog, set) => AlertDialog(
          title: Text(service),
          scrollable: true,
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            for (final (c, label) in [
              (min, 'Lowest price (Rs.)'),
              (max, 'Highest price (Rs.)')
            ])
              TextField(
                  controller: c,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: label)),
            TextField(
                controller: unit,
                maxLength: 30,
                decoration:
                    const InputDecoration(labelText: 'What the price is for')),
            ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Show from'),
                subtitle: Text('${from.day}/${from.month}/${from.year}'),
                trailing: const Icon(Icons.calendar_month_outlined),
                onTap: () async {
                  final d = await showDatePicker(
                      context: dialog,
                      initialDate: from,
                      firstDate: DateTime(2026),
                      lastDate: DateTime.now().add(const Duration(days: 365)));
                  if (d != null) set(() => from = d);
                }),
            if (error != null)
              Text(error!, style: const TextStyle(color: Colors.red)),
          ]),
          actions: [
            if (current != null)
              TextButton(
                  onPressed: () => Navigator.pop(dialog, const <String, dynamic>{}),
                  child: const Text('Remove')),
            TextButton(
                onPressed: () => Navigator.pop(dialog),
                child: const Text('Cancel')),
            FilledButton(
                onPressed: () {
                  final e = priceGuideError(min.text, max.text, unit.text);
                  if (e != null) return set(() => error = e);
                  Navigator.pop(dialog, {
                    'service': service,
                    'minPkr': int.parse(min.text.trim()),
                    'maxPkr': int.parse(max.text.trim()),
                    'unit': unit.text.trim(),
                    'from': Timestamp.fromDate(from),
                  });
                },
                child: const Text('Save')),
          ],
        ),
      ),
    );
    if (result == null || !mounted) return;
    await _store(service, result.isEmpty ? null : result);
  }

  @override
  Widget build(BuildContext context) {
    final services = resolveRequestOptions(_name, widget.category['subOptions'],
        hasStoredField: widget.category.containsKey('subOptions'));
    return Scaffold(
      appBar: AppBar(title: Text('$_name price guide')),
      body: ListView(children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text('Customers see these ranges as a guide when they set a '
              'budget. A service without a range shows nothing.'),
        ),
        for (final s in services)
          ListTile(
            title: Text(s),
            subtitle: Text(_label(s)),
            trailing: const Icon(Icons.edit_outlined),
            onTap: () => _edit(s),
          ),
      ]),
    );
  }

  String _label(String service) {
    final all = {'priceGuides': _guides};
    final active = priceGuideFor(all, service, DateTime.now());
    if (active != null) return active.label;
    final later = priceGuideFor(all, service, DateTime(9999));
    if (later == null) return 'Not set';
    final from = ((_guides[service] as Map)['from'] as Timestamp).toDate();
    return '${later.label}, from ${from.day}/${from.month}/${from.year}';
  }
}
