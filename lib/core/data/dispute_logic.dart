/// Phase 8 pure logic: disputes + reviews (FR-DISP-003..007, FR-REV-001/002/006).
String disputeDocId(String bookingId) => 'dispute_$bookingId';
String reviewDocId(String bookingId) => 'review_$bookingId';
const disputeOutcomes = {'customer_upheld', 'professional_upheld', 'no_action'};
bool validDisputeReason(String r) =>
    r.trim().isNotEmpty && r.trim().length <= 1000;
bool canRaiseDispute(
        {required String status,
        required bool isCustomer,
        required DateTime? completedAt,
        required DateTime now,
        required String reason}) =>
    isCustomer &&
    status == 'completed' &&
    completedAt != null &&
    !now.isAfter(completedAt.add(const Duration(hours: 12))) &&
    validDisputeReason(reason);
bool validDecision(String outcome, String reason) =>
    disputeOutcomes.contains(outcome) &&
    reason.trim().isNotEmpty &&
    reason.trim().length <= 1000;
bool canDecideDispute(String status, String outcome, String reason) =>
    status == 'open' && validDecision(outcome, reason);
bool reviewEligible(
        {required String status,
        required bool isCustomer,
        required bool alreadyReviewed,
        bool disputeDecided = false}) =>
    isCustomer &&
    (status == 'completed' || (status == 'disputed' && disputeDecided)) &&
    !alreadyReviewed;
bool validReview(int rating, String text) =>
    rating >= 1 && rating <= 5 && text.trim().length <= 500;
double averageRating(List<num> ratings) => ratings.isEmpty
    ? 0
    : (ratings.reduce((a, b) => a + b) / ratings.length * 10).round() / 10;

/// Next worker rating aggregate after one new [rating] (Stage 4).
/// Legacy worker docs may have ratingAvg/reviewCount but no
/// ratingSum; the sum is then derived exactly as firestore.rules
/// derives it (ratingAvg * reviewCount) so the client transaction
/// and the rules check agree bit-for-bit. ratingAvg is stored
/// rounded to one decimal for display; ratingSum is the exact
/// running total future reviews build on.
({double ratingAvg, int reviewCount, num ratingSum}) nextRatingAggregate({
  required num? ratingAvg,
  required num? reviewCount,
  required num? ratingSum,
  required int rating,
}) {
  final count = (reviewCount ?? 0).toInt();
  final sum = ratingSum ?? (ratingAvg ?? 0) * count;
  final nextCount = count + 1;
  final nextSum = sum + rating;
  return (
    ratingAvg: (nextSum / nextCount * 10).round() / 10,
    reviewCount: nextCount,
    ratingSum: nextSum,
  );
}
