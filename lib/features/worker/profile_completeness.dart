/// Pure professional-profile completeness and input validation
/// (Phase 3, SRS FR-PROF-001..005 / FR-VERIF-003 / FR-CAT-004).
///
/// No Firebase or Flutter types, so every rule is unit-testable
/// without a backend. The edit screen uses these helpers for the
/// completeness card and the submit gate; `firestore.rules`
/// independently enforces the category shape and the
/// e-mail-verified submit transition server-side.
///
/// Completeness thresholds (owner pilot scope, kept deliberately
/// modest so a real tradesperson can complete the form):
/// * display name at least 3 characters;
/// * at least 1 selected category (maximum [maxCategories]);
/// * a non-empty base/service area label;
/// * biography at least [minBioLength] characters;
/// * experience 0..[maxExperienceYears] years (0 = new to the trade
///   is allowed; the field must still be filled in);
/// * service radius 1..[maxRadiusKm] km;
/// * base fee filled in and >= 0 (0 = "price on request");
/// * at least 1 service with a name and a price > 0.
library;

const int maxCategories = 10;
const int minBioLength = 20;
const int maxExperienceYears = 70;
const double minRadiusKm = 1;
const double maxRadiusKm = 50;
const int maxServices = 20;

/// Cleans a category selection against the live admin list
/// (FR-CAT-004): trims, drops empties and duplicates (first
/// occurrence wins, selection order preserved — the first entry is
/// the primary trade), drops anything no longer in [live] when a
/// live list exists (deactivated/renamed categories cannot be
/// re-saved), and caps the result at [maxCategories].
///
/// When [live] is empty (no live categories configured yet, or offline) the
/// selection is kept as-is: the caller is showing the labelled
/// bundled fallback list, and there is no live list to check
/// against. Rules still bound the stored list to 1..10 on submit.
List<String> sanitizeCategories(
  Iterable<String> selected,
  Iterable<String> live,
) {
  final liveSet = live.map((c) => c.trim()).where((c) => c.isNotEmpty).toSet();
  final seen = <String>{};
  final out = <String>[];
  for (final raw in selected) {
    final c = raw.trim();
    if (c.isEmpty || !seen.add(c)) continue;
    if (liveSet.isNotEmpty && !liveSet.contains(c)) continue;
    out.add(c);
    if (out.length >= maxCategories) break;
  }
  return out;
}

/// Result of strictly parsing the "Name: price" services text.
/// Unlike the old parser, an invalid line is reported in [errors]
/// instead of being silently dropped, so a typo can never quietly
/// delete a service (FR-PROF-003).
class ServiceParseResult {
  const ServiceParseResult(this.services, this.errors);

  /// Valid services as stored on the worker document.
  final List<Map<String, dynamic>> services;

  /// One human-readable message per invalid line.
  final List<String> errors;

  bool get isValid => errors.isEmpty;
}

/// Parses one service per line, `Name: price` (whole rupees, > 0).
/// Blank lines are ignored. The price is taken after the last
/// colon so a name may itself contain a colon. Duplicate names
/// (case-insensitive) are an error, as are more than [maxServices]
/// services.
ServiceParseResult parseServicesStrict(String text) {
  final services = <Map<String, dynamic>>[];
  final errors = <String>[];
  final seen = <String>{};
  final lines = text.split('\n');
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i].trim();
    if (line.isEmpty) continue;
    final at = line.lastIndexOf(':');
    if (at < 0) {
      errors.add('Line ${i + 1}: use "Service name: price", '
          'e.g. "Fan repair: 500".');
      continue;
    }
    final name = line.substring(0, at).trim();
    final priceText = line.substring(at + 1).trim();
    if (name.isEmpty) {
      errors.add('Line ${i + 1}: add a service name before the colon.');
      continue;
    }
    final price = int.tryParse(priceText);
    if (price == null || price <= 0) {
      errors.add('Line ${i + 1}: "$name" needs a price above Rs. 0 '
          '(whole rupees, no commas).');
      continue;
    }
    if (!seen.add(name.toLowerCase())) {
      errors.add('Line ${i + 1}: "$name" is listed twice.');
      continue;
    }
    services.add({'name': name, 'price': price});
  }
  if (services.length > maxServices) {
    errors.add('List at most $maxServices services.');
  }
  return ServiceParseResult(services, errors);
}

