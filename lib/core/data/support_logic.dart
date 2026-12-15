/// Phase 9 support-ticket pure logic.
library;

const supportCategories = ['account', 'booking', 'payment', 'technical', 'other'];
const supportPriorities = ['low', 'normal', 'high'];
const supportStatuses = ['open', 'pending', 'in_progress', 'resolved', 'closed'];

String? validateTicket({required String category, required String subject, required String description, required String priority}) {
  if (!supportCategories.contains(category)) return 'Choose a category.';
  if (subject.trim().length < 3 || subject.trim().length > 120) return 'Subject must be 3-120 characters.';
  if (description.trim().length < 10 || description.trim().length > 2000) return 'Description must be 10-2000 characters.';
  if (!supportPriorities.contains(priority)) return 'Choose a priority.';
  return null;
}

bool ticketTransitionAllowed(String from, String to) {
  const allowed = {
    'open': {'pending', 'in_progress', 'resolved', 'closed'},
    'pending': {'in_progress', 'resolved', 'closed'},
    'in_progress': {'pending', 'resolved', 'closed'},
    'resolved': {'closed', 'open'},
    'closed': <String>{},
  };
  return allowed[from]?.contains(to) ?? false;
}

bool ticketMatchesFilter(Map<String, dynamic> t, String filter) =>
    filter == 'all' || t['status'] == filter ||
    (filter == 'pending' && t['status'] == 'in_progress');

Map<String, dynamic> ticketHistoryEntry({required String action, required String actorId, String note = ''}) =>
    {'action': action, 'actorId': actorId, 'note': note};
