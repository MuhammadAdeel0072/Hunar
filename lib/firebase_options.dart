import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb;

/// Web-only Firebase config for hunar-near-me-2026 (Spark).
/// Native Android/iOS use google-services.json / GoogleService-Info.plist.
const FirebaseOptions webFirebaseOptions = FirebaseOptions(
  apiKey: 'AIzaSyCni1RT1LCZRU4AjAv8rs3ReimCWia6Qgs',
  authDomain: 'hunar-near-me-2026.firebaseapp.com',
  projectId: 'hunar-near-me-2026',
  storageBucket: 'hunar-near-me-2026.firebasestorage.app',
  messagingSenderId: '666902856505',
  appId: '1:666902856505:web:2a6e4a33a0172eb46fdee8',
);

/// A `demo-` project exists only inside the emulators, so nothing started
/// with these options can reach live data.
const FirebaseOptions emulatorFirebaseOptions = FirebaseOptions(
  apiKey: 'demo',
  projectId: 'demo-hunar',
  messagingSenderId: '0',
  appId: '1:0:web:0',
);

FirebaseOptions? get platformFirebaseOptions =>
    kIsWeb ? webFirebaseOptions : null;
