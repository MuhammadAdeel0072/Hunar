/// How a request, its booking attempts and its quotations change
/// together (SRS 11.16, 11.17; FR-SYS-014 to 018). Pure logic: the
/// writes are in booking_repository.dart, and firestore.rules accepts
/// only these combinations. test-vectors/lifecycle.json holds the
/// expected writes for both sides.
library;

import 'bidding_logic.dart' show bidActive;

/// The request status that goes with a booking status.
String requestStatusForBooking(String bookingStatus) => switch (bookingStatus) {
      'awaiting_acceptance' => 'awaiting_professional',
      'completed' => 'completed',
      'disputed' => 'disputed',
      'declined' || 'cancelled' => 'action_needed',
      _ => 'booked',
    };

/// Older requests have a booking but no attempt number.
int requestAttempt(Map<String, dynamic> request) =>
    (request['attempt'] as num?)?.toInt() ??
    (request['bookingId'] == null ? 0 : 1);

/// Quotations belong to a round. A new round starts when a confirmed
/// booking is cancelled, because that booking closed the others.
int roundOf(Map<String, dynamic> requestOrOffer) =>
    (requestOrOffer['round'] as num?)?.toInt() ?? 1;

/// The writes that move one booking. Null means "no write".
class LifecycleWrites {
  const LifecycleWrites({required this.booking, this.request, this.offer});
  final Map<String, dynamic> booking;
  final Map<String, dynamic>? request;

  /// New status of the chosen quotation.
  final String? offer;
}

/// Writes for moving [booking] to [to]. [now] is the server time value.
/// [stillNeeded] applies when the customer cancels a confirmed booking:
/// true keeps the request so another professional can be found.
/// Commission fields are added by the repository.
LifecycleWrites bookingChange({
  required String to,
  required Map<String, dynamic> request,
  required Map<String, dynamic> booking,
  required bool byCustomer,
  required Object now,
  String reason = '',
  bool stillNeeded = false,
}) {
  final from = '${booking['status']}';
  final confirmed = from != 'awaiting_acceptance';
  final cancelled = to == 'cancelled';
  final workerLeft = to == 'declined' || (cancelled && !byCustomer);
  final requestStatus = cancelled && byCustomer && confirmed && !stillNeeded
      ? 'cancelled'
      : requestStatusForBooking(to);
  return LifecycleWrites(
    booking: {
      'status': to,
      'statusUpdatedAt': now,
      if (to == 'booked') 'acceptedAt': now,
      if (to == 'in_progress') 'startedAt': now,
      if (to == 'completed') 'completedAt': now,
      if (to == 'declined') ...{'declinedAt': now, 'declineReason': reason},
      if (to == 'disputed') ...{'disputedAt': now, 'disputeReason': reason},
      if (cancelled) ...{
        'cancelledAt': now,
        'cancelReason': reason,
        'cancelledBy': byCustomer ? 'customer' : 'professional',
        'previousStatus': from,
      },
    },
    request: requestStatus == request['status']
        ? null
        : {
            'status': requestStatus,
            'statusUpdatedAt': now,
            if (workerLeft)
              'declinedWorkerIds': [
                ...((request['declinedWorkerIds'] as List?) ?? const []),
                booking['workerId'],
              ],
            if (cancelled && confirmed) 'round': roundOf(request) + 1,
          },
    offer: to == 'declined'
        ? 'withdrawn'
        : cancelled
            ? (confirmed ? 'cancelled' : 'pending')
            : null,
  );
}

/// Correction for a request whose stored status no longer matches its
/// booking (written by an older app). Null when nothing is wrong.
Map<String, dynamic>? requestCorrection({
  required String bookingId,
  required Map<String, dynamic> request,
  required Map<String, dynamic> booking,
  required Object now,
}) {
  if (request['bookingId'] != bookingId) return null;
  if (!const {'awaiting_professional', 'booked', 'completed'}
      .contains(request['status'])) {
    return null;
  }
  final expected = requestStatusForBooking('${booking['status']}');
  if (expected == request['status'] || expected == 'awaiting_professional') {
    return null;
  }
  return {
    'status': expected,
    'statusUpdatedAt': now,
    if (request['status'] == 'booked' &&
        booking['commissionState'] == 'released')
      'round': roundOf(request) + 1,
  };
}

/// A completed booking that its professional [uid] has not counted yet.
bool countsAsJob(Map<String, dynamic> booking, String uid) =>
    booking['status'] == 'completed' &&
    booking['workerId'] == uid &&
    booking['jobCounted'] != true;

/// Quotations the customer can select now (FR-SYS-015): active, from
/// the current round, and only while no booking awaits an answer.
bool quoteSelectable(
        Map<String, dynamic> offer, Map<String, dynamic> request) =>
    const {'open', 'offered', 'action_needed'}.contains(request['status']) &&
    bidActive(offer) &&
    roundOf(offer) == roundOf(request);

/// What a professional sees for their own quotation. The stored status
/// of the others is not rewritten when one is chosen, so it is worked
/// out from the request.
String quoteStatusFor(
    Map<String, dynamic> offer, Map<String, dynamic>? request) {
  final stored = '${offer['status'] ?? 'pending'}';
  if (request == null || !bidActive(offer)) return stored;
  if (roundOf(offer) != roundOf(request)) return 'not_selected';
  return switch (request['status']) {
    'awaiting_professional' => 'standby',
    'booked' || 'completed' || 'disputed' => 'not_selected',
    'cancelled' => 'cancelled',
    _ => stored,
  };
}

/// Reopened request (FR-SYS-016). Content is kept; everyone who
/// declined or cancelled is left out.
Map<String, dynamic> reopenFields({
  required Map<String, dynamic> request,
  required List<String> matchedWorkerIds,
  required Object expiresAt,
  required Object now,
}) {
  final declined = (request['declinedWorkerIds'] as List?) ?? const [];
  final ids = matchedWorkerIds.where((id) => !declined.contains(id)).toList();
  return {
    'status': 'open',
    'statusUpdatedAt': now,
    'reopenedAt': now,
    'expiresAt': expiresAt,
    'extensionUsed': false,
    'assignedWorkerId': null,
    'notifiedWorkerIds': ids,
    'notifiedCount': ids.length,
  };
}

/// Options to pick from; "Other" asks for a few words.
const otherReason = 'Other';
const customerCancelReasons = [
  'My plans changed',
  'I found someone else',
  'The professional is not responding',
  'The price or terms changed',
  'Booked by mistake',
  otherReason,
];
const declineReasons = [
  'Not available at this time',
  'Too far away',
  'The price is too low',
  'The job is outside my skills',
  otherReason,
];
const professionalCancelReasons = [
  'Emergency or illness',
  'I cannot reach the customer',
  'The job is different from the description',
  'My earlier job is taking longer',
  otherReason,
];
