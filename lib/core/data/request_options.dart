/// Category-specific "What do you need?" options for a new request.
///
/// Categories are admin-managed names, so match by keyword (same
/// approach as category icons): a renamed trade like "Home Cook" or
/// "AC Technician" still gets its related options, and an unknown
/// custom category falls back to the generic list instead of showing
/// another trade's work. The chosen label is saved as the request's
/// `subService`, exactly as before.
const genericRequestOptions = <String>[
  'General work',
  'Repair',
  'Installation',
  'Maintenance',
  'Urgent / today',
];

List<String> requestOptionsForCategory(String category) =>
    _hardcodedOptionsForCategory(category) ?? genericRequestOptions;

List<String>? _hardcodedOptionsForCategory(String category) {
  final n = category.trim().toLowerCase();
  bool has(List<String> keys) => keys.any(n.contains);

  if (has(['cook', 'chef', 'food', 'cater', 'kitchen'])) {
    return const [
      'Daily home cooking',
      'Event / party cooking',
      'Weekly meal prep',
      'Special dish / dawat',
      'Urgent / today',
      'Other',
    ];
  }
  if (has(['paint'])) {
    return const [
      'Full home paint',
      'Single room paint',
      'Wall repair + paint',
      'Exterior paint',
      'Urgent / today',
      'Other',
    ];
  }
  if (has(['electric'])) {
    return const [
      'Wiring / short circuit',
      'Fan / light installation',
      'Switch / socket repair',
      'UPS / inverter',
      'Urgent / today',
      'Other',
    ];
  }
  if (has(['plumb', 'pipe', 'sanitary'])) {
    return const [
      'Leakage repair',
      'Blocked drain',
      'Tap / shower fitting',
      'New pipe installation',
      'Urgent / today',
      'Other',
    ];
  }
  if (has(['ac ', 'a/c', 'air condition', 'hvac', 'refriger', 'fridge']) ||
      n == 'ac') {
    return const [
      'AC service / cleaning',
      'AC not cooling',
      'Gas refill',
      'AC installation / shifting',
      'Urgent / today',
      'Other',
    ];
  }
  if (has(['mechanic', 'car ', 'auto', 'vehicle', 'bike', 'motorcycle'])) {
    return const [
      'Engine / starting problem',
      'Brake / clutch',
      'Battery',
      'General tuning / service',
      'Urgent / today',
      'Other',
    ];
  }
  if (has(['carpent', 'wood', 'furniture'])) {
    return const [
      'Furniture repair',
      'Door / lock fitting',
      'New furniture making',
      'Wardrobe / cabinet',
      'Urgent / today',
      'Other',
    ];
  }
  if (has(['clean'])) {
    return const [
      'Full home cleaning',
      'Kitchen / bathroom deep clean',
      'Sofa / carpet cleaning',
      'Move-in / move-out cleaning',
      'Urgent / today',
      'Other',
    ];
  }
  if (has(['tailor', 'stitch', 'sew'])) {
    return const [
      'Shalwar kameez stitching',
      'Alteration / fitting',
      'Ladies suit stitching',
      'Urgent stitching',
      'Other',
    ];
  }
  if (has(['garden', 'lawn', 'plant'])) {
    return const [
      'Lawn mowing / trimming',
      'Planting / new garden',
      'Tree / hedge cutting',
      'Regular garden care',
      'Other',
    ];
  }
  return null;
}

/// The option that counts as selected for [category]: the customer's
/// pick while it belongs to this category, otherwise the category's
/// first option — so changing category (Painter -> Cook) never saves
/// the previous trade's option (e.g. "Repair") on the new request.
String effectiveRequestOption(String category, String selected) {
  final options = requestOptionsForCategory(category);
  return options.contains(selected) ? selected : options.first;
}

/// Clean an admin-stored `subOptions` value: strings only, trimmed,
/// 2-60 chars, de-duplicated case-insensitively, max 20, order kept.
List<String> sanitizeSubOptions(Object? raw) {
  if (raw is! List) return const [];
  final seen = <String>{};
  final out = <String>[];
  for (final e in raw) {
    if (e is! String) continue;
    final v = e.trim();
    if (v.length < 2 || v.length > 60) continue;
    if (!seen.add(v.toLowerCase())) continue;
    out.add(v);
    if (out.length == 20) break;
  }
  return out;
}

/// Live options for [category]: admin-stored [stored] list wins;
/// an explicitly empty stored list (new category, none added yet)
/// shows only generic "Other"; a missing field falls back to the
/// seeded hardcoded defaults, or "Other" for an unknown trade.
List<String> resolveRequestOptions(String category, Object? stored,
    {required bool hasStoredField}) {
  final clean = sanitizeSubOptions(stored);
  if (clean.isNotEmpty) return clean;
  if (hasStoredField) return const ['Other'];
  return _hardcodedOptionsForCategory(category) ?? const ['Other'];
}

String effectiveRequestOptionFrom(List<String> options, String selected) =>
    options.contains(selected) ? selected : options.first;
