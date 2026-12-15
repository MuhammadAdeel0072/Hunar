/// Actor (Customer vs Professional/Worker) navigation separation.
///
/// The actor is derived from the authenticated account's stored
/// `roles` (Firestore `users/{uid}.roles`), never from the
/// currently selected tab. Each actor owns a disjoint set of
/// bottom-navigation destinations: a Worker must never resolve to
/// Customer Home/Profile, and vice versa. Shared screens (chat
/// inbox, notifications) are mounted under actor-specific routes
/// (`/chats` vs `/worker/chats`) so their bottom navigation and
/// back fallback stay inside the actor's section.
enum ActorMode { customer, worker }

/// Worker-only accounts are Workers. Accounts holding the customer
/// role (including dual-role accounts, which land on Customer Home
/// at login as before) are Customers until they explicitly enter
/// the Worker section, where Worker navigation then applies.
ActorMode actorForRoles(List<dynamic> roles) =>
    roles.contains('worker') && !roles.contains('customer')
        ? ActorMode.worker
        : ActorMode.customer;

/// Landing route after login / session restore for [roles].
String homeRouteForRoles(List<dynamic> roles) =>
    actorForRoles(roles) == ActorMode.worker ? '/worker' : '/home';

/// Bottom-navigation destinations, in tab order.
const customerDestinations = [
  '/home',
  '/search',
  '/requests',
  '/chats',
  '/profile',
];

const workerDestinations = [
  '/worker',
  '/worker/requests',
  '/worker/jobs',
  '/worker/chats',
  '/worker/profile',
];

List<String> destinationsFor(ActorMode actor) =>
    actor == ActorMode.worker ? workerDestinations : customerDestinations;

/// True when [path] belongs to the Worker section.
bool isWorkerPath(String path) =>
    path == '/worker' || path.startsWith('/worker/');

/// True when [path] is a Customer-only section route. Shared
/// routes mounted per-actor (`/chats`, `/notifications`) count as
/// Customer here because the Worker mounts live under `/worker/`.
bool isCustomerPath(String path) => const [
      '/home',
      '/search',
      '/requests',
      '/chats',
      '/profile',
      '/notifications',
      '/favourites',
      '/saved-addresses',
      '/edit-profile',
    ].any((p) => path == p || path.startsWith('$p/'));
