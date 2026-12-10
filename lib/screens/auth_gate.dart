import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/meal_store.dart';
import '../models/user_profile.dart';
import '../services/app_session.dart';
import '../services/auth_service.dart';
import '../services/cloud_sync.dart';
import '../services/demo_session.dart';
import '../services/user_service.dart';
import 'login_screen.dart';
import 'main_navigation.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.auth,
    required this.users,
    required this.db,
    this.checkTimeout = const Duration(seconds: 10),
  });

  final AuthService auth;
  final UserService users;
  final FirebaseFirestore db;

  /// How long to wait for Firebase to report the sign-in state before
  /// offering Retry instead of an endless spinner.
  final Duration checkTimeout;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  MealStore? demoStore;
  bool demoSample = true;

  // One listener for the whole app, so leaving the demo never has to wait
  // for a fresh sign-in check.
  StreamSubscription<User?>? _sub;
  Timer? _timer;
  User? _user;
  bool _ready = false;
  bool _timedOut = false;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void dispose() {
    _sub?.cancel();
    _timer?.cancel();
    super.dispose();
  }

  void _listen() {
    _sub?.cancel();
    _timer?.cancel();
    _user = auth.currentUser;
    _ready = _user != null;
    _timedOut = false;
    _timer = Timer(widget.checkTimeout, () {
      if (mounted && !_ready) setState(() => _timedOut = true);
    });
    _sub = auth.authStateChanges.listen(
      (user) {
        _timer?.cancel();
        if (!mounted) return;
        setState(() {
          _user = user;
          _ready = true;
          _timedOut = false;
        });
      },
      onError: (Object _) {
        _timer?.cancel();
        if (mounted) setState(() => _timedOut = true);
      },
    );
  }

  void _retry() => setState(_listen);

  void _backToStart() => setState(() {
    _timer?.cancel();
    _user = null;
    _ready = true;
    _timedOut = false;
  });

  AuthService get auth => widget.auth;
  UserService get users => widget.users;
  FirebaseFirestore get db => widget.db;

  void _startDemo(bool sample) {
    final store = MealStore(userName: 'Guest');
    if (sample) store.loadSampleData();
    setState(() {
      demoSample = sample;
      demoStore = store;
    });
  }

  @override
  Widget build(BuildContext context) {
    final demo = demoStore;
    if (demo != null) {
      return DemoSession(
        sample: demoSample,
        onExit: () => setState(() => demoStore = null),
        child: Banner(
          message: 'DEMO',
          location: BannerLocation.topEnd,
          child: MainNavigation(store: demo),
        ),
      );
    }
    if (_timedOut) {
      return _CheckFailed(onRetry: _retry, onBack: _backToStart);
    }
    if (!_ready) return const _Loading('Checking your account...');
    final user = _user;
    if (user == null) {
      return LoginScreen(auth: auth, users: users, onDemo: _startDemo);
    }
    return SignedInApp(
      key: ValueKey(user.uid),
      user: user,
      auth: auth,
      users: users,
      db: db,
    );
  }
}

class _CheckFailed extends StatelessWidget {
  const _CheckFailed({required this.onRetry, required this.onBack});

  final VoidCallback onRetry;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_rounded, size: 48),
              const SizedBox(height: 16),
              const Text(
                "Couldn't check your account",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              const Text(
                'Check your connection, then try again.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton(onPressed: onRetry, child: const Text('Retry')),
              const SizedBox(height: 8),
              TextButton(onPressed: onBack, child: const Text('Back to start')),
            ],
          ),
        ),
      ),
    );
  }
}

class SignedInApp extends StatefulWidget {
  const SignedInApp({
    super.key,
    required this.user,
    required this.auth,
    required this.users,
    required this.db,
  });

  final User user;
  final AuthService auth;
  final UserService users;
  final FirebaseFirestore db;

  @override
  State<SignedInApp> createState() => _SignedInAppState();
}

class _SignedInAppState extends State<SignedInApp> {
  MealStore? store;
  UserProfile? profile;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final uid = widget.user.uid;
    var p = await widget.users.getProfile(uid);
    for (var i = 0; p == null && i < 10; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      p = await widget.users.getProfile(uid);
    }
    if (p == null) {
      await widget.users.createProfile(
        uid: uid,
        name: (widget.user.email ?? 'Student').split('@').first,
        email: widget.user.email ?? '',
      );
      p = await widget.users.getProfile(uid);
    }
    final s = MealStore(userName: p!.firstName, dailyBudget: p.dailyBudget);
    await CloudSync(widget.db, uid).attach(s);
    if (p.sampleRequested && s.isEmpty) {
      s.loadSampleData();
      await widget.users.clearSampleRequest(uid);
    }
    if (mounted) {
      setState(() {
        store = s;
        profile = p;
      });
    }
  }

  void _profileChanged(UserProfile p) {
    store?.setProfile(name: p.firstName);
    setState(() => profile = p);
  }

  @override
  Widget build(BuildContext context) {
    final s = store;
    final p = profile;
    if (s == null || p == null) return const _Loading('Loading your data...');
    return AppSession(
      auth: widget.auth,
      users: widget.users,
      profile: p,
      onProfileChanged: _profileChanged,
      child: MainNavigation(store: s),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
