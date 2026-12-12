import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/models/models.dart';

enum SignupResult { created, alreadyRegistered }

/// Phone OTP verifies the number (SRS FR-AUTH-03). A password is then linked to the same account
/// through a synthetic e-mail, so users can log in with "mobile + password" (FR-AUTH-04).
class AuthRepository {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;
  String? _verificationId;
  int? _resendToken;

  static String normalize(String phone) {
    var d = phone.replaceAll(RegExp(r'\D'), '');
    if (d.startsWith('0')) d = '92${d.substring(1)}';
    if (!d.startsWith('92')) d = '92$d';
    return d;
  }

  static String emailFor(String phone) =>
      '${normalize(phone)}@users.hunarnearme.app';

  Future<void> sendOtp(String phone,
      {required void Function() onSent,
      required void Function(String) onError}) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: '+${normalize(phone)}',
      timeout: const Duration(seconds: 60),
      forceResendingToken: _resendToken,
      verificationCompleted: (cred) async => _auth.signInWithCredential(cred),
      verificationFailed: (e) {
        final details = e.message ?? '';
        final message = details.toUpperCase().contains('BILLING_NOT_ENABLED')
            ? 'Firebase billing is not enabled. Real SMS requires a billing account; for free testing, add a test phone number in Firebase Console.'
            : e.code == 'operation-not-allowed'
                ? 'Phone sign-in is disabled for this Firebase project. Enable Phone in Firebase Console under Authentication > Sign-in method.'
                : details.isEmpty
                    ? 'Could not send the code'
                    : details;
        onError(message);
      },
      codeSent: (id, token) {
        _verificationId = id;
        _resendToken = token;
        onSent();
      },
      codeAutoRetrievalTimeout: (id) => _verificationId = id,
    );
  }

  Future<SignupResult> verifyAndCreate(String code, SignupData d) async {
    final cred = PhoneAuthProvider.credential(
        verificationId: _verificationId!, smsCode: code);
    final phoneNumber = '+${normalize(d.phone)}';
    final currentUser = _auth.currentUser;
    final user = currentUser?.phoneNumber == phoneNumber
        ? currentUser!
        : (await _auth.signInWithCredential(cred)).user!;
    final userRef = _db.collection('users').doc(user.uid);
    final existingUser = await userRef.get();
    if (existingUser.exists) {
      await _auth.signOut();
      _verificationId = null;
      _resendToken = null;
      return SignupResult.alreadyRegistered;
    }

    try {
      await user.linkWithCredential(EmailAuthProvider.credential(
          email: emailFor(d.phone), password: d.password));
    } on FirebaseAuthException catch (e) {
      if (e.code == 'credential-already-in-use') {
        await _auth.signOut();
        _verificationId = null;
        _resendToken = null;
        return SignupResult.alreadyRegistered;
      }
      if (e.code != 'provider-already-linked') rethrow;
    }
    final userData = <String, dynamic>{
      'name': d.name,
      'mobile': phoneNumber,
      'language': 'en',
      'termsAcceptedAt': FieldValue.serverTimestamp(),
      'termsVersion': '1.2',
    };
    if (!existingUser.exists) {
      userData.addAll({
        'roles': [d.role],
        'status': 'active',
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    await userRef.set(userData, SetOptions(merge: true));
    if (d.role == 'worker') {
      final workerRef = _db.collection('workers').doc(user.uid);
      final existingWorker = await workerRef.get();
      final workerData = <String, dynamic>{
        'displayName': d.name,
        'mainTrade': d.trade ?? '',
      };
      if (!existingWorker.exists) {
        workerData.addAll({
          'status': 'draft',
          'available': false,
          'ratingAvg': 0,
          'reviewCount': 0,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      await workerRef.set(workerData, SetOptions(merge: true));
    }
    _verificationId = null;
    _resendToken = null;
    return SignupResult.created;
  }

  Future<void> login(String phone, String password) => _auth
      .signInWithEmailAndPassword(email: emailFor(phone), password: password);

  Future<void> logout() => _auth.signOut();
}
