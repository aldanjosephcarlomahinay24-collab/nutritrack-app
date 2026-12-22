import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutritrack/app_theme.dart';
import 'package:nutritrack/data/days.dart';
import 'package:nutritrack/data/game.dart';
import 'package:nutritrack/data/meal_store.dart';
import 'package:nutritrack/models/goal.dart';
import 'package:nutritrack/models/meal.dart';
import 'package:nutritrack/screens/main_navigation.dart';

// These tests use a store with no database, so they never touch Firebase.

// a meal at noon, [back] days ago
Meal meal(String id, int back, {int calories = 500, double cost = 50}) {
  DateTime day = daysBefore(today(), back);
  return Meal(
    id: id,
    name: 'Meal $id',
    type: MealType.lunch,
    eatenAt: DateTime(day.year, day.month, day.day, 12),
    cost: cost,
    calories: calories,
    protein: 20,
  );
}

Goal goal({
  Track track = Track.me,
  bool atMost = false,
  int target = 2,
  int back = 0,
  Map<String, int> log = const {},
}) {
  return Goal(
    id: 'g',
    name: 'Goal',
    track: track,
    atMost: atMost,
    target: target,
    from: dayKey(daysBefore(today(), back)),
    log: log,
  );
}

Future<void> openApp(WidgetTester tester, MealStore store) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildTheme(),
      home: MainNavigation(store: store, onLogOut: () {}),
    ),
  );
}

void main() {
  // ---------- meals ----------

  test('totals add up the meals of one day', () {
    MealStore store = MealStore();
    store.putMeal(meal('a', 0, calories: 620, cost: 95));
    store.putMeal(meal('b', 0, calories: 240, cost: 45));
    store.putMeal(meal('c', 1));
    expect(store.totalsOn(today()).calories, 860);
    expect(store.totalsOn(today()).cost, 140);
  });

  test('editing replaces a meal, deleting removes it', () {
    MealStore store = MealStore();
    store.putMeal(meal('a', 0, cost: 95));
    store.putMeal(meal('a', 0, cost: 80));
    expect(store.todayMeals.length, 1);
    expect(store.totalsOn(today()).cost, 80);
    store.deleteMeal('a');
    expect(store.hasMeals, false);
  });

  test('streak counts days in a row and keeps going from yesterday', () {
    MealStore store = MealStore();
    store.putMeal(meal('a', 1));
    store.putMeal(meal('b', 2));
    store.putMeal(meal('c', 4));
    expect(store.currentStreak, 2);
    expect(store.game.bestStreak, 2);
  });

  test('a damaged record is skipped', () {
    expect(Meal.fromMap('x', {'name': 'No date'}), null);
    expect(Goal.fromMap('x', {'name': 'No target'}), null);
  });

  // ---------- game ----------

  test('3 meals in a day = 30 XP + 20 bonus', () {
    Game game = Game([meal('a', 0), meal('b', 0), meal('c', 0)], []);
    expect(game.xp, 50);
    expect(game.fullDays, 1);
  });

  test('100 XP = level 2', () {
    List<Meal> meals = [];
    for (int i = 0; i < 10; i++) {
      meals.add(meal('$i', i * 2));
    }
    Game game = Game(meals, []);
    expect(game.level, 2);
    expect(game.xpIntoLevel, 0);
  });

  // ---------- goals ----------

  test('a goal you tick gives 15 XP once it reaches the target', () {
    MealStore store = MealStore();
    store.putGoal(goal());
    store.countGoal(store.activeGoals.first, 1);
    expect(store.game.xp, 0);
    store.countGoal(store.activeGoals.first, 1);
    expect(store.game.xp, Game.xpPerGoal);
    store.countGoal(store.activeGoals.first, 1);
    expect(store.game.xp, Game.xpPerGoal);
  });

  test('"at most" goals pay only when the day is over', () {
    Goal budget = goal(track: Track.cost, atMost: true, target: 60, back: 1);
    expect(Game([meal('a', 0)], [budget]).goalsDone, 0);
    expect(Game([meal('a', 1)], [budget]).goalsDone, 1);
  });

  test('a new target keeps the XP of past days', () {
    String yesterday = dayKey(daysBefore(today(), 1));
    MealStore store = MealStore();
    store.putGoal(goal(back: 1, log: {yesterday: 2}));
    store.editGoal(
      store.activeGoals.first,
      name: 'Goal',
      track: Track.me,
      atMost: false,
      target: 9,
    );
    expect(store.activeGoals.length, 1);
    expect(store.activeGoals.first.target, 9);
    expect(store.game.xp, Game.xpPerGoal);
  });

  test('making and deleting a goal on the same day gives no XP', () {
    MealStore store = MealStore();
    store.putGoal(goal(target: 1));
    store.countGoal(store.activeGoals.first, 1);
    store.deleteGoal(store.activeGoals.first);
    expect(store.game.xp, 0);
  });

  test('removing samples leaves your own meals', () {
    MealStore store = MealStore();
    store.addSamples();
    store.putMeal(meal('mine', 0));
    store.removeSamples();
    expect(store.hasSamples, false);
    expect(store.todayMeals.length, 1);
  });

  // ---------- screens ----------

  testWidgets('every tab opens, and there is no pantry', (tester) async {
    MealStore store = MealStore();
    store.addSamples();
    await openApp(tester, store);
    expect(find.text('PANTRY'), findsNothing);
    await tester.tap(find.text('FUEL').last);
    await tester.pumpAndSettle();
    expect(find.text('14-DAY HISTORY'), findsOneWidget);
    await tester.tap(find.text('XP').last);
    await tester.pumpAndSettle();
    expect(find.text('QUEST LOG'), findsOneWidget);
    await tester.tap(find.text('PLAN').last);
    await tester.pumpAndSettle();
    expect(find.text('Meal plan'), findsOneWidget);
    await tester.tap(find.text('PROFILE').last);
    await tester.pumpAndSettle();
    expect(find.text('DAILY BUDGET (₱)'), findsOneWidget);
  });

  testWidgets('a cost with a comma shows an error', (tester) async {
    MealStore store = MealStore();
    await openApp(tester, store);
    await tester.tap(find.text('FUEL').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Log a meal'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Feast');
    await tester.enterText(find.byType(TextField).at(1), '1,200');
    await tester.pump();
    await tester.ensureVisible(find.text('Save meal'));
    await tester.tap(find.text('Save meal'));
    await tester.pump();
    expect(find.textContaining('Cost must be a number'), findsOneWidget);
    expect(store.hasMeals, false);
  });
}
