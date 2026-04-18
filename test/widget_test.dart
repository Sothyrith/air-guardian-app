import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:air_guardian_app/main.dart';
import 'package:air_guardian_app/services/auth_service.dart';

class FakeAuthService extends AuthService {
  @override
  Stream<User?> get authStateChanges => Stream<User?>.value(null);

  @override
  bool get isLoggedIn => false;

  @override
  User? get currentUser => null;

  @override
  String? get email => null;
}

void main() {
  testWidgets('App boots to the home screen shell', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp(authService: FakeAuthService()));
    await tester.pump();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(Scaffold), findsWidgets);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
