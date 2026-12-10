import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'data/meal_store.dart';
import 'firebase_options.dart';
import 'screens/auth_gate.dart';
import 'screens/main_navigation.dart';
import 'services/auth_service.dart';
import 'services/user_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Widget home;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    final db = FirebaseFirestore.instance;
    home = AuthGate(
      auth: AuthService(FirebaseAuth.instance),
      users: UserService(db),
      db: db,
    );
  } catch (_) {
    home = DemoMode(
      child: MainNavigation(store: MealStore()..loadSampleData()),
    );
  }
  runApp(NutriTrackApp(home: home));
}

class NutriTrackApp extends StatelessWidget {
  const NutriTrackApp({super.key, required this.home});

  final Widget home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NutriTrack',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: home,
    );
  }
}

class DemoMode extends StatelessWidget {
  const DemoMode({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Banner(
      message: 'DEMO',
      location: BannerLocation.topEnd,
      child: child,
    );
  }
}
