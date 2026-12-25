import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/providers.dart';
import '../../core/data/request_details.dart';
import '../../core/data/request_options.dart';
import '../../core/models/models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/ui_kit.dart';
import '../../core/widgets/widgets.dart';
import 'request_screens.dart' show RequestRepository;
import 'schedule_editor.dart';

Widget _step(int step, String label) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.lg),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Step $step of 3 • $label', style: AppType.caption),
        const SizedBox(height: 6),
        StepBar(current: step, total: 3),
      ]),
    );

Widget _heading(String text) => Padding(
    padding: const EdgeInsets.only(top: AppSpace.lg, bottom: AppSpace.sm),
    child: Text(text, style: AppType.bodyStrong));

/// SCR-042 New request, step 1: trade, service, problem, place and time
/// (FR-CUS-009, FR-CUS-013). Nothing is chosen for the customer.
class CreateRequestScreen extends ConsumerStatefulWidget {
  const CreateRequestScreen({super.key, this.targeted = false});

  /// True only when entered from a specific worker's profile/map
  /// card. A generic entry clears any stale targeted worker left
  /// in the draft by an abandoned targeted flow.
  final bool targeted;
  @override
  ConsumerState<CreateRequestScreen> createState() => _CreateState();
}

class _CreateState extends ConsumerState<CreateRequestScreen> {
  final _desc = TextEditingController();
  String _service = '';
  DateTime? _from;
  int _hours = 2;

  /// Messages appear after the first attempt to continue.
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    if (!widget.targeted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final draft = ref.read(requestDraftProvider);
        if (draft.isTargeted) {
          ref.read(requestDraftProvider.notifier).state = draft.clearedTarget();
        }
      });
    }
  }

  @override
  void dispose() {
    _desc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final picked = ref.watch(selectedCategoryProvider);
    final category = picked == 'All' ? '' : picked;
    // Options belong to the chosen trade; a pick from a previous
    // trade never carries over.
    final live = ref.watch(categorySubOptionsProvider).valueOrNull;
    final key = category.trim().toLowerCase();
    final services = category.isEmpty
        ? const <String>[]
        : live == null
            ? requestOptionsForCategory(category)
            : resolveRequestOptions(category, live[key],
                hasStoredField: live[key] != null);
    final service = services.contains(_service) ? _service : '';
    final place = ref.watch(selectedLocationProvider);
    final errors = requestDetailErrors(
        category: category,
        service: service,
        description: _desc.text,
        location: place);
    final timeError = scheduleError(_from, DateTime.now());
    if (timeError != null) errors['time'] = timeError;
    Widget error(String field) => _checked && errors[field] != null
        ? Padding(
            padding: const EdgeInsets.only(top: AppSpace.xs),
            child: Text(errors[field]!,
                style: const TextStyle(color: AppColors.dangerText)))
        : const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(
          leading: const AppBackButton(fallback: '/requests'),
          title: const Text('New request')),
      body: ListView(padding: AppSpace.page, children: [
        _step(1, 'Details'),
        Card(
            child: ListTile(
                title: Text(category.isEmpty ? 'Choose a trade' : category,
                    style: AppType.bodyStrong),
                trailing: Text(category.isEmpty ? 'Choose' : 'Change',
                    style: const TextStyle(
                        color: AppColors.primary, fontWeight: FontWeight.w700)),
                onTap: () => context.push('/categories'))),
        error('category'),
        if (category.isNotEmpty) ...[
          _heading('What do you need?'),
          DropdownButtonFormField<String>(
            // Keyed by trade so changing it clears the choice.
            key: ValueKey('what-do-you-need-$category-${services.join('|')}'),
            initialValue: service.isEmpty ? null : service,
            isExpanded: true,
            hint: const Text('Choose the service or problem'),
            icon:
                const Icon(Icons.keyboard_arrow_down, color: AppColors.primary),
            items: [
              for (final s in services)
                DropdownMenuItem(value: s, child: Text(s)),
            ],
            onChanged: (v) => setState(() => _service = v ?? ''),
          ),
          error('service'),
        ],
        _heading('Describe the problem'),
        TextField(
            controller: _desc,
            minLines: 4,
            maxLines: 8,
            maxLength: 3000,
            onChanged: (_) {
              if (_checked) setState(() {});
            },
            decoration: const InputDecoration(
                helperMaxLines: 3,
                helperText: 'Say what is wrong, when it started, and the '
                    'brand or size. Do not write your address or phone '
                    'number here.',
                hintText: 'Mention brand, size and when it started')),
        error('description'),
        _heading('Where'),
        Card(
          child: ListTile(
            leading: const Icon(Icons.place_outlined, color: AppColors.primary),
            title: Text(
                place == null
                    ? 'Choose job location'
                    : place.address.isNotEmpty
                        ? place.address
                        : 'Point on the map',
                style: AppType.bodyStrong),
            trailing: Text(place == null ? 'Choose' : 'Change',
                style: const TextStyle(
                    color: AppColors.primary, fontWeight: FontWeight.w600)),
            onTap: () => context.push(
                '/location-picker?returnTo=${Uri.encodeComponent(widget.targeted ? '/request/new?targeted=1' : '/request/new')}'),
          ),
        ),
        error('location'),
        _heading('When'),
        ScheduleEditor(
            from: _from,
            hours: _hours,
            onChanged: (from, hours) => setState(() {
                  _from = from;
                  _hours = hours;
                })),
        error('time'),
      ]),
      bottomNavigationBar: BottomBarButton(
          child: PrimaryButton(
              label: 'Continue',
              trailing: Icons.arrow_forward,
              onPressed: () {
                if (errors.isNotEmpty) {
                  setState(() => _checked = true);
                  showAppMessage(context, errors.values.first);
                  return;
                }
                final draft = ref.read(requestDraftProvider);
                ref.read(requestDraftProvider.notifier).state = RequestDraft(
                    category: category,
                    subService: service,
                    description: _desc.text.trim(),
                    location: place,
                    price: draft.price,
                    scheduledAt: _from,
                    windowHours: _hours,
                    targetWorkerId: draft.targetWorkerId);
                context.push('/request/price');
              })),
    );
  }
}

