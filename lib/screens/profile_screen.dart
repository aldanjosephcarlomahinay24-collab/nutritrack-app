import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../models/user_profile.dart';
import '../services/app_session.dart';
import '../services/auth_service.dart';
import '../utils/validation.dart';
import '../widgets/section_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.session});

  final AppSession session;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late UserProfile profile = widget.session.profile;
  late final _name = TextEditingController(
    text: profile.isGuest ? '' : profile.fullName,
  );
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool saving = false;
  String? message;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _changed(UserProfile p) {
    widget.session.onProfileChanged(p);
    setState(() => profile = p);
  }

  Future<void> _save() async {
    if (saving) return;
    final problem = nameError(_name.text, 'name');
    if (problem != null) {
      setState(() => message = problem);
      return;
    }
    setState(() => saving = true);
    await widget.session.users.updateProfile(profile.uid, name: _name.text);
    _changed(_copy(fullName: _name.text.trim()));
    if (mounted) {
      setState(() {
        saving = false;
        message = 'Profile saved.';
      });
    }
  }

  String? _accountProblem() {
    final name = nameError(_name.text, 'name');
    if (name != null) return name;
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(_email.text.trim())) {
      return 'Enter a valid email address.';
    }
    if (_password.text.length < 8) {
      return 'Password must contain at least 8 characters.';
    }
    return null;
  }

  Future<void> _createAccount() async {
    if (saving) return;
    final problem = _accountProblem();
    if (problem != null) {
      setState(() => message = problem);
      return;
    }
    setState(() {
      saving = true;
      message = null;
    });
    try {
      await widget.session.auth.upgradeGuest(_email.text, _password.text);
      await widget.session.users.upgradeProfile(
        profile.uid,
        name: _name.text,
        email: _email.text,
      );
      _changed(_copy(fullName: _name.text.trim(), email: _email.text.trim()));
      _password.clear();
      if (mounted) {
        setState(() => message = 'Account created. Your data is kept.');
      }
    } catch (e) {
      if (mounted) setState(() => message = AuthService.messageFor(e));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  UserProfile _copy({String? fullName, String? email}) => UserProfile(
    uid: profile.uid,
    fullName: fullName ?? profile.fullName,
    email: email ?? profile.email,
    role: profile.role,
    dailyBudget: profile.dailyBudget,
  );

  Future<void> _logout() async {
    if (profile.isGuest) {
      final leave = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Log out of guest?'),
          content: const Text(
            'Your guest data will be lost. Create an account first to keep it.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Log out'),
            ),
          ],
        ),
      );
      if (leave != true) return;
    }
    if (!mounted) return;
    Navigator.of(context).pop();
    await widget.session.auth.logout();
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
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final guest = profile.isGuest;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: RoundIconButton(
                icon: Icons.arrow_back,
                tooltip: 'Back',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(height: 12),
            const ScreenHeader(eyebrow: 'Your account', title: 'Profile'),
            SectionCard(
              color: guest ? AppColors.pink : AppColors.blueSoft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Label('Signed in as'),
                  const SizedBox(height: 6),
                  Text(
                    guest ? 'Guest' : profile.email,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Pill(
                    guest ? 'GUEST' : profile.role.toUpperCase(),
                    icon: guest ? Icons.person_outline : Icons.lock_outline,
                    color: AppColors.ink,
                    textColor: Colors.white,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            if (guest) ...[
              const Text(
                'Create an account to keep your data',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 16),
              _field('Full name', _name, hint: 'Juan Dela Cruz'),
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
            ] else
              _field('Full name', _name),
            if (message != null) ...[
              Text(
                message!,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
            ],
            PopButton(
              label: saving
                  ? 'Saving...'
                  : guest
                  ? 'Create account'
                  : 'Save profile',
              icon: guest ? Icons.person_add_alt : Icons.check,
              color: AppColors.blue,
              onPressed: saving ? null : (guest ? _createAccount : _save),
            ),
            const SizedBox(height: 14),
            PopButton(label: 'Log out', icon: Icons.logout, onPressed: _logout),
          ],
        ),
      ),
    );
  }
}
