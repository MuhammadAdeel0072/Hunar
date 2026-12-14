library;

import '../../core/demo/demo_store.dart';

/// Clearly-labelled demo data for the admin dashboard (v5.1.2).
///
/// Shown only when the backend is not set up yet or a stream fails —
/// the v5.1.1 three-state pattern (real data / friendly empty /
/// labelled demo), never mixed with real data. Every demo item is
/// rendered with a Demo badge, and demo actions change local state
/// only (approve removes the demo application, etc.) so the owner can
/// see exactly how each screen behaves before Firebase setup.
///
/// v5.1.7: demo decisions are persisted in [DemoStore] queue
/// decisions and every seed list below is filtered/mapped through
/// them, so an approved/rejected/resolved demo item disappears
/// immediately and never reappears on refresh, reopen or restart.
/// (Before, each screen held its own in-memory copy of the seed
/// list, so decided items came back as soon as the screen reopened.)

class AdminDashboardData {
  const AdminDashboardData({
    required this.totalUsers,
    required this.customers,
    required this.workers,
    required this.pendingApprovals,
    required this.pendingPayments,
    required this.openRequests,
    required this.activeBookings,
    required this.completedJobs,
    required this.feesCollected,
    required this.requestsLast7Days,
    required this.requestsByCategory,
    required this.activity,
    this.openDisputes = 0,
    this.openTickets = 0,
    this.isDemo = false,
    this.partialNote = '',
  });

  final int totalUsers;
  final int customers;
  final int workers;
  final int pendingApprovals;
  final int pendingPayments;
  final int openRequests;
  final int activeBookings;
  final int completedJobs;
  final num feesCollected;
  final int openDisputes;
  final int openTickets;

  /// (day label, count) oldest → today.
  final List<(String, num)> requestsLast7Days;

  /// (category, count) largest first.
  final List<(String, num)> requestsByCategory;

  /// (title, subtitle) recent activity rows.
  final List<(String, String)> activity;
  final bool isDemo;

  /// Set when some real counts could not be read (module not
  /// granted / rules not deployed): shown plainly above the KPIs so
  /// a partial real dashboard is never mistaken for complete data.
  final String partialNote;

  static const demo = AdminDashboardData(
    totalUsers: 128,
    customers: 96,
    workers: 32,
    pendingApprovals: 3,
    pendingPayments: 2,
    openRequests: 7,
    activeBookings: 5,
    completedJobs: 41,
    feesCollected: 16000,
    requestsLast7Days: [
      ('Mon', 4),
      ('Tue', 6),
      ('Wed', 5),
      ('Thu', 9),
      ('Fri', 12),
      ('Sat', 15),
      ('Sun', 8),
    ],
    requestsByCategory: [
      ('Electrician', 18),
      ('Plumber', 14),
      ('AC Repair', 11),
      ('Cleaning', 8),
      ('Painter', 5),
    ],
    activity: [
      ('New request — Electrician', 'Johar Town, Lahore • Rs. 800'),
      ('Worker application — Bilal Hussain', 'Electrician • under review'),
      ('Fee payment — Rs. 500', 'EasyPaisa • review pending'),
      ('Booking completed — Plumber', 'Gulberg, Lahore • Rs. 1,500'),
    ],
    isDemo: true,
  );

  /// Demo dashboard with live pending counts: decided demo
  /// approvals/payments drop out of the counts too (v5.1.7).
  static AdminDashboardData get demoLive => AdminDashboardData(
        totalUsers: demo.totalUsers,
        customers: demo.customers,
        workers: demo.workers,
        pendingApprovals: demoPendingWorkers().length,
        pendingPayments: demoPendingPayments().length,
        openRequests: demo.openRequests,
        activeBookings: demo.activeBookings,
        completedJobs: demo.completedJobs,
        feesCollected: demo.feesCollected,
        requestsLast7Days: demo.requestsLast7Days,
        requestsByCategory: demo.requestsByCategory,
        activity: demo.activity,
        isDemo: true,
      );
}

typedef AdminDemoRow = Map<String, dynamic>;

