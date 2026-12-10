class UserProfile {
  const UserProfile({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.role,
    required this.dailyBudget,
    this.sampleRequested = false,
  });

  final String uid;
  final String fullName;
  final String email;
  final String role;
  final double dailyBudget;
  final bool sampleRequested;

  String get firstName => fullName.trim().split(' ').first;

  /// A guest account has no email until it is turned into a normal account.
  bool get isGuest => email.isEmpty;

  factory UserProfile.fromMap(String uid, Map<String, dynamic> data) {
    return UserProfile(
      uid: uid,
      fullName: data['fullName'] as String? ?? '',
      email: data['email'] as String? ?? '',
      role: data['role'] as String? ?? 'student',
      dailyBudget: (data['dailyBudget'] as num?)?.toDouble() ?? 250,
      sampleRequested: data['sampleRequested'] as bool? ?? false,
    );
  }
}
