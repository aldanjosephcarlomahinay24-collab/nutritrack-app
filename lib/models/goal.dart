import 'meal.dart';

enum Track { me, meals, calories, protein, carbs, fat, cost }

String trackLabel(Track track) {
  switch (track) {
    case Track.me:
      return 'I tick it off';
    case Track.meals:
      return 'Meals';
    case Track.calories:
      return 'Calories';
    case Track.protein:
      return 'Protein';
    case Track.carbs:
      return 'Carbs';
    case Track.fat:
      return 'Fat';
    case Track.cost:
      return 'Spending';
  }
}

String trackUnit(Track track) {
  switch (track) {
    case Track.me:
      return 'times a day';
    case Track.meals:
      return 'meals';
    case Track.calories:
      return 'kcal';
    case Track.protein:
    case Track.carbs:
    case Track.fat:
      return 'grams';
    case Track.cost:
      return 'pesos';
  }
}

class Goal {
  final String id;
  final String name;
  final Track track;
  final bool atMost; 
  final int target;
  final String from; 
  final String? until; 
  final Map<String, int> log; 
  final bool sample;

  const Goal({
    required this.id,
    required this.name,
    required this.track,
    required this.atMost,
    required this.target,
    required this.from,
    this.until,
    this.log = const {},
    this.sample = false,
  });

  double amountOn(String day, List<Meal> meals) {
    if (track == Track.me) {
      return (log[day] ?? 0).toDouble();
    }
    double total = 0;
    for (Meal meal in meals) {
      switch (track) {
        case Track.calories:
          total = total + meal.calories;
        case Track.protein:
          total = total + meal.protein;
        case Track.carbs:
          total = total + meal.carbs;
        case Track.fat:
          total = total + meal.fat;
        case Track.cost:
          total = total + meal.cost;
        case Track.me:
        case Track.meals:
          total = total + 1;
      }
    }
    return total;
  }

  bool doneOn(String day, List<Meal> meals) {
    double amount = amountOn(day, meals);
    if (atMost) {
      return meals.isNotEmpty && amount <= target;
    }
    return amount >= target;
  }

  bool countsOn(String day) {
    if (day.compareTo(from) < 0) {
      return false;
    }
    return until == null || day.compareTo(until!) < 0;
  }

  Goal copyWith({String? name, String? until, Map<String, int>? log}) {
    return Goal(
      id: id,
      name: name ?? this.name,
      track: track,
      atMost: atMost,
      target: target,
      from: from,
      until: until ?? this.until,
      log: log ?? this.log,
      sample: sample,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'track': track.name,
      'atMost': atMost,
      'target': target,
      'from': from,
      'until': until,
      'log': log,
      'sample': sample,
    };
  }

  static Goal? fromMap(String id, Map<String, dynamic> map) {
    Track? track;
    for (Track option in Track.values) {
      if (option.name == map['track']) {
        track = option;
      }
    }
    int target = readNumber(map['target']).round();
    Object? from = map['from'];
    Object? until = map['until'];
    if (track == null || target == 0 || from is! String) {
      return null;
    }
    Map<String, int> log = {};
    Object? savedLog = map['log'];
    if (savedLog is Map) {
      for (var entry in savedLog.entries) {
        log['${entry.key}'] = readNumber(entry.value).round();
      }
    }
    return Goal(
      id: id,
      name: '${map['name'] ?? 'Goal'}',
      track: track,
      atMost: map['atMost'] == true && track != Track.me,
      target: target,
      from: from,
      until: until is String ? until : null,
      log: log,
      sample: map['sample'] == true,
    );
  }
}
