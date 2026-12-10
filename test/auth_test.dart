import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutritrack/data/meal_store.dart';
import 'package:nutritrack/models/meal.dart';
import 'package:nutritrack/services/auth_service.dart';
import 'package:nutritrack/services/cloud_sync.dart';
import 'package:nutritrack/services/user_service.dart';

void main() {
  test('register creates a student profile', () async {
    final auth = AuthService(MockFirebaseAuth());
    final db = FakeFirebaseFirestore();
    final users = UserService(db);
    final cred = await auth.register('ana@usjr.edu.ph', 'secret123');
    await users.createProfile(
      uid: cred.user!.uid,
      name: 'Ana Cruz',
      email: 'ana@usjr.edu.ph',
    );
    final profile = await users.getProfile(cred.user!.uid);
    expect(profile!.role, 'student');
    expect(profile.firstName, 'Ana');
  });

  test('a guest gets a saved account with no email', () async {
    final auth = AuthService(MockFirebaseAuth());
    final db = FakeFirebaseFirestore();
    final users = UserService(db);
    final cred = await auth.continueAsGuest();
    expect(cred.user!.isAnonymous, isTrue);
    await users.createProfile(uid: cred.user!.uid, name: 'Guest', email: '');
    final guest = await users.getProfile(cred.user!.uid);
    expect(guest!.isGuest, isTrue);

    await users.upgradeProfile(
      cred.user!.uid,
      name: 'Ana Cruz',
      email: 'ana@usjr.edu.ph',
    );
    final upgraded = await users.getProfile(cred.user!.uid);
    expect(upgraded!.isGuest, isFalse);
    expect(upgraded.firstName, 'Ana');
    expect(upgraded.uid, cred.user!.uid);
  });

  test('meals, pantry and XP are saved under the user', () async {
    final db = FakeFirebaseFirestore();
    await db.collection('users').doc('u1').set({'role': 'student'});
    final store = MealStore();
    await CloudSync(db, 'u1').attach(store);
    store.addMeal(
      name: 'Adobo',
      type: MealType.lunch,
      eatenAt: DateTime.now(),
      cost: 95,
      calories: 620,
    );
    store.addShoppingItem('Eggs', 12);
    store.toggleBought(store.shoppingList.single.id);
    store.moveBoughtToPantry();
    await Future<void>.delayed(Duration.zero);

    final user = await db.collection('users').doc('u1').get();
    expect(user.data()!['xp'], store.totalXp);
    expect(user.data()!['itemsBought'], 1);

    final again = MealStore();
    await CloudSync(db, 'u1').attach(again);
    expect(again.todayMeals.single.name, 'Adobo');
    expect(again.pantry.single.name, 'Eggs');
    expect(again.totalXp, store.totalXp);
  });

  test('another account starts with its own empty data', () async {
    final db = FakeFirebaseFirestore();
    final a = MealStore();
    await CloudSync(db, 'a').attach(a);
    await db.collection('users').doc('a').set({'role': 'student'});
    a.addMeal(
      name: 'Adobo',
      type: MealType.lunch,
      eatenAt: DateTime.now(),
      cost: 95,
    );
    final b = MealStore();
    await CloudSync(db, 'b').attach(b);
    expect(b.isEmpty, true);
  });

  test('auth errors become plain messages', () {
    expect(
      AuthService.messageFor(Exception('x')),
      'Authentication failed. Please try again.',
    );
    expect(
      AuthService.messageFor(FirebaseAuthException(code: 'invalid-credential')),
      'Unable to sign in with these credentials.',
    );
    expect(
      AuthService.messageFor(
        FirebaseAuthException(code: 'internal-error', message: 'stack trace'),
      ),
      'Authentication failed. Please try again.',
    );
  });

  test('custom goals and budget are saved to the account', () async {
    final db = FakeFirebaseFirestore();
    await db.collection('users').doc('u1').set({'dailyBudget': 250});
    final store = MealStore();
    await CloudSync(db, 'u1').attach(store);
    store.setGoals({
      'meals': 4,
      'calories': 2000,
      'protein': 100,
      'carbs': 250,
      'fat': 60,
    });
    store.setDayBudget(1, 180, everyDay: true);
    await Future<void>.delayed(Duration.zero);
    final again = MealStore();
    await CloudSync(db, 'u1').attach(again);
    expect(again.mealsGoal, 4);
    expect(again.dailyBudget, 180);
    expect(again.proteinGoal, 100);
  });

  test('lowering the budget keeps XP already earned', () {
    final store = MealStore(dailyBudget: 250);
    final now = DateTime.now();
    for (var d = 1; d <= 3; d++) {
      store.addMeal(
        name: 'Meal',
        type: MealType.lunch,
        eatenAt: now.subtract(Duration(days: d)),
        cost: 200,
      );
    }
    final before = store.totalXp;
    store.setDayBudget(1, 150, everyDay: true);
    expect(store.daysUnderBudget, 3);
    expect(store.totalXp, before);
    expect(store.dailyBudget, 150);
  });
}
