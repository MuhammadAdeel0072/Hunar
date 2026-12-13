import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/models/models.dart';

enum SignupResult { created, alreadyRegistered }

enum EmailSignupResult { verificationSent, created, alreadyRegistered }

class AuthProfileException implements Exception {
  const AuthProfileException(this.message);

  final String message;

  @override
  String toString() => message;
}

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
    await _createProfile(user, d, mobile: phoneNumber);
    _verificationId = null;
    _resendToken = null;
    return SignupResult.created;
  }

  Future<EmailSignupResult> beginEmailSignup(SignupData d) async {
    final email = d.email.trim().toLowerCase();
    User user;
    try {
      user = (await _auth.createUserWithEmailAndPassword(
        email: email,
        password: d.password,
      ))
          .user!;
    } on FirebaseAuthException catch (e) {
      if (e.code != 'email-already-in-use') rethrow;

      user = (await _auth.signInWithEmailAndPassword(
        email: email,
        password: d.password,
      ))
          .user!;
      await user.reload();
      user = _auth.currentUser!;

      final existingProfile = await _db.collection('users').doc(user.uid).get();
      if (existingProfile.exists) {
        await _auth.signOut();
        return EmailSignupResult.alreadyRegistered;
      }
      if (user.emailVerified) {
        await _createProfile(user, d, email: email);
        return EmailSignupResult.created;
      }
    }

    await user.updateDisplayName(d.name);
    await user.sendEmailVerification();
    return EmailSignupResult.verificationSent;
  }

  Future<SignupResult> completeEmailSignup(SignupData d) async {
    final email = d.email.trim().toLowerCase();
    final signedInUser = _auth.currentUser;
    if (signedInUser == null || signedInUser.email?.toLowerCase() != email) {
      throw FirebaseAuthException(
        code: 'email-signup-session-missing',
        message: 'Restart email sign-up with the same address.',
      );
    }

    await signedInUser.reload();
    final user = _auth.currentUser!;
    await user.getIdToken(true);
    if (!user.emailVerified) {
      throw FirebaseAuthException(
        code: 'email-not-verified',
        message: 'Verify the link in your email, then return to the app.',
      );
    }

    final existingProfile = await _db.collection('users').doc(user.uid).get();
    if (existingProfile.exists) {
      await _auth.signOut();
      return SignupResult.alreadyRegistered;
    }

    await _createProfile(user, d, email: email);
    return SignupResult.created;
  }

  Future<void> resendEmailVerification(String email) async {
    final user = _auth.currentUser;
    if (user == null || user.email?.toLowerCase() != email.toLowerCase()) {
      throw FirebaseAuthException(
        code: 'email-signup-session-missing',
        message: 'Restart email sign-up to request another link.',
      );
    }
    await user.sendEmailVerification();
  }

  Future<UserCredential> loginWithEmail(String email, String password) =>
      _auth.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );

  Future<bool> hasProfile(String uid) async =>
      (await _db.collection('users').doc(uid).get()).exists;

  Future<String> destinationForRole(String uid) async {
    final snapshot = await _db.collection('users').doc(uid).get();
    if (!snapshot.exists) {
      throw const AuthProfileException(
          'Your account profile is missing. Please contact support.');
    }

    final roles = snapshot.data()?['roles'];
    if (roles is! List || roles.any((role) => role is! String)) {
      throw const AuthProfileException(
          'Your account role could not be loaded. Please contact support.');
    }
    if (roles.contains('worker')) return '/worker';
    if (roles.contains('customer')) return '/home';
    throw const AuthProfileException(
        'This account does not have a customer or worker role.');
  }

  Future<void> _createProfile(
    User user,
    SignupData d, {
    String? email,
    String? mobile,
  }) async {
    final phone =
        mobile ?? (d.phone.trim().isEmpty ? null : '+${normalize(d.phone)}');
    final userData = <String, dynamic>{
      'name': d.name,
      'language': 'en',
      'termsAcceptedAt': FieldValue.serverTimestamp(),
      'termsVersion': '1.2',
      'roles': [d.role],
      'status': 'active',
      'createdAt': FieldValue.serverTimestamp(),
      if (email != null) 'email': email,
      if (phone != null) 'mobile': phone,
    };
    await _db.collection('users').doc(user.uid).set(userData);

    if (d.role == 'worker') {
      await _db.collection('workers').doc(user.uid).set({
        'displayName': d.name,
        'mainTrade': d.trade ?? '',
        'status': 'draft',
        'available': false,
        'ratingAvg': 0,
        'reviewCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> login(String phone, String password) => _auth
      .signInWithEmailAndPassword(email: emailFor(phone), password: password);

  Future<void> logout() => _auth.signOut();
}
