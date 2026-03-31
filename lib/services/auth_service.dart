import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Register and send email verification
  Future<User?> register(String email, String password) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Send verification email
      if (!result.user!.emailVerified) {
        await result.user!.sendEmailVerification();
      }

      return result.user;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          throw "Email already registered. Try logging in or reset password.";
        case 'invalid-email':
          throw "Email is invalid.";
        case 'weak-password':
          throw "Password is too weak (min 6 chars).";
        default:
          throw "Registration failed. Try again.";
      }
    } catch (_) {
      throw "Something went wrong. Try again.";
    }
  }

  // Login and check email verification
  Future<User?> login(String email, String password) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (!result.user!.emailVerified) {
        await result.user!.sendEmailVerification();
        throw "Email not verified. Check your inbox!";
      }

      return result.user;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'invalid-email':
          throw "Email is invalid.";
        default:
          throw "Email or password is incorrect.";
      }
    } catch (_) {
      throw "Something went wrong. Try again.";
    }
  }

  // Logout
  Future<void> logout() async => await _auth.signOut();

  // Reset password
  Future<void> resetPassword(String email) async =>
      await _auth.sendPasswordResetEmail(email: email);

  // Current user
  User? get currentUser => _auth.currentUser;

  // Auth state stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();
}