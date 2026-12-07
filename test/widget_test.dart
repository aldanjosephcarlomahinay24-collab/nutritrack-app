import 'package:flutter_test/flutter_test.dart';
import 'package:nutritrack/data/meal_store.dart';
import 'package:nutritrack/models/meal.dart';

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
}
