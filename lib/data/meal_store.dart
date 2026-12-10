import 'package:flutter/material.dart';

import '../models/custom_goal.dart';
import '../models/meal.dart';
import '../models/pantry_item.dart';
import '../models/planned_meal.dart';
import '../models/shopping_item.dart';

class DayTotals {
  const DayTotals(this.calories, this.protein, this.carbs, this.fat, this.cost);

  final int calories;
  final double protein;
  final double carbs;
  final double fat;
  final double cost;
}

class MealStore extends ChangeNotifier {
  MealStore({
    this.userName = 'Aldan',
    double dailyBudget = 250,
    this.calorieGoal = 2200,
    this.proteinGoal = 120,
    this.carbsGoal = 275,
    this.fatGoal = 70,
    this.mealsGoal = 3,
  }) : _dayBudgets = {for (var d = 1; d <= 7; d++) d: dailyBudget};

  static const weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  String userName;
  final Map<int, double> _dayBudgets;
  int calorieGoal;
  double proteinGoal;
  double carbsGoal;
  double fatGoal;
  int mealsGoal;
  final List<Meal> _meals = [];
  final List<PantryItem> _pantry = [];
  final List<ShoppingItem> _shopping = [];
  final List<PlannedMeal> _plan = [];
  final List<CustomGoal> _customGoals = [];
  int _itemsBought = 0;
  int _nextId = 1;

  StoreWriter? writer;

  _Snapshot? _undo;

  bool get canUndo => _undo != null;

  void _checkpoint() {
    _undo = _Snapshot(
      List.of(_meals),
      List.of(_pantry),
      List.of(_shopping),
      List.of(_plan),
      List.of(_customGoals),
      _itemsBought,
    );
  }

  void _restore<T>(
    List<T> current,
    List<T> saved,
    int Function(T) id,
    void Function(T)? save,
    void Function(int)? delete,
  ) {
    final savedIds = {for (final s in saved) id(s)};
    for (final c in current) {
      if (!savedIds.contains(id(c))) delete?.call(id(c));
    }
    for (final s in saved) {
      if (!current.any((c) => identical(c, s))) save?.call(s);
    }
    current
      ..clear()
      ..addAll(saved);
  }

  void undo() {
    final s = _undo;
    if (s == null) return;
    _undo = null;
    final w = writer;
    _restore(_meals, s.meals, (m) => m.id, w?.saveMeal, w?.deleteMeal);
    _restore(_pantry, s.pantry, (m) => m.id, w?.savePantry, w?.deletePantry);
    _restore(
      _shopping,
      s.shopping,
      (m) => m.id,
      w?.saveShopping,
      w?.deleteShopping,
    );
    _restore(_plan, s.plan, (m) => m.id, w?.savePlanned, w?.deletePlanned);
    _restore(
      _customGoals,
      s.goals,
      (m) => m.id,
      w?.saveCustomGoal,
      w?.deleteCustomGoal,
    );
    _itemsBought = s.itemsBought;
    _saved();
  }

  void _saved() {
    writer?.saveStats(itemsBought: _itemsBought, xp: totalXp, level: level);
    notifyListeners();
  }

  void setProfile({required String name}) {
    userName = name;
    notifyListeners();
  }

  Map<String, num> get goals => {
    'meals': mealsGoal,
    'calories': calorieGoal,
    'protein': proteinGoal,
    'carbs': carbsGoal,
    'fat': fatGoal,
  };

  double get dailyBudget => budgetOn(DateTime.now());

  double dayBudget(int weekday) => _dayBudgets[weekday] ?? 250;

  double get weekBudget => _dayBudgets.values.fold(0.0, (a, b) => a + b);

  Map<String, num> get _budgetMap => {
    for (final e in _dayBudgets.entries) '${e.key}': e.value,
  };

  void applyGoals(Map<String, dynamic> g) {
    mealsGoal = (g['meals'] as num? ?? mealsGoal).toInt();
    calorieGoal = (g['calories'] as num? ?? calorieGoal).toInt();
    proteinGoal = (g['protein'] as num? ?? proteinGoal).toDouble();
    carbsGoal = (g['carbs'] as num? ?? carbsGoal).toDouble();
    fatGoal = (g['fat'] as num? ?? fatGoal).toDouble();
    notifyListeners();
  }

