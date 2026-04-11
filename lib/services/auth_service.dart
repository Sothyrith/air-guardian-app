import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// ======================
  /// REGISTER
  /// ======================
  Future<User?> register(String email, String password, {String? name}) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Send email verification
      await result.user!.sendEmailVerification();

      // Create Firestore user document
      await _firestore.collection('users').doc(result.user!.uid).set({
        'name': name ?? '',
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Update FirebaseAuth displayName
      if (name != null && name.isNotEmpty) {
        await result.user!.updateDisplayName(name);
      }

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

  /// ======================
  /// LOGIN
  /// ======================
  Future<User?> login(String email, String password) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (!result.user!.emailVerified) {
        await result.user!.sendEmailVerification();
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

  /// ======================
  /// LOGOUT
  /// ======================
  Future<void> logout() async => await _auth.signOut();

  /// ======================
  /// RESET PASSWORD
  /// ======================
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

  /// ======================
  /// GET CURRENT USER DATA
  /// ======================
  User? get currentUser => _auth.currentUser;
  String? get email => _auth.currentUser?.email;
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  bool get isLoggedIn =>
      _auth.currentUser != null && _auth.currentUser!.emailVerified;

  /// ======================
  /// FIRESTORE USER DATA
  /// ======================
  Future<Map<String, String>?> getUserData() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (!doc.exists) return null;

    final data = doc.data();
    return {
      'name': data?['name'] ?? '',
      'email': user.email ?? '',
    };
  }

  /// ======================
  /// UPDATE USER NAME
  /// ======================
  Future<void> updateName(String newName) async {
    final user = _auth.currentUser;
    if (user == null) return;

    // Update Firestore
    await _firestore.collection('users').doc(user.uid).update({
      'name': newName,
    });

    // Update FirebaseAuth displayName (optional)
    await user.updateDisplayName(newName);
  }
}

/// ======================
/// EXCEPTION FOR EMAIL VERIFICATION
/// ======================
class UnverifiedEmailException implements Exception {
  final User user;
  UnverifiedEmailException(this.user);

  @override
  String toString() => "Please verify your email before logging in.";
}