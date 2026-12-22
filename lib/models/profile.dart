import 'meal.dart';

class Profile {
  final String name;
  final String email;
  final int dailyBudget;
  final int calorieGoal;
  final int proteinGoal;
  final int carbsGoal;
  final int fatGoal;

  const Profile({
    this.name = '',
    this.email = '',
    this.dailyBudget = 250,
    this.calorieGoal = 2200,
    this.proteinGoal = 120,
    this.carbsGoal = 275,
    this.fatGoal = 70,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'dailyBudget': dailyBudget,
      'calorieGoal': calorieGoal,
      'proteinGoal': proteinGoal,
      'carbsGoal': carbsGoal,
      'fatGoal': fatGoal,
    };
  }

  // anything missing or 0 falls back to the normal goal
  factory Profile.fromMap(Map<String, dynamic> map, String email) {
    int read(String key, int normal) {
      int value = readNumber(map[key]).round();
      if (value == 0) {
        return normal;
      }
      return value;
    }

    return Profile(
      name: '${map['name'] ?? ''}',
      email: email,
      dailyBudget: read('dailyBudget', 250),
      calorieGoal: read('calorieGoal', 2200),
      proteinGoal: read('proteinGoal', 120),
      carbsGoal: read('carbsGoal', 275),
      fatGoal: read('fatGoal', 70),
    );
  }
}
