import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/verify_email_screen.dart';
import 'screens/aqi_screen.dart';
import 'screens/forecast_screen.dart';
import 'screens/awareness_screen.dart';
import 'screens/health_screen.dart';
import 'screens/ai_assistant_screen.dart';

import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.authService});

  final AuthService? authService;

  @override
  Widget build(BuildContext context) {
    final auth = authService ?? AuthService();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Weather App',
      theme: ThemeData(primarySwatch: Colors.blue),
      routes: {
        '/home':        (context) => const HomeScreen(),
        '/login':       (context) => const LoginScreen(),
        '/register':    (context) => const RegisterScreen(),
        '/aqi':         (context) => const AQIScreen(),
        '/forecast':    (context) => const ForecastScreen(),
        '/awareness':   (context) => const AwarenessScreen(),
        '/health':      (context) => const HealthScreen(),
        '/ai-assistant':(context) => const AIAssistantScreen(),
      },
      home: StreamBuilder<User?>(
        stream: auth.authStateChanges,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final user = snapshot.data;

          if (user == null) return const HomeScreen();        // not logged in → still go Home
          if (!user.emailVerified) return VerifyEmailScreen(user: user);
          return const HomeScreen();
        },
      ),
    );
  }
}