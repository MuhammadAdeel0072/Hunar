import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../data/providers.dart' show firebaseReady;
import '../data/registration_fee.dart';

/// Rebuilds with whether the registration fee is switched on. Off while
/// loading, on error and when the setting is missing, so a fee is never
/// shown by mistake.
class RegistrationFeeGate extends StatefulWidget {
  const RegistrationFeeGate({super.key, required this.builder});
  final Widget Function(BuildContext context, bool feeOn) builder;

  @override
  State<RegistrationFeeGate> createState() => _RegistrationFeeGateState();
}

class _RegistrationFeeGateState extends State<RegistrationFeeGate> {
  final _settings = firebaseReady
      ? FirebaseFirestore.instance
          .collection('settings')
          .doc('fees')
          .snapshots()
      : null;

  @override
  Widget build(BuildContext context) =>
      StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _settings,
        builder: (context, snap) =>
            widget.builder(context, registrationFeeEnabled(snap.data?.data())),
      );
}
