import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get userChanges {
    return _auth.authStateChanges();
  }

  Future<User?> signUp(String email, String password) async {
    UserCredential result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return result.user;
  }

  Future<void> logIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> logOut() async {
    await _auth.signOut();
  }
}

String friendlyAuthError(String code) {
  switch (code) {
    case 'invalid-email':
      return 'That email does not look right.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      return 'Wrong email or password.';
    case 'email-already-in-use':
      return 'That email already has an account. Log in instead.';
    case 'weak-password':
      return 'Password needs at least 6 characters.';
    case 'network-request-failed':
      return 'No internet connection.';
    case 'too-many-requests':
      return 'Too many tries. Wait a bit, then try again.';
    case 'operation-not-allowed':
      return 'Email login is turned off in the Firebase console.';
    default:
      return 'That did not work. Try again.';
  }
}
