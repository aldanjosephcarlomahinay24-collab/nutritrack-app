import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../widgets/section_card.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.auth, required this.users});

  final AuthService auth;
  final UserService users;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool registering = false;
  bool sampleWeek = true;
  bool busy = false;
  String? error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _check() {
    final email = _email.text.trim();
    if (registering && _name.text.trim().isEmpty) return 'Enter your name.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email address.';
    }
    if (_password.text.isEmpty) return 'Password is required.';
    if (_password.text.length < 8) {
      return 'Password must contain at least 8 characters.';
    }
    return null;
  }

  Future<void> _submit() async {
    final problem = _check();
    if (problem != null) {
      setState(() => error = problem);
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (registering) {
        final cred = await widget.auth.register(_email.text, _password.text);
        await widget.users.createProfile(
          uid: cred.user!.uid,
          name: _name.text,
          email: _email.text,
          sampleRequested: sampleWeek,
        );
      } else {
        await widget.auth.login(_email.text, _password.text);
      }
    } catch (e) {
      if (mounted) setState(() => error = AuthService.messageFor(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _continueAsGuest() async {
    final sample = await showDialog<bool>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Continue as guest'),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(
              'Your data is saved. Create an account later from Profile to keep it after you log out.',
              style: TextStyle(fontSize: 15),
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Start with a sample week',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Start empty',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
    if (sample == null) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final cred = await widget.auth.continueAsGuest();
      await widget.users.createProfile(
        uid: cred.user!.uid,
        name: 'Guest',
        email: '',
        sampleRequested: sample,
      );
    } catch (e) {
      if (mounted) setState(() => error = AuthService.messageFor(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget _field(
    String label,
    TextEditingController c, {
    bool hide = false,
    TextInputType? type,
    String? hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Label(label),
        const SizedBox(height: 8),
        TextField(
          controller: c,
          obscureText: hide,
          keyboardType: type,
          decoration: InputDecoration(hintText: hint),
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.pink,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.ink, width: 2.5),
                  ),
                  child: const Icon(Icons.local_fire_department, size: 28),
                ),
                const SizedBox(width: 12),
                const Text(
                  'NutriTrack',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Text(
              registering ? 'Create your\naccount' : 'Welcome\nback',
              style: const TextStyle(
                fontSize: 40,
                height: 1.05,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Log in'),
                  selected: !registering,
                  showCheckmark: false,
                  onSelected: (_) => setState(() {
                    registering = false;
                    error = null;
                  }),
                ),
                ChoiceChip(
                  label: const Text('Register'),
                  selected: registering,
                  showCheckmark: false,
                  onSelected: (_) => setState(() {
                    registering = true;
                    error = null;
                  }),
                ),
              ],
            ),
            const SizedBox(height: 22),
            if (registering) _field('Full name', _name, hint: 'Juan Dela Cruz'),
            _field(
              'Email',
              _email,
              type: TextInputType.emailAddress,
              hint: 'you@usjr.edu.ph',
            ),
            _field(
              'Password',
              _password,
              hide: true,
              hint: 'At least 8 characters',
            ),
            if (registering)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: sampleWeek,
                onChanged: (v) => setState(() => sampleWeek = v ?? false),
                title: const Text('Start with a sample week of meals'),
              ),
            if (error != null) ...[
              SectionCard(
                color: AppColors.pink,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        error!,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            PopButton(
              label: busy
                  ? 'Please wait...'
                  : registering
                  ? 'Create account'
                  : 'Log in',
              icon: registering ? Icons.person_add_alt : Icons.login,
              color: AppColors.blue,
              onPressed: busy ? null : _submit,
            ),
            const SizedBox(height: 14),
            PopButton(
              label: 'Continue as guest',
              icon: Icons.person_outline,
              onPressed: busy ? null : _continueAsGuest,
            ),
          ],
        ),
      ),
    );
  }
}
