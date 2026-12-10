import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService(this._auth);

  final FirebaseAuth _auth;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> register(String email, String password) {
    return _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> login(String email, String password) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Starts a real Firebase account with no email or password. Its data is
  /// saved like any other account until the guest logs out.
  Future<UserCredential> continueAsGuest() => _auth.signInAnonymously();

  /// Turns the signed-in guest into a normal account. The user ID stays the
  /// same, so everything the guest saved is kept.
  Future<void> upgradeGuest(String email, String password) async {
    final user = _auth.currentUser;
    if (user == null || !user.isAnonymous) {
      throw FirebaseAuthException(code: 'not-a-guest');
    }
    final cred = await user.linkWithCredential(
      EmailAuthProvider.credential(email: email.trim(), password: password),
    );
    // Refresh the sign-in token so the security rules see the new email.
    await cred.user?.getIdToken(true);
  }

  Future<void> logout() => _auth.signOut();

  static String messageFor(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'That email address is not valid.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Unable to sign in with these credentials.';
        case 'email-already-in-use':
        case 'credential-already-in-use':
          return 'This email is already registered.';
        case 'weak-password':
          return 'Please choose a stronger password.';
        case 'network-request-failed':
          return 'No internet connection. Try again.';
        case 'too-many-requests':
          return 'Too many tries. Wait a moment and try again.';
      }
    }
    // Never show Firebase's internal error text to the user.
    return 'Authentication failed. Please try again.';
  }
}