/// DemoStore queue names for persisted admin demo decisions.
const adminQueueApprovals = 'adminApprovals';
const adminQueuePayments = 'adminPayments';
const adminQueueTickets = 'adminTickets';
const adminQueueReports = 'adminReports';
const adminQueueReviews = 'adminReviews';
const adminQueueUsers = 'adminUsers';
const adminQueueWorkers = 'adminWorkers';
const adminQueueBookings = 'adminBookings';

/// Pending-only view of a demo queue: decided items are gone for good.
List<AdminDemoRow> _pendingOnly(String queue, List<AdminDemoRow> seed) => seed
    .where((r) => !DemoStore.instance.isQueueDecided(queue, '${r['id']}'))
    .toList();

/// Seed rows with their persisted decision applied as the status
/// (for all-status management lists such as Users / All workers).
List<AdminDemoRow> _withDecisionStatus(String queue, List<AdminDemoRow> seed) =>
    [
      for (final r in seed)
        {
          ...r,
          if (DemoStore.instance.queueDecision(queue, '${r['id']}') != null)
            'status': DemoStore.instance.queueDecision(queue, '${r['id']}'),
        }
    ];

List<AdminDemoRow> _seedPendingWorkers() => [
      {
        'id': 'demo-w1',
        'displayName': 'Bilal Hussain',
        'mainTrade': 'Electrician',
        'areaLabel': 'Johar Town, Lahore',
        'status': 'under_review',
        'email': 'bilal.demo@example.com',
        'emailVerified': true,
        'mobile': '+92 300 1234567',
        'phoneVerified': true,
        'feeStatus': 'pending',
        'feeAmount': 500,
        'feeMethod': 'EasyPaisa',
        'feeReference': 'EP-88231',
        'simulated': true,
      },
      {
        'id': 'demo-w2',
        'displayName': 'Ahmed Raza',
        'mainTrade': 'Plumber',
        'areaLabel': 'Gulberg, Lahore',
        'status': 'under_review',
        'email': 'ahmed.demo@example.com',
        'emailVerified': false,
        'mobile': '+92 321 7654321',
        'phoneVerified': true,
        'feeStatus': 'unpaid',
      },
      {
        'id': 'demo-w3',
        'displayName': 'Fatima Noor',
        'mainTrade': 'Tutor',
        'areaLabel': 'F-7, Islamabad',
        'status': 'under_review',
        'email': 'fatima.demo@example.com',
        'emailVerified': true,
        'mobile': '',
        'phoneVerified': false,
        'feeStatus': 'pending',
        'feeAmount': 500,
        'feeMethod': 'JazzCash',
        'feeReference': 'JC-44190',
        'simulated': true,
      },
    ];

List<AdminDemoRow> demoAllWorkers() => _withDecisionStatus(adminQueueWorkers, [
      for (final r in _seedPendingWorkers())
        {
          ...r,
          if (DemoStore.instance
                  .queueDecision(adminQueueApprovals, '${r['id']}') !=
              null)
            'status': DemoStore.instance
                .queueDecision(adminQueueApprovals, '${r['id']}'),
        },
      {
        'id': 'demo-w4',
        'displayName': 'Usman Tariq',
        'mainTrade': 'AC Repair',
        'areaLabel': 'DHA, Lahore',
        'status': 'approved',
        'ratingAvg': 4.8,
        'reviewCount': 23,
        'available': true,
        'feeStatus': 'verified',
        'feeAmount': 500,
        'feeMethod': 'EasyPaisa',
        'simulated': true,
      },
      {
        'id': 'demo-w5',
        'displayName': 'Hassan Ali',
        'mainTrade': 'Mechanic',
        'areaLabel': 'Clifton, Karachi',
        'status': 'suspended',
        'ratingAvg': 4.1,
        'reviewCount': 9,
        'available': false,
        'feeStatus': 'unpaid',
      },
    ]);

List<AdminDemoRow> _seedPendingPayments() => [
      {
        'id': 'demo-p1',
        'workerName': 'Bilal Hussain',
        'amount': 500,
        'method': 'EasyPaisa',
        'reference': 'EP-88231',
        'status': 'pending',
        'workerId': 'demo-w1',
        'simulated': true,
      },
      {
        'id': 'demo-p2',
        'workerName': 'Fatima Noor',
        'amount': 500,
        'method': 'JazzCash',
        'reference': 'JC-44190',
        'status': 'pending',
        'workerId': 'demo-w3',
        'simulated': true,
      },
    ];

