import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../data/auth_service.dart';
import '../data/database_service.dart';
import '../data/meal_store.dart';
import 'login_screen.dart';
import 'main_navigation.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final AuthService _auth = AuthService();
  late final Stream<User?> _users = _auth.userChanges;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _users,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingScreen();
        }
        User? user = snapshot.data;
        if (user == null) {
          return LoginScreen(auth: _auth);
        }
        
        return _SignedIn(key: ValueKey(user.uid), user: user, auth: _auth);
      },
    );
  }
}

class _SignedIn extends StatefulWidget {
  const _SignedIn({super.key, required this.user, required this.auth});

  final User user;
  final AuthService auth;

  @override
  State<_SignedIn> createState() => _SignedInState();
}

class _SignedInState extends State<_SignedIn> {
  late final MealStore _store;

  @override
  void initState() {
    super.initState();
    _store = MealStore(
      database: DatabaseService(widget.user.uid),
      email: widget.user.email ?? '',
    );
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, child) {
        if (_store.isLoading) {
          return const _LoadingScreen();
        }
        return MainNavigation(store: _store, onLogOut: widget.auth.logOut);
      },
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
