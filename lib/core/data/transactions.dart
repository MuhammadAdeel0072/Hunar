import 'package:cloud_firestore/cloud_firestore.dart';

/// Runs [body] through [execute] and passes on the app's own refusal.
/// On the web, an error thrown inside a Firestore transaction comes out
/// as a generic one, so people would not see why they were refused.
/// Database errors are left as they are.
Future<T> keepRefusal<T, X>(
    Future<T> Function(Future<T> Function(X) body) execute,
    Future<T> Function(X) body) async {
  Object? refusal;
  StackTrace? at;
  try {
    return await execute((x) async {
      refusal = null; // The database may run the body again.
      try {
        return await body(x);
      } catch (e, s) {
        if (e is! FirebaseException) {
          refusal = e;
          at = s;
        }
        rethrow;
      }
    });
  } catch (_) {
    if (refusal != null) Error.throwWithStackTrace(refusal!, at!);
    rethrow;
  }
}

extension CheckedTransaction on FirebaseFirestore {
  /// A transaction whose own error messages also reach the screen on web.
  Future<T> runTransactionChecked<T>(Future<T> Function(Transaction) body) =>
      keepRefusal<T, Transaction>(runTransaction, body);
}
