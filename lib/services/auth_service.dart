import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<User?> register(String email, String password) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // ✅ Just send the email and RETURN the user
      // Do NOT throw here — RegisterScreen needs the user back
      await result.user!.sendEmailVerification();
      return result.user;

    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          throw Exception("This email is already registered. Try logging in.");
        case 'invalid-email':
          throw Exception("Please enter a valid email address.");
        case 'weak-password':
          throw Exception("Password is too weak. Use at least 6 characters.");
        default:
          throw Exception("Registration failed. Please try again.");
      }
    }
  }

  Future<User?> login(String email, String password) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (!result.user!.emailVerified) {
        await result.user!.sendEmailVerification();

        // ✅ NO signOut() here — user must stay signed in
        // so VerifyEmailScreen can call currentUser?.reload()

        throw UnverifiedEmailException(result.user!);
      }

      return result.user;

    } on UnverifiedEmailException {
      rethrow;

    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          throw Exception("Incorrect email or password.");
        case 'invalid-email':
          throw Exception("Please enter a valid email address.");
        case 'user-disabled':
          throw Exception("This account has been disabled.");
        case 'too-many-requests':
          throw Exception("Too many attempts. Please wait and try again.");
        default:
          throw Exception("Login failed. Please try again.");
      }
    }
  }

  Future<void> logout() async => await _auth.signOut();

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          throw Exception("No account found with this email.");
        case 'invalid-email':
          throw Exception("Please enter a valid email address.");
        default:
          throw Exception("Could not send reset email. Try again.");
      }
    }
  }

  User? get currentUser => _auth.currentUser;
  String? get email => _auth.currentUser?.email;
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  bool get isLoggedIn =>
      _auth.currentUser != null && _auth.currentUser!.emailVerified;
}

class UnverifiedEmailException implements Exception {
  final User user;
  UnverifiedEmailException(this.user);

  @override
  String toString() => "Please verify your email before logging in.";
}