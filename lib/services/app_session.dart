import 'package:flutter/widgets.dart';

import '../models/user_profile.dart';
import 'auth_service.dart';
import 'user_service.dart';

class AppSession extends InheritedWidget {
  const AppSession({
    super.key,
    required this.auth,
    required this.users,
    required this.profile,
    required this.onProfileChanged,
    required super.child,
  });

  final AuthService auth;
  final UserService users;
  final UserProfile profile;
  final void Function(UserProfile) onProfileChanged;

  static AppSession? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppSession>();

  @override
  bool updateShouldNotify(AppSession oldWidget) => profile != oldWidget.profile;
}
