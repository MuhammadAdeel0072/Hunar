/// Live request-age + 15-minute no-offer prompt logic (pure, tested).
///
/// Spark has no scheduled jobs, so the 15-minute check runs
/// client-side while the customer has the app open (waiting screen
/// ticker). If the app is closed, the prompt appears on next open.
const noOfferPromptAfter = Duration(minutes: 15);

String requestAgeLabel(DateTime? createdAt, DateTime now) {
  if (createdAt == null) return 'just now';
  final age = now.difference(createdAt);
  if (age.isNegative || age.inSeconds < 5) return 'just now';
  if (age.inSeconds < 60) return '${age.inSeconds}s ago';
  if (age.inMinutes < 60) {
    return '${age.inMinutes} min ago';
  }
  if (age.inHours < 24) {
    return '${age.inHours} ${age.inHours == 1 ? 'hour' : 'hours'} ago';
  }
  return '${age.inDays} ${age.inDays == 1 ? 'day' : 'days'} ago';
}

/// True once an open request has waited 15 minutes with no offers:
/// prompt the customer that nobody picked it and to change the price.
bool noOfferPromptDue({
  required DateTime? createdAt,
  required int offerCount,
  required String status,
  required DateTime now,
}) {
  if (createdAt == null || offerCount > 0) return false;
  if (!const {'open', 'offered', 'pending', 'waiting'}.contains(status)) {
    return false;
  }
  return now.difference(createdAt) >= noOfferPromptAfter;
}
