import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hunar_near_me/core/actor_navigation.dart';
import 'package:hunar_near_me/core/widgets/actor_nav.dart';

/// Stub router whose pages are labelled by path, with the real
/// actor bottom navigation mounted on each page.
GoRouter _router(String initial, {required bool worker}) {
  final paths = {...customerDestinations, ...workerDestinations};
  return GoRouter(
    initialLocation: initial,
    routes: [
      for (final path in paths)
        GoRoute(
          path: path,
          builder: (_, __) => Scaffold(
            body: Center(child: Text('page:$path')),
            bottomNavigationBar: worker
                ? WorkerNav(index: workerDestinations.indexOf(path))
                : CustomerNav(index: customerDestinations.indexOf(path)),
          ),
        ),
    ],
  );
}

Future<void> _pump(WidgetTester tester, GoRouter router) async {
  await tester.pumpWidget(MaterialApp.router(routerConfig: router));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

void main() {
  group('actor resolution from account roles', () {
    test('1. worker login lands on Worker Home', () {
      expect(actorForRoles(['worker']), ActorMode.worker);
      expect(homeRouteForRoles(['worker']), '/worker');
    });
    test('6. customer login lands on Customer Home', () {
      expect(actorForRoles(['customer']), ActorMode.customer);
      expect(homeRouteForRoles(['customer']), '/home');
      expect(homeRouteForRoles([]), '/home');
    });
    test('9/10. account switch re-resolves actor from new roles', () {
      // No cached tab state: resolution is a pure function of the
      // signed-in account's roles, so logout/login as the other
      // actor lands in that actor's section.
      expect(homeRouteForRoles(['worker']), '/worker');
      expect(homeRouteForRoles(['customer']), '/home');
      expect(homeRouteForRoles(['worker']), '/worker');
    });
    test('destination sets are disjoint', () {
      expect(
          workerDestinations.toSet().intersection(customerDestinations.toSet()),
          isEmpty);
      expect(workerDestinations.every(isWorkerPath), isTrue);
      expect(workerDestinations.any(isCustomerPath), isFalse);
      expect(customerDestinations.any(isWorkerPath), isFalse);
    });
  });

  group('worker navigation stays in Worker section', () {
    testWidgets('2. Worker Home -> Worker Profile', (tester) async {
      await _pump(tester, _router('/worker', worker: true));
      expect(find.text('page:/worker'), findsOneWidget);
      await _tap(tester, 'Profile');
      expect(find.text('page:/worker/profile'), findsOneWidget);
      expect(find.text('page:/profile'), findsNothing);
    });
    testWidgets('3. Worker Profile -> Worker Home', (tester) async {
      await _pump(tester, _router('/worker/profile', worker: true));
      await _tap(tester, 'Dashboard');
      expect(find.text('page:/worker'), findsOneWidget);
      expect(find.text('page:/home'), findsNothing);
    });
    testWidgets('4. Worker Home -> Worker Bookings (Jobs)', (tester) async {
      await _pump(tester, _router('/worker', worker: true));
      await _tap(tester, 'Jobs');
      expect(find.text('page:/worker/jobs'), findsOneWidget);
    });
    testWidgets('5. every Worker tab stays a Worker route', (tester) async {
      await _pump(tester, _router('/worker', worker: true));
      for (final label in ['Requests', 'Jobs', 'Chats', 'Profile', 'Dashboard']) {
        await _tap(tester, label);
        final page = find
            .byWidgetPredicate((w) =>
                w is Text && (w.data?.startsWith('page:') ?? false))
            .evaluate()
            .single
            .widget as Text;
        expect(isWorkerPath(page.data!.substring(5)), isTrue,
            reason: '$label -> ${page.data}');
      }
    });
  });

  group('customer navigation unchanged', () {
    testWidgets('7. Customer Home -> Customer Profile', (tester) async {
      await _pump(tester, _router('/home', worker: false));
      await _tap(tester, 'Profile');
      expect(find.text('page:/profile'), findsOneWidget);
    });
    testWidgets('8. every Customer tab stays a Customer route',
        (tester) async {
      await _pump(tester, _router('/home', worker: false));
      for (final label in ['Search', 'Requests', 'Chats', 'Profile', 'Home']) {
        await _tap(tester, label);
        final page = find
            .byWidgetPredicate((w) =>
                w is Text && (w.data?.startsWith('page:') ?? false))
            .evaluate()
            .single
            .widget as Text;
        expect(isWorkerPath(page.data!.substring(5)), isFalse,
            reason: '$label -> ${page.data}');
      }
    });
  });
}