List<AdminDemoRow> _seedUsers() => [
      {
        'id': 'demo-u1',
        'name': 'Ali Customer',
        'email': 'ali.demo@example.com',
        'emailVerified': true,
        'mobile': '+92 333 1112233',
        'phoneVerified': true,
        'roles': ['customer'],
        'status': 'active',
      },
      {
        'id': 'demo-u2',
        'name': 'Sara Khan',
        'email': 'sara.demo@example.com',
        'emailVerified': false,
        'mobile': '+92 345 9988776',
        'phoneVerified': true,
        'roles': ['customer'],
        'status': 'active',
      },
      {
        'id': 'demo-u3',
        'name': 'Bilal Hussain',
        'email': 'bilal.demo@example.com',
        'emailVerified': true,
        'mobile': '+92 300 1234567',
        'phoneVerified': true,
        'roles': ['worker'],
        'status': 'suspended',
      },
    ];

List<AdminDemoRow> demoRequests() => [
      {
        'id': 'demo-r1',
        'category': 'Electrician',
        'description': 'Ceiling fan repair; the motor is making a noise',
        'proposedPrice': 800,
        'status': 'open',
        'areaLabel': 'Johar Town, Lahore',
        'offerCount': 3,
      },
      {
        'id': 'demo-r2',
        'category': 'Plumber',
        'description': 'Bathroom leakage fix',
        'proposedPrice': 1500,
        'status': 'booked',
        'areaLabel': 'Gulberg, Lahore',
        'offerCount': 5,
      },
      {
        'id': 'demo-r3',
        'category': 'AC Repair',
        'description': 'AC service + gas refill',
        'proposedPrice': 3500,
        'status': 'open',
        'areaLabel': 'DHA, Lahore',
        'offerCount': 2,
      },
      {
        'id': 'demo-r4',
        'category': 'Cleaning',
        'description': 'Full home deep cleaning',
        'proposedPrice': 6000,
        'status': 'cancelled',
        'areaLabel': 'F-7, Islamabad',
        'offerCount': 1,
      },
    ];

List<AdminDemoRow> _seedBookings() => [
      {
        'id': 'demo-b1',
        'category': 'Plumber',
        'workerName': 'Ahmed Raza',
        'agreedPrice': 1500,
        'status': 'booked',
      },
      {
        'id': 'demo-b2',
        'category': 'Electrician',
        'workerName': 'Usman Tariq',
        'agreedPrice': 900,
        'status': 'on_the_way',
      },
      {
        'id': 'demo-b3',
        'category': 'Painter',
        'workerName': 'Hassan Ali',
        'agreedPrice': 12000,
        'status': 'completed',
      },
    ];

List<AdminDemoRow> demoCategories() => [
      {
        'id': 'demo-c1',
        'name': 'Electrician',
        'active': true,
        'pricingMode': 'negotiable',
        'sortOrder': 1
      },
      {
        'id': 'demo-c2',
        'name': 'Plumber',
        'active': true,
        'pricingMode': 'negotiable',
        'sortOrder': 2
      },
      {
        'id': 'demo-c3',
        'name': 'AC Repair',
        'active': true,
        'pricingMode': 'fixed',
        'sortOrder': 3
      },
      {
        'id': 'demo-c4',
        'name': 'Cleaning',
        'active': false,
        'pricingMode': 'fixed',
        'sortOrder': 4
      },
    ];

List<AdminDemoRow> demoPopularAreas() => [
      {
        'id': 'demo-a1',
        'name': 'Johar Town, Lahore',
        'lat': 31.4697,
        'lng': 74.2728,
        'sortOrder': 1
      },
      {
        'id': 'demo-a2',
        'name': 'Gulberg, Lahore',
        'lat': 31.5204,
        'lng': 74.3587,
        'sortOrder': 2
      },
      {
        'id': 'demo-a3',
        'name': 'F-7, Islamabad',
        'lat': 33.7215,
        'lng': 73.0540,
        'sortOrder': 3
      },
      {
        'id': 'demo-a4',
        'name': 'Clifton, Karachi',
        'lat': 24.8138,
        'lng': 67.0300,
        'sortOrder': 4
      },
    ];

