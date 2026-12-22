import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/goal.dart';
import '../models/meal.dart';
import '../models/profile.dart';
import 'database_service.dart';
import 'days.dart';
import 'game.dart';

class DayTotals {
  const DayTotals(this.calories, this.protein, this.carbs, this.fat, this.cost);

  final int calories;
  final double protein;
  final double carbs;
  final double fat;
  final double cost;
}


class MealStore extends ChangeNotifier {
  MealStore({DatabaseService? database, String email = ''})
    : _database = database {
    profile = Profile(email: email);
    if (database != null) {
      isLoading = true;
      _listen(database, email);
    }
  }

  final DatabaseService? _database;
  final List<StreamSubscription<Object>> _subscriptions = [];
  List<Meal> _meals = [];
  List<Goal> _goals = [];
  Profile profile = const Profile();
  bool isLoading = false;
  String? errorMessage; 
  Game? _game;
  int _nextId = 1;
  bool _closed = false;


  void _listen(DatabaseService database, String email) {
    bool gotMeals = false;
    bool gotGoals = false;
    bool gotProfile = false;

    void checkLoaded() {
      if (gotMeals && gotGoals && gotProfile) {
        isLoading = false;
      }
      _changed();
    }

    void onError(Object error) {
      isLoading = false;
      _fail('Could not load your data. Check your internet.');
    }

    _subscriptions.add(
      database.mealsStream().listen((meals) {
        _meals = meals;
        gotMeals = true;
        checkLoaded();
      }, onError: onError),
    );
    _subscriptions.add(
      database.goalsStream().listen((goals) {
        _goals = goals;
        gotGoals = true;
        checkLoaded();
      }, onError: onError),
    );
    _subscriptions.add(
      database.profileStream(email).listen((newProfile) {
        profile = newProfile;
        gotProfile = true;
        checkLoaded();
      }, onError: onError),
    );
  }


  void _send(Future<void> work) {
    work.catchError((Object error) {
      _fail('That change could not be saved. Try again.');
    });
  }

  void _fail(String message) {
    errorMessage = message;
    _changed();
  }

  void _changed() {
    if (_closed) {
      return;
    }
    _game = null;
    notifyListeners();
  }

  void refresh() {
    _changed();
  }

  @override
  void dispose() {
    _closed = true;
    for (StreamSubscription<Object> subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }

  String _newId() {
    return '${DateTime.now().microsecondsSinceEpoch}-${_nextId++}';
  }


  bool get hasMeals {
    return _meals.isNotEmpty;
  }

  List<Meal> mealsOn(DateTime day) {
    List<Meal> list = [];
    for (Meal meal in _meals) {
      if (DateUtils.isSameDay(meal.eatenAt, day)) {
        list.add(meal);
      }
    }
    list.sort((a, b) {
      return a.eatenAt.compareTo(b.eatenAt);
    });
    return list;
  }

  List<Meal> get todayMeals {
    return mealsOn(today());
  }

  DayTotals totalsOn(DateTime day) {
    int calories = 0;
    double protein = 0;
    double carbs = 0;
    double fat = 0;
    double cost = 0;
    for (Meal meal in mealsOn(day)) {
      calories = calories + meal.calories;
      protein = protein + meal.protein;
      carbs = carbs + meal.carbs;
      fat = fat + meal.fat;
      cost = cost + meal.cost;
    }
    return DayTotals(calories, protein, carbs, fat, cost);
  }

  List<int> calorieHistory(int days) {
    List<int> history = [];
    for (int i = days - 1; i >= 0; i--) {
      history.add(totalsOn(daysBefore(today(), i)).calories);
    }
    return history;
  }

  int get currentStreak {
    DateTime day = today();
    if (mealsOn(day).isEmpty) {
      day = daysBefore(day, 1);
    }
    int streak = 0;
    while (mealsOn(day).isNotEmpty) {
      streak++;
      day = daysBefore(day, 1);
    }
    return streak;
  }

  String get greeting {
    int hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning';
    }
    if (hour < 18) {
      return 'Good afternoon';
    }
    return 'Good evening';
  }

  void addMeal({
    required String name,
    required MealType type,
    required DateTime eatenAt,
    required double cost,
    int calories = 0,
    double protein = 0,
    double carbs = 0,
    double fat = 0,
    bool sample = false,
  }) {
    putMeal(
      Meal(
        id: _newId(),
        name: name,
        type: type,
        eatenAt: eatenAt,
        cost: cost,
        calories: calories,
        protein: protein,
        carbs: carbs,
        fat: fat,
        sample: sample,
      ),
    );
  }

  void putMeal(Meal meal) {
    List<Meal> list = [];
    for (Meal old in _meals) {
      if (old.id != meal.id) {
        list.add(old);
      }
    }
    list.add(meal);
    _meals = list;
    _changed();
    if (_database != null) {
      _send(_database.saveMeal(meal));
    }
  }

  void deleteMeal(String id) {
    List<Meal> list = [];
    for (Meal meal in _meals) {
      if (meal.id != id) {
        list.add(meal);
      }
    }
    _meals = list;
    _changed();
    if (_database != null) {
      _send(_database.deleteMeal(id));
    }
  }


  void saveProfile(Profile newProfile) {
    profile = newProfile;
    _changed();
    if (_database != null) {
      _send(_database.saveProfile(newProfile));
    }
  }