  void loadSettings(Map<String, dynamic> profile) {
    final budgets = profile['budgets'];
    if (budgets is Map) {
      budgets.forEach((k, v) {
        _dayBudgets[int.parse('$k')] = (v as num).toDouble();
      });
    } else if (profile['dailyBudget'] is num) {
      for (var d = 1; d <= 7; d++) {
        _dayBudgets[d] = (profile['dailyBudget'] as num).toDouble();
      }
    }
    final history = profile['goalHistory'];
    if (history is List) {
      _goalHistory
        ..clear()
        ..addAll(history.map((e) => Map<String, dynamic>.from(e as Map)));
    }
    final goals = profile['goals'];
    if (goals is Map) applyGoals(goals.cast<String, dynamic>());
    notifyListeners();
  }

  void _remember() {
    final today = CustomGoal.todayKey();
    if (_goalHistory.isNotEmpty && _goalHistory.last['from'] == today) return;
    _goalHistory.add({
      'from': today,
      'previousBudgets': _budgetMap,
      'previousProtein': proteinGoal,
    });
  }

  void _saveSettings() {
    writer?.saveSettings({
      'goals': goals,
      'budgets': _budgetMap,
      'goalHistory': _goalHistory,
      'dailyBudget': dailyBudget,
    });
    _saved();
  }

  void setGoals(Map<String, num> g) {
    _remember();
    applyGoals(g);
    _saveSettings();
  }

  void setDayBudget(int weekday, double budget, {bool everyDay = false}) {
    _remember();
    if (everyDay) {
      for (var d = 1; d <= 7; d++) {
        _dayBudgets[d] = budget;
      }
    } else {
      _dayBudgets[weekday] = budget;
    }
    _saveSettings();
  }

  double budgetOn(DateTime day) {
    Map<String, dynamic> budgets = _budgetMap;
    for (final entry in _goalHistory.reversed) {
      if (!day.isBefore(DateTime.parse(entry['from'] as String))) break;
      budgets = Map<String, dynamic>.from(entry['previousBudgets'] as Map);
    }
    return (budgets['${day.weekday}'] as num? ?? 250).toDouble();
  }

  double proteinOn(DateTime day) {
    num value = proteinGoal;
    for (final entry in _goalHistory.reversed) {
      if (!day.isBefore(DateTime.parse(entry['from'] as String))) break;
      value = entry['previousProtein'] as num;
    }
    return value.toDouble();
  }

  void loadFromCloud({
    required List<Meal> meals,
    required List<PantryItem> pantry,
    required List<ShoppingItem> shopping,
    required int itemsBought,
    List<PlannedMeal> plan = const [],
    List<CustomGoal> customGoals = const [],
  }) {
    _plan
      ..clear()
      ..addAll(plan);
    _customGoals
      ..clear()
      ..addAll(customGoals);
    _meals
      ..clear()
      ..addAll(meals);
    _pantry
      ..clear()
      ..addAll(pantry);
    _shopping
      ..clear()
      ..addAll(shopping);
    _itemsBought = itemsBought;
    final ids = [
      ...meals.map((m) => m.id),
      ...pantry.map((p) => p.id),
      ...shopping.map((s) => s.id),
      ...plan.map((m) => m.id),
      ...customGoals.map((g) => g.id),
    ];
    _nextId = ids.isEmpty ? 1 : ids.reduce((a, b) => a > b ? a : b) + 1;
    notifyListeners();
  }

  bool get isEmpty =>
      _meals.isEmpty && _pantry.isEmpty && _shopping.isEmpty && _plan.isEmpty;

  List<Meal> mealsOn(DateTime day) {
    final list = _meals
        .where((m) => DateUtils.isSameDay(m.eatenAt, day))
        .toList();
    list.sort((a, b) => a.eatenAt.compareTo(b.eatenAt));
    return list;
  }

  List<Meal> get todayMeals => mealsOn(DateTime.now());