/// Itemised list of what still blocks submission (FR-VERIF-003:
/// "incomplete blocked itemised"). Empty means the profile is
/// complete. Numeric fields are nullable so "left blank" and
/// "typed something invalid" both count as missing; the screen
/// parses the text fields and passes null on failure.
///
/// [categories] should already be sanitized against the live list,
/// and [services] should come from [parseServicesStrict]; any
/// service without a name or with a price <= 0 also counts as
/// missing here as a second line of defence.
/// Valid contact phone: Pakistani mobile (03xxxxxxxxx / +923xxxxxxxxx)
/// or international +<10-15 digits>. Spaces/dashes ignored.
bool isValidContactPhone(String raw) {
  final v = raw.replaceAll(RegExp(r'[\s-]'), '');
  return RegExp(r'^(\+92|0)3\d{9}$').hasMatch(v) ||
      RegExp(r'^\+\d{10,15}$').hasMatch(v);
}

List<String> missingProfileFields({
  String contactPhone = '',
  required String displayName,
  required List<String> categories,
  required String areaLabel,
  required String bio,
  required int? experienceYears,
  required double? radiusKm,
  required int? baseFee,
  required List<Map<String, dynamic>> services,
  bool hasBasePoint = true,
  List<String> tradesToApplyFor = const [],
}) {
  final missing = <String>[];
  if (!isValidContactPhone(contactPhone)) {
    missing.add('Contact phone number (e.g. 03xx-xxxxxxx)');
  }
  if (displayName.trim().length < 3) {
    missing.add('Display name in Worker Profile (currently '
        '${displayName.trim().length} of 3 characters)');
  }
  if (categories.where((c) => c.trim().isNotEmpty).isEmpty) {
    missing.add('At least one category');
  }
  for (final trade in tradesToApplyFor) {
    missing.add('References for $trade');
  }
  if (areaLabel.trim().isEmpty) {
    missing.add('Base area');
  }
  if (!hasBasePoint) {
    missing.add('Base location on the map');
  }
  if (bio.trim().length < minBioLength) {
    missing.add('About your work description in Worker Profile '
        '(currently ${bio.trim().length} of $minBioLength characters; '
        'add ${minBioLength - bio.trim().length} more)');
  }
  if (experienceYears == null ||
      experienceYears < 0 ||
      experienceYears > maxExperienceYears) {
    missing.add('Years of experience (0-$maxExperienceYears)');
  }
  if (radiusKm == null || radiusKm < minRadiusKm || radiusKm > maxRadiusKm) {
    missing.add(
        'Service radius (${minRadiusKm.toInt()}-${maxRadiusKm.toInt()} km)');
  }
  if (baseFee == null || baseFee < 0) {
    missing.add('Base fee (Rs. 0 if price is on request)');
  }
  final hasValidService = services.any((s) =>
      '${s['name'] ?? ''}'.trim().isNotEmpty &&
      s['price'] is num &&
      (s['price'] as num) > 0);
  if (!hasValidService) {
    missing.add('At least one service with a price above Rs. 0');
  }
  return missing;
}

/// True when [missingProfileFields] would return an empty list.
bool isProfileComplete({
  String contactPhone = '',
  required String displayName,
  required List<String> categories,
  required String areaLabel,
  required String bio,
  required int? experienceYears,
  required double? radiusKm,
  required int? baseFee,
  required List<Map<String, dynamic>> services,
}) =>
    missingProfileFields(
      contactPhone: contactPhone,
      displayName: displayName,
      categories: categories,
      areaLabel: areaLabel,
      bio: bio,
      experienceYears: experienceYears,
      radiusKm: radiusKm,
      baseFee: baseFee,
      services: services,
    ).isEmpty;

/// Missing mandatory fields from stored documents: worker profile
/// fields from `workers/{uid}`, contact phone from the private
/// `users/{uid}` document (never the public worker document).
/// Used by the Admin approval gate and missing-info request.
List<String> missingWorkerFieldsFromDocs(
    Map<String, dynamic> worker, Map<String, dynamic>? user) {
  final cats = (worker['categories'] as List?)
          ?.whereType<String>()
          .where((c) => c.trim().isNotEmpty)
          .toList() ??
      const <String>[];
  final mainTrade = '${worker['mainTrade'] ?? ''}'.trim();
  return missingProfileFields(
    contactPhone: '${user?['mobile'] ?? ''}',
    displayName: '${worker['displayName'] ?? ''}',
    categories: cats.isNotEmpty ? cats : [if (mainTrade.isNotEmpty) mainTrade],
    areaLabel: '${worker['areaLabel'] ?? ''}',
    bio: '${worker['bio'] ?? ''}',
    experienceYears: (worker['experienceYears'] as num?)?.toInt(),
    radiusKm: (worker['radiusKm'] as num?)?.toDouble(),
    baseFee: (worker['baseFee'] as num?)?.toInt(),
    services: ((worker['services'] as List?) ?? const [])
        .whereType<Map>()
        .map((s) => s.map((k, v) => MapEntry('$k', v)))
        .toList(),
    hasBasePoint: worker['base'] != null,
  );
}
