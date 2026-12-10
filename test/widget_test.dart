import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutritrack/data/meal_store.dart';
import 'package:nutritrack/models/meal.dart';
import 'package:nutritrack/screens/meal_plan_screen.dart';

void main() {
  test('totals add up today\'s meals', () {
    final store = MealStore();
    final now = DateTime.now();
    store.addMeal(
      name: 'Adobo',
      type: MealType.lunch,
      eatenAt: now,
      cost: 95,
      calories: 620,
      protein: 34,
    );
    store.addMeal(
      name: 'Banana cue',
      type: MealType.snack,
      eatenAt: now,
      cost: 45,
      calories: 240,
      protein: 1.5,
    );
    expect(store.today.cost, 140);
    expect(store.today.calories, 860);
    expect(store.today.protein, 35.5);
  });

  test('editing and deleting a meal updates the totals', () {
    final store = MealStore();
    store.addMeal(
      name: 'Adobo',
      type: MealType.lunch,
      eatenAt: DateTime.now(),
      cost: 95,
    );
    final meal = store.todayMeals.first;
    store.updateMeal(meal.copyWith(cost: 80));
    expect(store.todaySpend, 80);
    store.deleteMeal(meal.id);
    expect(store.todaySpend, 0);
  });

  test('streak counts days in a row with a logged meal', () {
    final store = MealStore();
    final now = DateTime.now();
    for (var d = 0; d < 3; d++) {
      store.addMeal(
        name: 'Meal',
        type: MealType.lunch,
        eatenAt: now.subtract(Duration(days: d)),
        cost: 50,
      );
    }
    expect(store.currentStreak, 3);
    expect(store.bestStreak, 3);
  });

  test('bought shopping items move to the pantry and earn XP', () {
    final store = MealStore();
    store.addPantryItem('Eggs', 6);
    store.addShoppingItem('Eggs', 12);
    store.addShoppingItem('Garlic', 1);
    store.toggleBought(store.shoppingList.first.id);
    final moved = store.moveBoughtToPantry();
    expect(moved, 1);
    expect(store.shoppingList.length, 1);
    expect(store.pantry.single.quantity, 18);
    expect(store.xpFromShopping, MealStore.xpPerItemBought);
  });

  test('XP adds up from meals and budget days and sets the level', () {
    final store = MealStore(dailyBudget: 100);
    final now = DateTime.now();
    for (var d = 0; d < 9; d++) {
      store.addMeal(
        name: 'Meal',
        type: MealType.lunch,
        eatenAt: now.subtract(Duration(days: d)),
        cost: 80,
      );
    }
    store.addMeal(
      name: 'Big dinner',
      type: MealType.dinner,
      eatenAt: now,
      cost: 80,
    );
    expect(store.xpFromMeals, 100);
    expect(store.daysUnderBudget, 8);
    expect(store.totalXp, 220);
    expect(store.level, 2);
    expect(store.xpToNextLevel, 80);
    expect(store.badges.firstWhere((b) => b.title == 'Full week').earned, true);
  });

  testWidgets('checking a planned meal logs it, unchecking undoes it', (
    tester,
  ) async {
    final store = MealStore()
      ..addPlanned(
        weekday: DateTime.now().weekday,
        type: MealType.lunch,
        name: 'Chicken adobo + rice',
        cost: 95,
        calories: 620,
      );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: MealPlanScreen(store: store)),
      ),
    );
    await tester.tap(find.byIcon(Icons.check).first);
    await tester.pump();
    expect(store.todayMeals.length, 1);
    expect(store.todaySpend, greaterThan(0));
    await tester.tap(find.byIcon(Icons.check).first);
    await tester.pump();
    expect(store.todayMeals, isEmpty);
  });

  test('each day has its own budget', () {
    final store = MealStore(dailyBudget: 250);
    store.setDayBudget(1, 150);
    expect(store.dayBudget(1), 150);
    expect(store.dayBudget(2), 250);
    store.setDayBudget(1, 200, everyDay: true);
    expect(store.weekBudget, 1400);
  });

  test('planned meals can be added, edited and deleted', () {
    final store = MealStore();
    store.addPlanned(
      weekday: 3,
      type: MealType.dinner,
      name: 'Tinola',
      cost: 60,
    );
    final meal = store.plannedOn(3).single;
    store.updatePlanned(meal.copyWith(cost: 70));
    expect(store.plannedCost(3), 70);
    store.deletePlanned(meal.id);
    expect(store.plannedOn(3), isEmpty);
  });

  test('pantry keeps units and removes an item at zero', () {
    final store = MealStore();
    store.addPantryItem('Rice', 2, unit: 'kg', category: 'Grains');
    final rice = store.pantry.single;
    expect(rice.quantityLabel, '2 kg');
    store.changePantryQuantity(rice.id, -1.75);
    expect(store.pantry.single.isLow, true);
    store.changePantryQuantity(rice.id, -0.25);
    expect(store.pantry, isEmpty);
  });

  test('your own goals can be checked for today', () {
    final store = MealStore();
    store.addCustomGoal('Drink water');
    final goal = store.customGoals.single;
    expect(goal.doneToday, false);
    store.toggleCustomGoal(goal.id);
    expect(store.customGoals.single.doneToday, true);
  });

  test('bought items keep their unit and category in the pantry', () {
    final store = MealStore();
    store.addShoppingItem('Chicken', 1.5, unit: 'kg', category: 'Protein');
    store.toggleBought(store.shoppingList.single.id);
    store.moveBoughtToPantry();
    final item = store.pantry.single;
    expect(item.quantityLabel, '1.5 kg');
    expect(item.category, 'Protein');
  });

  test('checking a planned meal fills Fuel with its macros', () {
    final store = MealStore();
    store.addPlanned(
      weekday: DateTime.now().weekday,
      type: MealType.dinner,
      name: 'Tinola',
      cost: 60,
      calories: 400,
      protein: 30,
    );
    expect(store.plannedNotEatenToday.length, 1);
    store.logPlanned(store.plannedNotEatenToday.single);
    expect(store.plannedNotEatenToday, isEmpty);
    expect(store.today.protein, 30);
    expect(store.today.calories, 400);
  });

  test('two breakfast foods count as one meal and earn XP once', () {
    final store = MealStore();
    final now = DateTime.now();
    for (final (name, type) in [
      ('Rice', MealType.breakfast),
      ('Egg', MealType.breakfast),
      ('Adobo', MealType.lunch),
    ]) {
      store.addMeal(name: name, type: type, eatenAt: now, cost: 20);
    }
    expect(store.mealsToday, 2);
    expect(store.foodsLogged, 3);
    expect(store.xpFromMeals, 2 * MealStore.xpPerMeal);
  });

  test('undo brings back a deleted meal with the same id', () {
    final store = MealStore();
    store.addMeal(
      name: 'Dinner',
      type: MealType.dinner,
      eatenAt: DateTime.now(),
      cost: 60,
      calories: 200,
    );
    final meal = store.todayMeals.single;
    store.deleteMeal(meal.id);
    expect(store.todayMeals, isEmpty);
    store.undo();
    expect(store.todayMeals.single.id, meal.id);
    expect(store.today.calories, 200);
    store.undo();
    expect(store.todayMeals.length, 1);
  });

  test('undo reverses a move to the pantry, including XP', () {
    final store = MealStore();
    store.addPantryItem('Rice', 2, unit: 'kg');
    store.addShoppingItem('Rice', 1, unit: 'kg');
    store.addShoppingItem('Garlic', 1);
    store.toggleBought(store.shoppingList.first.id);
    final xp = store.totalXp;
    store.moveBoughtToPantry();
    expect(store.pantry.single.quantity, 3);
    store.undo();
    expect(store.pantry.single.quantity, 2);
    expect(store.shoppingList.length, 2);
    expect(store.shoppingList.first.bought, true);
    expect(store.totalXp, xp);
  });

  test('a planned meal is logged once and linked by id', () {
    final store = MealStore();
    store.addPlanned(
      weekday: DateTime.now().weekday,
      type: MealType.lunch,
      name: 'Sinigang',
      cost: 90,
    );
    final plan = store.plannedOn(DateTime.now().weekday).single;
    expect(store.logPlanned(plan), true);
    expect(store.logPlanned(plan), false);
    expect(store.todayMeals.single.plannedId, plan.id);
    store.updatePlanned(plan.copyWith(name: 'Tinola'));
    expect(store.plannedNotEatenToday, isEmpty);
  });

  test('food logged in Fuel shows as unplanned for that day', () {
    final store = MealStore();
    store.addPlanned(
      weekday: DateTime.now().weekday,
      type: MealType.lunch,
      name: 'Sinigang',
      cost: 90,
    );
    store.addMeal(
      name: 'Fries',
      type: MealType.snack,
      eatenAt: DateTime.now(),
      cost: 60,
    );
    expect(store.unplannedOn(DateTime.now()).single.name, 'Fries');
    expect(store.plannedNotEatenToday.single.name, 'Sinigang');
  });
}
