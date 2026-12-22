import 'package:material_ui/material_ui.dart';

import '../models/goal.dart';
import '../models/meal.dart';
import 'days.dart';



enum LineKind { earned, levelUp, badge }

class LogLine {
  const LogLine(this.text, this.xp, this.kind);

  final String text;
  final int xp;
  final LineKind kind;
}


class LogDay {
  LogDay(this.date);

  final DateTime date;
  final List<LogLine> lines = [];
  int xp = 0;
}

class GameBadge {
  const GameBadge(this.title, this.description, this.icon, this.earned);

  final String title;
  final String description;
  final IconData icon;
  final bool earned;
}

class Game {
  Game(this.meals, this.goals) {
    _play();
  }

  static const int xpPerMeal = 10;
  static const int xpPerFullDay = 20;
  static const int xpPerGoal = 15;
  static const int xpPerLevel = 100;

  final List<Meal> meals;
  final List<Goal> goals;
  final List<LogDay> log = []; 
  int xp = 0;
  int level = 1;
  int mealCount = 0;
  int fullDays = 0;
  int goalsDone = 0;
  int bestStreak = 0;

  int get xpIntoLevel {
    return xp % xpPerLevel;
  }


  String get rank {
    if (level >= 10) {
      return 'Nutrition Legend';
    }
    if (level >= 5) {
      return 'Macro Master';
    }
    if (level >= 3) {
      return 'Meal Tracker';
    }
    return 'Rookie Logger';
  }

  IconData get rankIcon {
    if (level >= 10) {
      return Icons.workspace_premium;
    }
    if (level >= 5) {
      return Icons.military_tech;
    }
    if (level >= 3) {
      return Icons.shield;
    }
    return Icons.egg_alt;
  }


  List<GameBadge> get badges {
    return [
      GameBadge(
        'First Bite',
        'Log your first meal',
        Icons.restaurant,
        mealCount >= 1,
      ),
      GameBadge(
        'Full Day',
        'Log 3 meals in one day',
        Icons.check_circle,
        fullDays >= 1,
      ),
      GameBadge(
        'On a Roll',
        '3-day streak',
        Icons.local_fire_department,
        bestStreak >= 3,
      ),
      GameBadge(
        'Week Warrior',
        '7-day streak',
        Icons.calendar_month,
        bestStreak >= 7,
      ),
      GameBadge('Foodie', 'Log 25 meals', Icons.lunch_dining, mealCount >= 25),
      GameBadge(
        'Goal Getter',
        'Finish one of your own goals',
        Icons.flag,
        goalsDone >= 1,
      ),
      GameBadge(
        'Quest Master',
        'Finish your own goals 25 times',
        Icons.emoji_events,
        goalsDone >= 25,
      ),
      GameBadge('Level 5', 'Reach level 5', Icons.star, level >= 5),
    ];
  }

  int get badgesEarned {
    int count = 0;
    for (GameBadge badge in badges) {
      if (badge.earned) {
        count++;
      }
    }
    return count;
  }


  void _play() {
    Map<String, List<Meal>> days = {};
    for (Meal meal in meals) {
      String key = dayKey(meal.eatenAt);
      days.putIfAbsent(key, () {
        return [];
      });
      days[key]!.add(meal);
    }
    for (Goal goal in goals) {
      for (String key in goal.log.keys) {
        days.putIfAbsent(key, () {
          return [];
        });
      }
    }

    List<String> keys = days.keys.toList();
    keys.sort();
    String now = dayKey(today());
    String yesterday = ''; 
    int run = 0;

    for (String key in keys) {
      DateTime date = DateTime.parse(key);
      LogDay day = LogDay(date);
      List<Meal> list = days[key]!;
      list.sort((a, b) {
        return a.eatenAt.compareTo(b.eatenAt);
      });

      if (list.isNotEmpty) {
        if (yesterday == dayKey(daysBefore(date, 1))) {
          run = run + 1;
        } else {
          run = 1;
        }
        yesterday = key;
        if (run > bestStreak) {
          bestStreak = run;
        }
      }

      for (int i = 0; i < list.length; i++) {
        mealCount++;
        _earn(day, 'Logged ${list[i].name}', xpPerMeal);
        if (i == 2) {
          fullDays++;
          _earn(day, 'Full day bonus', xpPerFullDay);
        }
      }

      for (Goal goal in goals) {
        if (!goal.countsOn(key) || !goal.doneOn(key, list)) {
          continue;
        }
        if (goal.atMost && key.compareTo(now) >= 0) {
          continue;
        }
        goalsDone++;
        _earn(day, 'Goal done: ${goal.name}', xpPerGoal);
      }

      if (day.lines.isNotEmpty) {
        log.insert(0, day);
      }
    }
  }

  void _earn(LogDay day, String text, int amount) {
    xp = xp + amount;
    day.xp = day.xp + amount;
    day.lines.insert(0, LogLine(text, amount, LineKind.earned));

    int newLevel = xp ~/ xpPerLevel + 1; 
    if (newLevel > level) {
      level = newLevel;
      day.lines.insert(
        0,
        LogLine('LEVEL UP! You reached level $level', 0, LineKind.levelUp),
      );
    }
    for (GameBadge badge in badges) {
      if (badge.earned && !_announced.contains(badge.title)) {
        _announced.add(badge.title);
        day.lines.insert(
          0,
          LogLine('Badge unlocked: ${badge.title}', 0, LineKind.badge),
        );
      }
    }
  }

  final Set<String> _announced = {}; 
}