List<AdminDemoRow> _seedTickets() => [
      {
        'id': 'demo-t1',
        'subject': 'Worker arrived late',
        'message': 'The booking was for 4 pm, but the worker arrived at 6 pm.',
        'status': 'open',
      },
      {
        'id': 'demo-t2',
        'subject': 'Payment not verified',
        'message': 'I sent the EasyPaisa reference, but it is still pending.',
        'status': 'open',
      },
    ];

List<AdminDemoRow> _seedReports() => [
      {
        'id': 'demo-rep1',
        'reason': 'Worker asked for extra money',
        'reportedName': 'Demo Worker',
        'status': 'open',
      },
    ];

List<AdminDemoRow> _seedReviews() => [
      {
        'id': 'demo-rv1',
        'customerName': 'Ali Customer',
        'rating': 5,
        'text': 'Did excellent work and arrived on time.',
        'hidden': false,
      },
      {
        'id': 'demo-rv2',
        'customerName': 'Sara Khan',
        'rating': 1,
        'text': 'Demo review for moderation.',
        'hidden': false,
      },
    ];

List<AdminDemoRow> demoChats() => [
      {
        'id': 'demo-ch1',
        'title': 'Ali Customer ↔ Bilal Hussain',
        'lastMessage': 'Please come tomorrow morning',
        'reported': true,
      },
    ];

List<AdminDemoRow> demoAdminAccounts() => [
      {
        'uid': 'demo-admin-1',
        'email': 'owner.demo@example.com',
        'role': 'superAdmin',
        'modules': ['dashboard', 'approvals', 'payments'],
        'disabled': false,
      },
      {
        'uid': 'demo-admin-2',
        'email': 'support.demo@example.com',
        'role': 'support',
        'modules': ['support', 'dashboard'],
        'disabled': false,
      },
    ];

List<AdminDemoRow> demoAuditLog() => [
      {'action': 'approveWorker', 'actorEmail': 'owner.demo@example.com'},
      {'action': 'verifyPayment', 'actorEmail': 'owner.demo@example.com'},
      {'action': 'admin_mode_open', 'actorEmail': 'owner.demo@example.com'},
    ];

/// Pending worker applications only — approved/rejected demo
/// applications never reappear here (v5.1.7).
List<AdminDemoRow> demoPendingWorkers() =>
    _pendingOnly(adminQueueApprovals, _seedPendingWorkers());

/// Pending fee payments only — verified/rejected ones stay gone.
List<AdminDemoRow> demoPendingPayments() =>
    _pendingOnly(adminQueuePayments, _seedPendingPayments());

/// Open support tickets only — resolved ones stay gone.
List<AdminDemoRow> demoTickets() =>
    _pendingOnly(adminQueueTickets, _seedTickets());

/// Open reports only — resolved ones stay gone.
List<AdminDemoRow> demoReports() =>
    _pendingOnly(adminQueueReports, _seedReports());

List<AdminDemoRow> demoUsers() =>
    _withDecisionStatus(adminQueueUsers, _seedUsers());

List<AdminDemoRow> demoBookings() =>
    _withDecisionStatus(adminQueueBookings, _seedBookings());

/// Reviews with the persisted hide/unhide decision applied.
List<AdminDemoRow> demoReviews() => [
      for (final r in _seedReviews())
        {
          ...r,
          'hidden': switch (DemoStore.instance
              .queueDecision(adminQueueReviews, '${r['id']}')) {
            'hidden' => true,
            'visible' => false,
            _ => r['hidden'] == true,
          },
        }
    ];

const adminModuleNames = [
  'dashboard',
  'approvals',
  'payments',
  'users',
  'workers',
  'requests',
  'bookings',
  'categories',
  'locations',
  'support',
  'announcements',
  'analytics',
  'settings',
];

const adminRoleNames = [
  'superAdmin',
  'operations',
  'paymentsReviewer',
  'support',
  'analyst',
];