  List<Goal> get activeGoals {
    List<Goal> list = [];
    for (Goal goal in _goals) {
      if (goal.until == null) {
        list.add(goal);
      }
    }
    list.sort((a, b) {
      return a.id.compareTo(b.id);
    });
    return list;
  }

  void putGoal(Goal goal) {
    List<Goal> list = [];
    for (Goal old in _goals) {
      if (old.id != goal.id) {
        list.add(old);
      }
    }
    list.add(goal);
    _goals = list;
    _changed();
    if (_database != null) {
      _send(_database.saveGoal(goal));
    }
  }

  void addGoal({
    required String name,
    required Track track,
    required bool atMost,
    required int target,
    Map<String, int> log = const {},
  }) {
    putGoal(
      Goal(
        id: _newId(),
        name: name,
        track: track,
        atMost: atMost,
        target: target,
        from: dayKey(today()),
        log: log,
      ),
    );
  }

 
  void editGoal(
    Goal old, {
    required String name,
    required Track track,
    required bool atMost,
    required int target,
  }) {
    if (old.track == track && old.atMost == atMost && old.target == target) {
      putGoal(old.copyWith(name: name));
      return;
    }
    Map<String, int> log = {};
    String now = dayKey(today());
    if (old.track == Track.me && track == Track.me && old.log[now] != null) {
      log[now] = old.log[now]!;
    }
    deleteGoal(old);
    addGoal(name: name, track: track, atMost: atMost, target: target, log: log);
  }


  void deleteGoal(Goal goal) {
    String now = dayKey(today());
    if (goal.from.compareTo(now) < 0) {
      putGoal(goal.copyWith(until: now));
      return;
    }
    _eraseGoal(goal.id);
  }

  void _eraseGoal(String id) {
    List<Goal> list = [];
    for (Goal goal in _goals) {
      if (goal.id != id) {
        list.add(goal);
      }
    }
    _goals = list;
    _changed();
    if (_database != null) {
      _send(_database.deleteGoal(id));
    }
  }

  
  void countGoal(Goal goal, int change) {
    String now = dayKey(today());
    int count = (goal.log[now] ?? 0) + change;
    if (count < 0) {
      count = 0;
    }
    Map<String, int> log = Map.of(goal.log);
    log[now] = count;
    putGoal(goal.copyWith(log: log));
  }


  Game get game {
    _game ??= Game(_meals, _goals);
    return _game!;
  }



  bool get hasSamples {
    for (Meal meal in _meals) {
      if (meal.sample) {
        return true;
      }
    }
    for (Goal goal in _goals) {
      if (goal.sample) {
        return true;
      }
    }
    return false;
  }

  void addSamples() {
    const List<SampleMeal> menu = [
      SampleMeal('Pandesal + coffee', MealType.breakfast, 45, 380, 9, 62, 8),
      SampleMeal('Tapsilog', MealType.breakfast, 85, 650, 32, 70, 24),
      SampleMeal('Chicken adobo + rice', MealType.lunch, 95, 620, 34, 68, 20),
      SampleMeal('Pork sinigang + rice', MealType.lunch, 90, 560, 28, 66, 18),
      SampleMeal('Tortang talong + rice', MealType.dinner, 60, 480, 16, 62, 17),
      SampleMeal('Ginisang monggo + rice', MealType.dinner, 55, 520, 22, 80, 9),
      SampleMeal('Banana cue', MealType.snack, 25, 240, 1.5, 48, 6),
    ];
    const List<int> pattern = [3, 2, 3, 1, 3, 2, 3, 2, 0, 1, 0, 3, 2, 2];
    for (int d = 13; d >= 0; d--) {
      DateTime day = daysBefore(today(), d);
      for (int i = 0; i < pattern[13 - d]; i++) {
        SampleMeal item = menu[(d * 3 + i * 2) % menu.length];
        DateTime time = DateTime(day.year, day.month, day.day, 7 + i * 5);
        if (time.isAfter(DateTime.now())) {
          time = day;
        }
        addMeal(
          name: item.name,
          type: item.type,
          eatenAt: time,
          cost: item.cost,
          calories: item.calories,
          protein: item.protein,
          carbs: item.carbs,
          fat: item.fat,
          sample: true,
        );
      }
    }
    Map<String, int> log = {};
    const List<int> glasses = [8, 5, 8, 8, 3, 4, 8, 6, 5];
    for (int i = 0; i < glasses.length; i++) {
      log[dayKey(daysBefore(today(), 8 - i))] = glasses[i];
    }
    putGoal(
      Goal(
        id: _newId(),
        name: 'Drink 8 glasses of water',
        track: Track.me,
        atMost: false,
        target: 8,
        from: dayKey(daysBefore(today(), 8)),
        log: log,
        sample: true,
      ),
    );
  }

  void removeSamples() {
    for (Meal meal in List.of(_meals)) {
      if (meal.sample) {
        deleteMeal(meal.id);
      }
    }
    for (Goal goal in List.of(_goals)) {
      if (goal.sample) {
        _eraseGoal(goal.id);
      }
    }
  }
}


class SampleMeal {
  const SampleMeal(
    this.name,
    this.type,
    this.cost,
    this.calories,
    this.protein,
    this.carbs,
    this.fat,
  );

  final String name;
  final MealType type;
  final double cost;
  final int calories;
  final double protein;
  final double carbs;
  final double fat;
}
