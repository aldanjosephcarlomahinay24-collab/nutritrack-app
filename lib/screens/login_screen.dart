import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../data/auth_service.dart';
import '../data/database_service.dart';
import '../models/profile.dart';
import '../widgets/section_card.dart';

// One screen for both Log in and Sign up.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.auth});

  final AuthService auth;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _signUpMode = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  // quick checks before we ask Firebase. null = all good
  String? _checkInput() {
    if (_signUpMode && _name.text.trim().isEmpty) {
      return 'Enter your name.';
    }
    if (!_email.text.contains('@')) {
      return 'Enter a valid email.';
    }
    if (_password.text.length < 6) {
      return 'Password needs at least 6 characters.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_busy) {
      return;
    }
    String? error = _checkInput();
    setState(() {
      _error = error;
      _busy = error == null;
    });
    if (error != null) {
      return;
    }

    String name = _name.text.trim();
    String email = _email.text.trim();
    try {
      if (_signUpMode) {
        User? user = await widget.auth.signUp(email, _password.text);
        // new account = new profile with the normal goals
        Profile profile = Profile(name: name, email: email);
        await DatabaseService(user!.uid).saveProfile(profile);
      } else {
        await widget.auth.logIn(email, _password.text);
      }
      // no Navigator here: AuthGate sees the login and switches by itself
    } on FirebaseAuthException catch (problem) {
      error = friendlyAuthError(problem.code);
    } catch (problem) {
      error = 'Something went wrong. Check your internet.';
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _error = error;
      _busy = false;
    });
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    bool hidden = false,
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Label(label),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            obscureText: hidden,
            keyboardType: keyboard,
            autocorrect: false,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String title = 'Welcome\nback';
    String buttonText = 'Log in';
    String switchText = 'New here? Create an account';
    if (_signUpMode) {
      title = 'Create your\naccount';
      buttonText = 'Sign up';
      switchText = 'I already have an account';
    }
    if (_busy) {
      buttonText = 'One moment...';
    }

    List<Widget> page = [
      const Row(
        children: [
          Icon(Icons.local_fire_department, size: 44, color: AppColors.blue),
          SizedBox(width: 10),
          Text(
            'NutriTrack',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
          ),
        ],
      ),
      const SizedBox(height: 24),
      ScreenHeader(title: title),
    ];
    if (_signUpMode) {
      page.add(_field('Name', _name));
    }
    page.add(_field('Email', _email, keyboard: TextInputType.emailAddress));
    page.add(_field('Password', _password, hidden: true));
    if (_error != null) {
      page.add(ErrorText(_error!));
    }
    page.add(
      PopButton(
        label: buttonText,
        color: AppColors.blue,
        onPressed: _busy ? null : _submit,
      ),
    );
    page.add(const SizedBox(height: 18));
    page.add(
      TextButton(
        onPressed: () {
          setState(() {
            _signUpMode = !_signUpMode;
            _error = null;
          });
        },
        child: Text(switchText),
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
          children: page,
        ),
      ),
    );
  }
}
