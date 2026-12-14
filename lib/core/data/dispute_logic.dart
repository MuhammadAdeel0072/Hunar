/// Phase 8 pure logic: disputes + reviews (FR-DISP-003..007, FR-REV-001/002/006).
String disputeDocId(String bookingId) => 'dispute_$bookingId';
String reviewDocId(String bookingId) => 'review_$bookingId';
const disputeOutcomes = {'customer_upheld', 'professional_upheld', 'no_action'};
bool validDisputeReason(String r) => r.trim().isNotEmpty && r.trim().length <= 1000;
bool canRaiseDispute({required String status, required bool isCustomer, required DateTime? completedAt, required DateTime now, required String reason}) =>
    isCustomer && status == 'completed' && completedAt != null &&
    !now.isAfter(completedAt.add(const Duration(hours: 12))) && validDisputeReason(reason);
bool validDecision(String outcome, String reason) =>
    disputeOutcomes.contains(outcome) && reason.trim().isNotEmpty && reason.trim().length <= 1000;
bool canDecideDispute(String status, String outcome, String reason) =>
    status == 'open' && validDecision(outcome, reason);
bool reviewEligible({required String status, required bool isCustomer, required bool alreadyReviewed}) =>
    isCustomer && status == 'completed' && !alreadyReviewed;
bool validReview(int rating, String text) => rating >= 1 && rating <= 5 && text.trim().length <= 500;
double averageRating(List<num> ratings) =>
    ratings.isEmpty ? 0 : (ratings.reduce((a, b) => a + b) / ratings.length * 10).round() / 10;
