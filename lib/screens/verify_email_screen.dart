import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

class VerifyEmailScreen extends StatefulWidget {
  final User user;
  const VerifyEmailScreen({super.key, required this.user});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final AuthService auth = AuthService();
  bool isEmailVerified = false;
  bool canResendEmail = true;

  @override
  void initState() {
    super.initState();
    // Initial check
    isEmailVerified = widget.user.emailVerified;

    // Start periodic check for email verification
    _checkEmailVerified();
  }

  Future<void> _checkEmailVerified() async {
    while (!isEmailVerified) {
      await Future.delayed(const Duration(seconds: 3));
      await widget.user.reload();
      setState(() {
        isEmailVerified = widget.user.emailVerified;
      });
    }
  }

  void resendVerificationEmail() async {
    if (canResendEmail) {
      try {
        await widget.user.sendEmailVerification();
        setState(() => canResendEmail = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Verification email sent")),
        );

        // Allow resend after 5 seconds
        await Future.delayed(const Duration(seconds: 5));
        setState(() => canResendEmail = true);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to send email: $e")),
        );
      }
    }
  }

  void logout() async {
    await auth.logout();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Verify Email")),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "A verification email has been sent to your email address. "
                    "Please verify to continue.",
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: canResendEmail ? resendVerificationEmail : null,
                child: const Text("Resend Verification Email"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: logout,
                child: const Text("Logout"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}