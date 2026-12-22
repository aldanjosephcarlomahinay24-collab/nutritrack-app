import 'package:cloud_firestore/cloud_firestore.dart';

enum MealType { breakfast, lunch, dinner, snack }

String mealTypeLabel(MealType type) {
  return type.name[0].toUpperCase() + type.name.substring(1);
}

double readNumber(Object? value) {
  if (value is num && value.isFinite && value >= 0) {
    return value.toDouble();
  }
  return 0;
}

class Meal {
  final String id;
  final String name;
  final MealType type;
  final DateTime eatenAt;
  final double cost;
  final int calories;
  final double protein;
  final double carbs;
  final double fat;
  final bool sample; 

  const Meal({
    required this.id,
    required this.name,
    required this.type,
    required this.eatenAt,
    required this.cost,
    required this.calories,
    this.protein = 0,
    this.carbs = 0,
    this.fat = 0,
    this.sample = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type.name,
      'eatenAt': Timestamp.fromDate(eatenAt),
      'cost': cost,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'sample': sample,
    };
  }

  static Meal? fromMap(String id, Map<String, dynamic> map) {
    Object? time = map['eatenAt'];
    if (time is! Timestamp) {
      return null;
    }
    MealType type = MealType.snack;
    for (MealType option in MealType.values) {
      if (option.name == map['type']) {
        type = option;
      }
    }
    return Meal(
      id: id,
      name: '${map['name'] ?? 'Meal'}',
      type: type,
      eatenAt: time.toDate(),
      cost: readNumber(map['cost']),
      calories: readNumber(map['calories']).round(),
      protein: readNumber(map['protein']),
      carbs: readNumber(map['carbs']),
      fat: readNumber(map['fat']),
      sample: map['sample'] == true,
    );
  }
}