/// SCR-046 Step 2: an optional budget. Guidance is shown only when
/// staff configured it for this service (FR-CUS-017).
class PriceScreen extends ConsumerStatefulWidget {
  const PriceScreen({super.key});
  @override
  ConsumerState<PriceScreen> createState() => _PriceState();
}

class _PriceState extends ConsumerState<PriceScreen> {
  late final _budget = TextEditingController(
      text: '${ref.read(requestDraftProvider).price ?? ''}');
  String? _error;

  @override
  void dispose() {
    _budget.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(requestDraftProvider);
    final categories = ref.watch(categoryDataProvider).valueOrNull;
    final guide = priceGuideFor(categories?[draft.category.toLowerCase()],
        draft.subService, DateTime.now());
    return Scaffold(
      appBar: AppBar(
          leading: const AppBackButton(fallback: '/request/new'),
          title: const Text('New request')),
      body: ListView(padding: AppSpace.page, children: [
        _step(2, 'Budget'),
        const Text('Do you have a budget?', style: AppType.title),
        const SizedBox(height: AppSpace.sm),
        const Text(
            'You can leave this blank. Professionals send their own prices, '
            'and you choose.',
            style: AppType.body),
        const SizedBox(height: AppSpace.lg),
        TextField(
          controller: _budget,
          keyboardType: TextInputType.number,
          onChanged: (_) => setState(() => _error = null),
          decoration: InputDecoration(
              labelText: 'Budget (optional)',
              prefixText: 'Rs. ',
              errorText: _error,
              errorMaxLines: 2),
        ),
        if (guide != null) ...[
          const SizedBox(height: AppSpace.lg),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline, color: AppColors.primary),
              title: Text('Usual price: ${guide.label}',
                  style: AppType.bodyStrong),
              subtitle: const Text(
                  'A guide only. The final price depends on the work.'),
            ),
          ),
        ],
      ]),
      bottomNavigationBar: BottomBarButton(
          child: PrimaryButton(
              label: 'Review request',
              trailing: Icons.arrow_forward,
              onPressed: () {
                final b = parseBudget(_budget.text);
                if (b.error != null) {
                  setState(() => _error = b.error);
                  return;
                }
                ref.read(requestDraftProvider.notifier).state =
                    draft.withPrice(b.value);
                context.push('/request/review');
              })),
    );
  }
}

