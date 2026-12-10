import 'meal.dart';

class PlannedMeal {
  final int id;
  final int weekday;
  final MealType type;
  final String name;
  final double cost;
  final int calories;
  final String source;
  final double protein;
  final double carbs;
  final double fat;

  const PlannedMeal({
    required this.id,
    required this.weekday,
    required this.type,
    required this.name,
    required this.cost,
    this.calories = 0,
    this.source = 'campus',
    this.protein = 0,
    this.carbs = 0,
    this.fat = 0,
  });

  static const sources = ['campus', 'pantry', 'home', 'other'];

  String get sourceLabel =>
      source == 'pantry' ? 'FROM PANTRY' : source.toUpperCase();

  PlannedMeal copyWith({
    int? weekday,
    MealType? type,
    String? name,
    double? cost,
    int? calories,
    String? source,
    double? protein,
    double? carbs,
    double? fat,
  }) {
    return PlannedMeal(
      id: id,
      weekday: weekday ?? this.weekday,
      type: type ?? this.type,
      name: name ?? this.name,
      cost: cost ?? this.cost,
      calories: calories ?? this.calories,
      source: source ?? this.source,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
    );
  }
}