  DayTotals totalsOn(DateTime day) {
    final meals = mealsOn(day);
    return DayTotals(
      meals.fold(0, (sum, m) => sum + m.calories),
      meals.fold(0.0, (sum, m) => sum + m.protein),
      meals.fold(0.0, (sum, m) => sum + m.carbs),
      meals.fold(0.0, (sum, m) => sum + m.fat),
      totalCost(meals),
    );
  }

  DayTotals get today => totalsOn(DateTime.now());
  double get todaySpend => today.cost;

  double get weekSpend {
    final start = DateUtils.dateOnly(DateTime.now())
        .subtract(const Duration(days: 6));
    return totalCost(_meals.where((m) => !m.eatenAt.isBefore(start)).toList());
  }

  List<int> calorieHistory(int days) {
    final today = DateUtils.dateOnly(DateTime.now());
    return [
      for (var i = days - 1; i >= 0; i--)
        totalsOn(today.subtract(Duration(days: i))).calories,
    ];
  }

  bool _loggedOn(DateTime day) => mealsOn(day).isNotEmpty;

  int get currentStreak {
    var day = DateUtils.dateOnly(DateTime.now());
    if (!_loggedOn(day)) day = day.subtract(const Duration(days: 1));
    var streak = 0;
    while (_loggedOn(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get bestStreak {
    if (_meals.isEmpty) return 0;
    final sorted =
        _meals.map((m) => DateUtils.dateOnly(m.eatenAt)).toSet().toList()
          ..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < sorted.length; i++) {
      run = sorted[i].difference(sorted[i - 1]).inDays == 1 ? run + 1 : 1;
      if (run > best) best = run;
    }
    return best;
  }

  String get greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  static const xpPerMeal = 10;
  static const xpPerBudgetDay = 15;
  static const xpPerItemBought = 5;
  static const xpPerLevel = 150;

  List<DateTime> get _loggedDays =>
      _meals.map((m) => DateUtils.dateOnly(m.eatenAt)).toSet().toList()..sort();

  int mealsOnDay(DateTime day) =>
      mealsOn(day).map((m) => m.type).toSet().length;

  int get mealsToday => mealsOnDay(DateTime.now());

  int get mealsLogged => _loggedDays.fold(0, (sum, d) => sum + mealsOnDay(d));

  int get foodsLogged => _meals.length;

  int get daysUnderBudget {
    final today = DateUtils.dateOnly(DateTime.now());
    return _loggedDays
        .where((d) => d.isBefore(today))
        .where((d) => totalsOn(d).cost <= budgetOn(d))
        .length;
  }

  int get proteinGoalDays =>
      _loggedDays.where((d) => totalsOn(d).protein >= proteinOn(d)).length;

  final List<Map<String, dynamic>> _goalHistory = [];

  List<Map<String, dynamic>> get goalHistory => List.unmodifiable(_goalHistory);

  int get xpFromMeals => mealsLogged * xpPerMeal;
  int get xpFromBudget => daysUnderBudget * xpPerBudgetDay;
  int get xpFromShopping => _itemsBought * xpPerItemBought;

  int get totalXp => xpFromMeals + xpFromBudget + xpFromShopping;

  int get level => totalXp ~/ xpPerLevel + 1;
  int get xpIntoLevel => totalXp % xpPerLevel;
  int get xpToNextLevel => xpPerLevel - xpIntoLevel;

  String get levelTitle {
    const titles = [
      'Rookie Logger',
      'Meal Tracker',
      'Budget Cook',
      'Pantry Pro',
      'Nutrition Boss',
    ];
    return titles[(level - 1).clamp(0, titles.length - 1)];
  }

  List<AchievementBadge> get badges => [
    AchievementBadge(
      'First bite',
      'Log your first meal',
      Icons.restaurant,
      mealsLogged,
      1,
    ),
    AchievementBadge(
      'On a roll',
      'Reach a 3-day streak',
      Icons.local_fire_department,
      bestStreak,
      3,
    ),
    AchievementBadge(
      'Full week',
      'Reach a 7-day streak',
      Icons.calendar_month,
      bestStreak,
      7,
    ),
    AchievementBadge(
      'Budget boss',
      'Stay under budget 5 days',
      Icons.savings_outlined,
      daysUnderBudget,
      5,
    ),
    AchievementBadge(
      'Protein hit',
      'Hit your protein goal',
      Icons.fitness_center,
      proteinGoalDays,
      1,
    ),
    AchievementBadge(
      'Stocked up',
      'Have 5 pantry items',
      Icons.kitchen_outlined,
      _pantry.length,
      5,
    ),
    AchievementBadge(
      'Smart shopper',
      'Buy 5 shopping items',
      Icons.shopping_cart_outlined,
      _itemsBought,
      5,
    ),
    AchievementBadge(
      'Level 5',
      'Reach level 5',
      Icons.military_tech_outlined,
      level,
      5,
    ),
  ];

  AchievementBadge? get nextBadge {
    final locked = badges.where((b) => !b.earned).toList()
      ..sort((a, b) => b.progress.compareTo(a.progress));
    return locked.isEmpty ? null : locked.first;
  }

  List<PantryItem> get pantry => List.unmodifiable(_pantry);

  void addMeal({
    required String name,
    required MealType type,
    required DateTime eatenAt,
    required double cost,
    int calories = 0,
    double protein = 0,
    double carbs = 0,
    double fat = 0,
    int? plannedId,
  }) {
    final meal = Meal(
      id: _nextId++,
      name: name,
      type: type,
      eatenAt: eatenAt,
      cost: cost,
      calories: calories,
      protein: protein,
      carbs: carbs,
      fat: fat,
      plannedId: plannedId,
    );
    _meals.add(meal);
    writer?.saveMeal(meal);
    _saved();
  }

  void updateMeal(Meal meal) {
    final index = _meals.indexWhere((m) => m.id == meal.id);
    if (index == -1) return;
    _meals[index] = meal;
    writer?.saveMeal(meal);
    _saved();
  }

  void deleteMeal(int id) {
    _checkpoint();
    _meals.removeWhere((m) => m.id == id);
    writer?.deleteMeal(id);
    _saved();
  }

  void addPantryItem(
    String name,
    double quantity, {
    String unit = 'pcs',
    String category = 'Other',
    DateTime? expiresOn,
  }) {
    final index = _pantry.indexWhere(
      (p) => p.name.toLowerCase() == name.toLowerCase() && p.unit == unit,
    );
    final PantryItem saved;
    if (index == -1) {
      saved = PantryItem(
        id: _nextId++,
        name: name,
        quantity: quantity,
        unit: unit,
        category: category,
        expiresOn: expiresOn,
      );
      _pantry.add(saved);
    } else {
      saved = _pantry[index].copyWith(
        quantity: _pantry[index].quantity + quantity,
        expiresOn: expiresOn,
      );
      _pantry[index] = saved;
    }
    writer?.savePantry(saved);
    _saved();
  }

  void updatePantryItem(PantryItem item) {
    final index = _pantry.indexWhere((p) => p.id == item.id);
    if (index == -1) return;
    _pantry[index] = item;
    writer?.savePantry(item);
    _saved();
  }

  void changePantryQuantity(int id, double delta) {
    final index = _pantry.indexWhere((p) => p.id == id);
    if (index == -1) return;
    final next = _pantry[index].quantity + delta;
    if (next <= 0) {
      removePantryItem(id);
      return;
    }
    updatePantryItem(_pantry[index].copyWith(quantity: next));
  }

  void removePantryItem(int id) {
    _checkpoint();
    _pantry.removeWhere((p) => p.id == id);
    writer?.deletePantry(id);
    _saved();
  }

  bool onShoppingList(String name) => _shopping.any(
    (s) => !s.bought && s.name.toLowerCase() == name.toLowerCase(),
  );

  List<PlannedMeal> plannedOn(int weekday) {
    final list = _plan.where((m) => m.weekday == weekday).toList();
    list.sort((a, b) => a.type.index.compareTo(b.type.index));
    return list;
  }

  double plannedCost(int weekday) =>
      plannedOn(weekday).fold(0.0, (sum, m) => sum + m.cost);

  void addPlanned({
    required int weekday,
    required MealType type,
    required String name,
    required double cost,
    int calories = 0,
    String source = 'campus',
    double protein = 0,
    double carbs = 0,
    double fat = 0,
  }) {
    final meal = PlannedMeal(
      id: _nextId++,
      weekday: weekday,
      type: type,
      name: name,
      cost: cost,
      calories: calories,
      source: source,
      protein: protein,
      carbs: carbs,
      fat: fat,
    );
    _plan.add(meal);
    writer?.savePlanned(meal);
    _saved();
  }

  void updatePlanned(PlannedMeal meal) {
    final index = _plan.indexWhere((m) => m.id == meal.id);
    if (index == -1) return;
    _plan[index] = meal;
    writer?.savePlanned(meal);
    _saved();
  }

  void deletePlanned(int id) {
    _checkpoint();
    _plan.removeWhere((m) => m.id == id);
    writer?.deletePlanned(id);
    _saved();
  }

  List<CustomGoal> get customGoals => List.unmodifiable(_customGoals);

  void addCustomGoal(String title) {
    final goal = CustomGoal(id: _nextId++, title: title);
    _customGoals.add(goal);
    writer?.saveCustomGoal(goal);
    _saved();
  }

  void toggleCustomGoal(int id) {
    final index = _customGoals.indexWhere((g) => g.id == id);
    if (index == -1) return;
    _customGoals[index] = _customGoals[index].toggled();
    writer?.saveCustomGoal(_customGoals[index]);
    _saved();
  }

  void renameCustomGoal(int id, String title) {
    final index = _customGoals.indexWhere((g) => g.id == id);
    if (index < 0) return;
    _customGoals[index] = _customGoals[index].renamed(title);
    writer?.saveCustomGoal(_customGoals[index]);
    _saved();
  }

  void deleteCustomGoal(int id) {
    _checkpoint();
    _customGoals.removeWhere((g) => g.id == id);
    writer?.deleteCustomGoal(id);
    _saved();
  }

  List<ShoppingItem> get shoppingList => List.unmodifiable(_shopping);

  int get boughtCount => _shopping.where((s) => s.bought).length;

  int get itemsBought => _itemsBought;

  void addShoppingItem(
    String name,
    double quantity, {
    String unit = 'pcs',
    String category = 'Other',
  }) {
    final item = ShoppingItem(
      id: _nextId++,
      name: name,
      quantity: quantity,
      unit: unit,
      category: category,
    );
    _shopping.add(item);
    writer?.saveShopping(item);
    _saved();
  }

  void toggleBought(int id) {
    final index = _shopping.indexWhere((s) => s.id == id);
    if (index == -1) return;
    _shopping[index] = _shopping[index].copyWith(
      bought: !_shopping[index].bought,
    );
    writer?.saveShopping(_shopping[index]);
    _saved();
  }

  void updateShoppingItem(ShoppingItem item) {
    final index = _shopping.indexWhere((s) => s.id == item.id);
    if (index == -1) return;
    _shopping[index] = item;
    writer?.saveShopping(item);
    _saved();
  }

  static const _slotHour = {
    MealType.breakfast: 8,
    MealType.lunch: 12,
    MealType.snack: 15,
    MealType.dinner: 19,
  };

  Meal? loggedFor(PlannedMeal meal, DateTime day) {
    for (final m in mealsOn(day)) {
      if (m.plannedId == meal.id) return m;
    }
    return null;
  }

  bool logPlanned(PlannedMeal meal, {DateTime? on}) {
    final now = DateTime.now();
    final day = on ?? now;
    if (loggedFor(meal, day) != null) return false;
    final at = DateUtils.isSameDay(day, now)
        ? now
        : DateUtils.dateOnly(day).add(Duration(hours: _slotHour[meal.type]!));
    addMeal(
      name: meal.name,
      type: meal.type,
      eatenAt: at,
      cost: meal.cost,
      calories: meal.calories,
      protein: meal.protein,
      carbs: meal.carbs,
      fat: meal.fat,
      plannedId: meal.id,
    );
    return true;
  }

  List<PlannedMeal> plannedNotEatenOn(DateTime day) =>
      plannedOn(day.weekday).where((m) => loggedFor(m, day) == null).toList();

  List<PlannedMeal> get plannedNotEatenToday =>
      plannedNotEatenOn(DateTime.now());

  List<Meal> unplannedOn(DateTime day) {
    final ids = {for (final m in plannedOn(day.weekday)) m.id};
    return mealsOn(day)
        .where((m) => m.plannedId == null || !ids.contains(m.plannedId))
        .toList();
  }

  void removeShoppingItem(int id) {
    _checkpoint();
    _shopping.removeWhere((s) => s.id == id);
    writer?.deleteShopping(id);
    _saved();
  }

  int moveBoughtToPantry() {
    _checkpoint();
    final bought = _shopping.where((s) => s.bought).toList();
    for (final item in bought) {
      addPantryItem(
        item.name,
        item.quantity,
        unit: item.unit,
        category: item.category,
      );
      writer?.deleteShopping(item.id);
    }
    _shopping.removeWhere((s) => s.bought);
    _itemsBought += bought.length;
    _saved();
    return bought.length;
  }

  void loadSampleData() {
    final today = DateUtils.dateOnly(DateTime.now());
    addPantryItem('Rice', 2, unit: 'kg', category: 'Grains');
    addPantryItem(
      'Eggs',
      6,
      category: 'Protein',
      expiresOn: today.add(const Duration(days: 9)),
    );
    addPantryItem(
      'Eggplant',
      3,
      category: 'Produce',
      expiresOn: today.add(const Duration(days: 2)),
    );
    addPantryItem('Instant noodles', 4, unit: 'packs', category: 'Grains');
    addPantryItem('Sardines', 1, unit: 'cans', category: 'Canned');
    const plan = [
      (
        1,
        MealType.breakfast,
        'Champorado',
        35.0,
        320,
        'pantry',
        7.0,
        62.0,
        5.0,
      ),
      (
        1,
        MealType.lunch,
        'Pork sinigang + rice',
        90.0,
        560,
        'campus',
        28.0,
        66.0,
        18.0,
      ),
      (
        1,
        MealType.dinner,
        'Tortang talong',
        40.0,
        420,
        'pantry',
        16.0,
        52.0,
        17.0,
      ),
      (
        2,
        MealType.breakfast,
        'Egg + rice',
        30.0,
        380,
        'pantry',
        14.0,
        55.0,
        10.0,
      ),
      (
        2,
        MealType.lunch,
        'Chicken adobo + rice',
        95.0,
        620,
        'campus',
        34.0,
        68.0,
        20.0,
      ),
      (
        2,
        MealType.dinner,
        'Pancit canton',
        45.0,
        450,
        'pantry',
        10.0,
        64.0,
        16.0,
      ),
      (
        3,
        MealType.breakfast,
        'Pandesal + coffee',
        45.0,
        380,
        'other',
        9.0,
        62.0,
        8.0,
      ),
      (
        3,
        MealType.lunch,
        'Lumpia + rice',
        80.0,
        540,
        'campus',
        18.0,
        70.0,
        20.0,
      ),
      (
        3,
        MealType.dinner,
        'Ginisang monggo',
        50.0,
        480,
        'pantry',
        22.0,
        70.0,
        9.0,
      ),
      (4, MealType.breakfast, 'Oatmeal', 25.0, 250, 'pantry', 9.0, 42.0, 5.0),
      (
        4,
        MealType.lunch,
        'Fried fish + rice',
        85.0,
        590,
        'campus',
        32.0,
        66.0,
        18.0,
      ),
      (
        4,
        MealType.dinner,
        'Egg fried rice',
        35.0,
        460,
        'pantry',
        14.0,
        64.0,
        15.0,
      ),
      (
        5,
        MealType.breakfast,
        'Banana + bread',
        30.0,
        300,
        'pantry',
        6.0,
        60.0,
        4.0,
      ),
      (
        5,
        MealType.lunch,
        'Bicol express + rice',
        95.0,
        650,
        'campus',
        26.0,
        66.0,
        30.0,
      ),
      (
        5,
        MealType.dinner,
        'Sardines + rice',
        40.0,
        470,
        'pantry',
        24.0,
        62.0,
        12.0,
      ),
      (
        6,
        MealType.breakfast,
        'Tapsilog',
        85.0,
        650,
        'campus',
        32.0,
        70.0,
        24.0,
      ),
      (
        6,
        MealType.lunch,
        'Home-cooked lunch',
        0.0,
        600,
        'home',
        30.0,
        70.0,
        18.0,
      ),
      (
        7,
        MealType.breakfast,
        'Tapsilog',
        85.0,
        650,
        'campus',
        32.0,
        70.0,
        24.0,
      ),
      (
        7,
        MealType.lunch,
        'Home-cooked lunch',
        0.0,
        600,
        'home',
        30.0,
        70.0,
        18.0,
      ),
    ];
    for (final m in plan) {
      addPlanned(
        weekday: m.$1,
        type: m.$2,
        name: m.$3,
        cost: m.$4,
        calories: m.$5,
        source: m.$6,
        protein: m.$7,
        carbs: m.$8,
        fat: m.$9,
      );
    }
    const pattern = [3, 2, 3, 1, 3, 2, 3, 2, 0, 1, 0, 3, 2, 2];
    for (var d = 13; d >= 1; d--) {
      final day = today.subtract(Duration(days: d));
      final planned = plannedOn(day.weekday);
      final count = pattern[13 - d];
      for (var i = 0; i < count && i < planned.length; i++) {
        if (d % 5 == 2 && i == 1) {
          addMeal(
            name: 'Siomai rice',
            type: planned[i].type,
            eatenAt: day.add(const Duration(hours: 12)),
            cost: 60,
            calories: 520,
            protein: 18,
            carbs: 70,
            fat: 16,
          );
        } else {
          logPlanned(planned[i], on: day);
        }
      }
      if (d % 4 == 1) {
        addMeal(
          name: 'Banana cue',
          type: MealType.snack,
          eatenAt: day.add(const Duration(hours: 15)),
          cost: 25,
          calories: 240,
          protein: 1.5,
          carbs: 48,
          fat: 6,
        );
      }
    }
    final todays = plannedOn(today.weekday);
    for (var i = 0; i < todays.length && i < 2; i++) {
      logPlanned(todays[i]);
    }
    addCustomGoal('Drink 8 glasses of water');
    addShoppingItem('Chicken thighs', 1, unit: 'kg', category: 'Protein');
    addShoppingItem('Garlic', 1, category: 'Produce');
    addShoppingItem('Bananas', 6, category: 'Produce');
  }
}

class AchievementBadge {
  const AchievementBadge(
    this.title,
    this.description,
    this.icon,
    this.current,
    this.target,
  );

  final String title;
  final String description;
  final IconData icon;
  final int current;
  final int target;

  bool get earned => current >= target;
  double get progress => (current / target).clamp(0.0, 1.0);
  int get shown => current > target ? target : current;
}

double totalCost(List<Meal> meals) => meals.fold(0.0, (sum, m) => sum + m.cost);

abstract class StoreWriter {
  void saveMeal(Meal meal);
  void deleteMeal(int id);
  void savePantry(PantryItem item);
  void deletePantry(int id);
  void saveShopping(ShoppingItem item);
  void deleteShopping(int id);
  void saveStats({
    required int itemsBought,
    required int xp,
    required int level,
  });
  void saveSettings(Map<String, dynamic> settings);
  void savePlanned(PlannedMeal meal);
  void deletePlanned(int id);
  void saveCustomGoal(CustomGoal goal);
  void deleteCustomGoal(int id);
}

class _Snapshot {
  _Snapshot(
    this.meals,
    this.pantry,
    this.shopping,
    this.plan,
    this.goals,
    this.itemsBought,
  );

  final List<Meal> meals;
  final List<PantryItem> pantry;
  final List<ShoppingItem> shopping;
  final List<PlannedMeal> plan;
  final List<CustomGoal> goals;
  final int itemsBought;
}
