import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/goal.dart';
import '../models/meal.dart';
import '../models/profile.dart';


class DatabaseService {
  DatabaseService(this.uid);

  final String uid;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get _user {
    return _db.collection('users').doc(uid);
  }


  Stream<Profile> profileStream(String email) {
    return _user.snapshots().map((snapshot) {
      return Profile.fromMap(snapshot.data() ?? {}, email);
    });
  }

  Future<void> saveProfile(Profile profile) {
    return _user.set(profile.toMap(), SetOptions(merge: true));
  }

  
  Stream<List<Meal>> mealsStream() {
    return _user.collection('meals').snapshots().map((snapshot) {
      List<Meal> meals = [];
      for (var doc in snapshot.docs) {
        Meal? meal = Meal.fromMap(doc.id, doc.data());
        if (meal != null) {
          meals.add(meal);
        }
      }
      return meals;
    });
  }

  Future<void> saveMeal(Meal meal) {
    return _user.collection('meals').doc(meal.id).set(meal.toMap());
  }

  Future<void> deleteMeal(String id) {
    return _user.collection('meals').doc(id).delete();
  }


  Stream<List<Goal>> goalsStream() {
    return _user.collection('goals').snapshots().map((snapshot) {
      List<Goal> goals = [];
      for (var doc in snapshot.docs) {
        Goal? goal = Goal.fromMap(doc.id, doc.data());
        if (goal != null) {
          goals.add(goal);
        }
      }
      return goals;
    });
  }

  Future<void> saveGoal(Goal goal) {
    return _user.collection('goals').doc(goal.id).set(goal.toMap());
  }

  Future<void> deleteGoal(String id) {
    return _user.collection('goals').doc(id).delete();
  }
}