/// Step 3: check everything, then publish (FR-CUS-018).
class ReviewRequestScreen extends ConsumerStatefulWidget {
  const ReviewRequestScreen({super.key, this.publish});

  /// Test hook; publishes with [RequestRepository] otherwise.
  final Future<String> Function(RequestDraft draft)? publish;
  @override
  ConsumerState<ReviewRequestScreen> createState() => _ReviewState();
}

class _ReviewState extends ConsumerState<ReviewRequestScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _publish(RequestDraft draft) async {
    final late = scheduleError(draft.scheduledAt, DateTime.now());
    if (late != null) {
      setState(() => _error = '$late Go back to change it.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final id = await (widget.publish ?? RequestRepository().create)(draft);
      // Published: the draft (incl. any targeted worker) must not
      // leak into the next request.
      ref.read(requestDraftProvider.notifier).state = const RequestDraft();
      if (mounted) context.go('/request/waiting/$id');
    } catch (e) {
      logLoadError('create request', e);
      if (mounted) {
        setState(() => _error = 'Request could not be published. Nothing was '
            'sent. Check your connection and try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(requestDraftProvider);
    final place = d.location;
    Widget row(IconData icon, String label, String value) => ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(label, style: AppType.caption),
        subtitle: Text(value, style: AppType.body));
    return Scaffold(
      appBar: AppBar(
          leading: const AppBackButton(fallback: '/request/price'),
          title: const Text('New request')),
      body: ListView(padding: AppSpace.page, children: [
        _step(3, 'Review'),
        if (place == null)
          const Text('This request is not complete. Go back and add the '
              'missing details.')
        else ...[
          Card(
              child: Column(children: [
            row(Icons.handyman_outlined, 'Service',
                '${d.category} • ${d.subService}'),
            row(Icons.notes_outlined, 'Problem', d.description),
            row(Icons.schedule_outlined, 'When',
                scheduleLabel(scheduleFields(d.scheduledAt, d.windowHours))),
            row(Icons.payments_outlined, 'Budget',
                budgetLabel({'proposedPrice': d.price})),
            row(
                Icons.place_outlined,
                'Address',
                [place.address, if (place.landmark.isNotEmpty) place.landmark]
                    .where((e) => e.isNotEmpty)
                    .join('\n')),
          ])),
          const SizedBox(height: AppSpace.lg),
          Card(
            color: AppColors.tint,
            child: ListTile(
              leading: const Icon(Icons.lock_outline, color: AppColors.primary),
              title: const Text('Your address stays private',
                  style: AppType.bodyStrong),
              subtitle: Text(
                  'Matched professionals see only the approximate area'
                  '${place.areaLabel.isEmpty ? '' : ' (${place.areaLabel})'}. '
                  'The professional you choose sees your address after they '
                  'accept the booking.'),
            ),
          ),
        ],
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.lg),
            child: Text(_error!,
                style: const TextStyle(color: AppColors.dangerText)),
          ),
      ]),
      bottomNavigationBar: BottomBarButton(
          child: PrimaryButton(
              label: 'Publish request',
              loading: _busy,
              onPressed: _busy || place == null ? null : () => _publish(d))),
    );
  }
}
