/// Phase 6 pure booking lifecycle logic (FR-BOOK-001..008,
/// FR-CHAT-001, FR-DISP-001/003 window). No Firestore types here so
/// every transition is unit-testable; firestore.rules mirrors this
/// table so a modified client cannot force a transition.
library;

/// Authoritative booking statuses. `booked` = professional accepted
/// (confirmed/scheduled). Legacy `done_by_worker` may still exist on
/// old documents and can only move to `completed` by the worker.
const bookingStatuses = {
  'awaiting_acceptance',
  'booked',
  'on_the_way',
  'in_progress',
  'done_by_worker',
  'completed',
  'disputed',
  'cancelled',
  'declined',
};

const bookingTerminalStatuses = {'cancelled', 'declined', 'disputed'};

/// Who may move a booking [from] -> [to]. Exactly one of
/// [isCustomer]/[isWorker] describes the actor relative to the
/// booking; both false (third party) is always rejected.
bool bookingTransitionAllowed({
  required String from,
  required String to,
  required bool isCustomer,
  required bool isWorker,
}) {
  if (from == to || !bookingStatuses.contains(to)) return false;
  if (isCustomer == isWorker) return false; // neither or ambiguous
  return switch ((from, to)) {
    // Professional accepts/declines the won booking (FR-BOOK-001/003).
    // Wallet/commission reserve on acceptance is Phase 7 / waived in
    // the Spark pilot; no payment is collected here.
    ('awaiting_acceptance', 'booked') => isWorker,
    ('awaiting_acceptance', 'declined') => isWorker,
    ('awaiting_acceptance', 'cancelled') => true,
    // Progress is professional-only (FR-BOOK-005); the customer can
    // never force progress or completion.
    ('booked', 'on_the_way') => isWorker,
    ('on_the_way', 'in_progress') => isWorker,
    // Immediate COMPLETED by the assigned professional (FR-DISP-001).
    // No 24-hour auto-completion exists anywhere.
    ('in_progress', 'completed') => isWorker,
    ('done_by_worker', 'completed') => isWorker,
    // Cancellation request before work starts (FR-BOOK-007). Fees are
    // OD-02, undecided: none is invented or charged.
    ('booked', 'cancelled') => true,
    ('on_the_way', 'cancelled') => true,
    // Customer dispute inside the 12-hour window (FR-DISP-003);
    // the window itself is checked by [disputeWindowOpen] + rules.
    ('completed', 'disputed') => isCustomer,
    _ => false,
  };
}

/// 12-hour dispute window from professional completion. Inclusive at
/// exactly +12:00, closed after.
bool disputeWindowOpen(DateTime? completedAt, DateTime now) =>
    completedAt != null &&
    !now.isBefore(completedAt) &&
    !now.isAfter(completedAt.add(const Duration(hours: 12)));

DateTime? disputeDeadline(DateTime? completedAt) =>
    completedAt?.add(const Duration(hours: 12));

/// Schedule must be in the future (1-minute clock-skew grace, same as
/// request creation). Stored as a UTC instant; display converts to
/// local time, so timezone changes never move the appointment.
bool scheduleValid(DateTime? scheduledAt, DateTime now) =>
    scheduledAt != null &&
    !scheduledAt.toUtc().isBefore(
        now.toUtc().subtract(const Duration(minutes: 1)));

/// Rescheduling: only before work starts, to a different future time.
/// Either party may propose; the other must accept (consent), so a
/// schedule is never silently moved. No fee (OD-02 undecided).
bool rescheduleProposalValid({
  required String status,
  required DateTime? current,
  required DateTime proposed,
  required DateTime now,
}) =>
    const {'awaiting_acceptance', 'booked'}.contains(status) &&
    scheduleValid(proposed, now) &&
    (current == null ||
        proposed.toUtc().difference(current.toUtc()).abs() >
            const Duration(minutes: 1));

/// History grouping (FR-BOOK-008): one authoritative status drives
/// both parties' lists, Done included.
String bookingHistoryGroup(String status) => switch (status) {
      'completed' || 'disputed' || 'cancelled' || 'declined' => 'done',
      _ => 'active',
    };

bool bookingIsActive(String status) =>
    bookingHistoryGroup(status) == 'active';

/// Losing/closed bids close their chat to new messages (FR-CHAT-001);
/// pending/countered/accepted bids keep it open.
bool chatClosedForOfferStatus(String? status) => const {
      'not_selected',
      'declined',
      'withdrawn',
      'cancelled',
    }.contains(status);

/// Deterministic notification id: retrying the same event (e.g. a
/// transaction retry or double tap) overwrites the same document
/// instead of duplicating the notification.
String notificationDocId({
  required String userId,
  required String type,
  required String subjectId,
  String event = '',
}) {
  String clean(String s) => s.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
  final parts = [clean(userId), clean(type), clean(subjectId)];
  if (event.isNotEmpty) parts.add(clean(event));
  return parts.join('_');
}
