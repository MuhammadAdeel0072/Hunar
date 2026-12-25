import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb, kReleaseMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/app_check_bootstrap.dart';
import 'core/app_config.dart';
import 'core/app_version.dart';
import 'core/branding.dart';
import 'core/data/fcm_service.dart';
import 'core/build_flags.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/notification_banner.dart';
import 'core/widgets/presence_host.dart';
import 'core/widgets/pull_to_refresh.dart';
import 'core/widgets/ui_kit.dart';
import 'features/splash/splash_screen.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // No on-device demo/seed state is loaded at startup: every screen
  // shows live data, an honest empty state, or an error with retry.
  runApp(const ProviderScope(child: FirebaseBootstrap()));
}

class FirebaseBootstrap extends ConsumerStatefulWidget {
  const FirebaseBootstrap({super.key});

  @override
  ConsumerState<FirebaseBootstrap> createState() => _FirebaseBootstrapState();
}

class _FirebaseBootstrapState extends ConsumerState<FirebaseBootstrap> {
  bool? _firebaseReady;
  bool _splashElapsed = false;

  @override
  void initState() {
    super.initState();
    _initializeFirebase();
    // Let the splash animation play once, without adding a long delay:
    // whichever finishes last (startup or ~1.1s) opens the app.
    Future<void>.delayed(SplashScreen.minDuration, () {
      if (mounted) setState(() => _splashElapsed = true);
    });
  }

  Future<void> _initializeFirebase() async {
    try {
      final problem = emulatorProblem(
          useEmulators: kUseEmulators, release: kReleaseMode, web: kIsWeb);
      if (problem != null) throw StateError(problem);
      await Firebase.initializeApp(
              options: kUseEmulators
                  ? emulatorFirebaseOptions
                  : platformFirebaseOptions)
          .timeout(const Duration(seconds: 15));
      if (kUseEmulators) {
        FirebaseFirestore.instance.useFirestoreEmulator('127.0.0.1', 8080);
        FirebaseFunctions.instance.useFunctionsEmulator('127.0.0.1', 5001);
        await FirebaseAuth.instance.useAuthEmulator('127.0.0.1', 9099);
      }
      await activateAppCheck();
      AppConfig.firebaseReady = true;
      FcmService.instance.onOpen = (route, m) => appRouter.push(route, extra: {
            'title': m.data['title'] ?? m.notification?.title,
            'body': m.data['body'] ?? m.notification?.body,
            'type': m.data['type'],
          });
      await FcmService.instance.init();
      // The splash already read the on-device branding; re-read it
      // now so the live logo/app name stream starts.
      ref.read(brandingRefreshProvider.notifier).state++;
      if (mounted) setState(() => _firebaseReady = true);
    } catch (error) {
      debugPrint('Firebase initialization failed: $error');
      if (mounted) {
        setState(() => _firebaseReady = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_firebaseReady != null && _splashElapsed) {
      // Even when Firebase could not start, the app opens: Welcome shows an
      // honest "Phone verification is not set up yet" banner instead of a
      // dead-end error screen.
      AppConfig.firebaseReady = _firebaseReady!;
      return const HunarApp();
    }
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('en'),
      theme: buildTheme(),
      scrollBehavior: const HunarScrollBehavior(),
      home: const SplashScreen(),
    );
  }
}

class HunarApp extends ConsumerWidget {
  const HunarApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
        // Task-switcher title follows the admin-set name; the
        // private Admin APK keeps its own label. The web build ships
        // with Admin included but is still the public app, so it
        // keeps the public name in the browser tab.
        title: (kAdminBuild && !kIsWeb) ? appLabel : ref.watch(appNameProvider),
        debugShowCheckedModeBanner: false,
        locale: const Locale('en'),
        supportedLocales: const [Locale('en')],
        theme: buildTheme(),
        scrollBehavior: const HunarScrollBehavior(),
        routerConfig: appRouter,
        builder: (context, child) => PresenceHost(
          child: NotificationBannerHost(
            onOpen: (route, extra) => appRouter.push(route, extra: extra),
            child: WideScreenFrame(
                child: UpdateGate(child: child ?? const SizedBox.shrink())),
          ),
        ),
      );
}
