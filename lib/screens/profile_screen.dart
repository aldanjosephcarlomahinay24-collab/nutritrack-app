import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../models/user_profile.dart';
import '../services/app_session.dart';
import '../utils/validation.dart';
import '../widgets/section_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.session});

  final AppSession session;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final _name = TextEditingController(
    text: widget.session.profile.fullName,
  );
  bool saving = false;
  String? message;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (saving) return;
    final problem = nameError(_name.text, 'name');
    if (problem != null) {
      setState(() => message = problem);
      return;
    }
    setState(() => saving = true);
    final old = widget.session.profile;
    await widget.session.users.updateProfile(old.uid, name: _name.text);
    widget.session.onProfileChanged(
      UserProfile(
        uid: old.uid,
        fullName: _name.text.trim(),
        email: old.email,
        role: old.role,
        dailyBudget: old.dailyBudget,
      ),
    );
    if (mounted) {
      setState(() {
        saving = false;
        message = 'Profile saved.';
      });
    }
  }

  Future<void> _logout() async {
    Navigator.of(context).pop();
    await widget.session.auth.logout();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.session.profile;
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
              color: AppColors.blueSoft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Label('Signed in as'),
                  const SizedBox(height: 6),
                  Text(
                    p.email,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Pill(
                    p.role.toUpperCase(),
                    icon: Icons.lock_outline,
                    color: AppColors.ink,
                    textColor: Colors.white,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Label('Full name'),
            const SizedBox(height: 8),
            TextField(controller: _name),
            const SizedBox(height: 18),
            if (message != null) ...[
              Text(
                message!,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
            ],
            PopButton(
              label: saving ? 'Saving...' : 'Save profile',
              icon: Icons.check,
              color: AppColors.blue,
              onPressed: saving ? null : _save,
            ),
            const SizedBox(height: 14),
            PopButton(label: 'Log out', icon: Icons.logout, onPressed: _logout),
          ],
        ),
      ),
    );
  }
}
