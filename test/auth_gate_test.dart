import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutritrack/screens/auth_gate.dart';
import 'package:nutritrack/services/auth_service.dart';
import 'package:nutritrack/services/user_service.dart';

/// Firebase that never answers, like a dead connection.
class _SilentAuth extends AuthService {
  _SilentAuth() : super(MockFirebaseAuth());
  final _never = StreamController<User?>();

  @override
  Stream<User?> get authStateChanges => _never.stream;

  @override
  User? get currentUser => null;
}

Widget _gate(AuthService auth) {
  final db = FakeFirebaseFirestore();
  return MaterialApp(
    home: AuthGate(
      auth: auth,
      users: UserService(db),
      db: db,
      checkTimeout: const Duration(seconds: 2),
    ),
  );
}

void main() {
  testWidgets('signed out goes straight to the login screen', (t) async {
    await t.pumpWidget(_gate(AuthService(MockFirebaseAuth())));
    await t.pump();
    expect(find.text('Continue with demo'), findsOneWidget);
  });

  testWidgets('a stuck account check offers Retry and Back to start', (
    t,
  ) async {
    await t.pumpWidget(_gate(_SilentAuth()));
    expect(find.text('Checking your account...'), findsOneWidget);
    await t.pump(const Duration(seconds: 3));
    expect(find.text('Retry'), findsOneWidget);
    await t.tap(find.text('Back to start'));
    await t.pump();
    expect(find.text('Continue with demo'), findsOneWidget);
  });
}
