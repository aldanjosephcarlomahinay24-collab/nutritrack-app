import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_profile.dart';

class UserService {
  UserService(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('users').doc(uid);

  Future<void> createProfile({
    required String uid,
    required String name,
    required String email,
    bool sampleRequested = false,
  }) {
    return _doc(uid).set({
      'fullName': name.trim(),
      'email': email.trim(),
      'role': 'student',
      'dailyBudget': 250,
      'xp': 0,
      'level': 1,
      'itemsBought': 0,
      'sampleRequested': sampleRequested,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<UserProfile?> getProfile(String uid) async {
    final snap = await _doc(uid).get();
    final data = snap.data();
    return data == null ? null : UserProfile.fromMap(uid, data);
  }

  Future<void> updateProfile(String uid, {required String name}) {
    return _doc(uid).update({'fullName': name.trim()});
  }

  Future<void> upgradeProfile(
    String uid, {
    required String name,
    required String email,
  }) {
    return _doc(uid).update({'fullName': name.trim(), 'email': email.trim()});
  }

  Future<void> clearSampleRequest(String uid) =>
      _doc(uid).update({'sampleRequested': false});
}
