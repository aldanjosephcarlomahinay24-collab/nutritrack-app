import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/meal_store.dart';
import '../models/custom_goal.dart';
import '../models/meal.dart';
import '../models/pantry_item.dart';
import '../models/planned_meal.dart';
import '../models/shopping_item.dart';

class CloudSync implements StoreWriter {
  CloudSync(this._db, this.uid);

  final FirebaseFirestore _db;
  final String uid;

  DocumentReference<Map<String, dynamic>> get _user =>
      _db.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> _col(String name) =>
      _user.collection(name);

  Future<void> attach(MealStore store) async {
    store.writer = null;
    final results = await Future.wait([
      _col('meals').get(),
      _col('pantry').get(),
      _col('shopping').get(),
      _col('plan').get(),
      _col('goals').get(),
    ]);
    final profile = (await _user.get()).data() ?? {};
    store.loadFromCloud(
      meals: results[0].docs.map((d) => mealFrom(d.data())).toList(),
      pantry: results[1].docs.map((d) => pantryFrom(d.data())).toList(),
      shopping: results[2].docs.map((d) => shoppingFrom(d.data())).toList(),
      plan: results[3].docs.map((d) => plannedFrom(d.data())).toList(),
      customGoals: results[4].docs.map((d) => goalFrom(d.data())).toList(),
      itemsBought: (profile['itemsBought'] as num?)?.toInt() ?? 0,
    );
    store.loadSettings(profile);
    store.writer = this;
  }

  static Map<String, dynamic> mealTo(Meal m) => {
    'id': m.id,
    'name': m.name,
    'type': m.type.name,
    'eatenAt': Timestamp.fromDate(m.eatenAt),
    'cost': m.cost,
    'calories': m.calories,
    'protein': m.protein,
    'carbs': m.carbs,
    'fat': m.fat,
    'plannedId': m.plannedId,
  };

  static Meal mealFrom(Map<String, dynamic> d) => Meal(
    id: (d['id'] as num).toInt(),
    name: d['name'] as String,
    type: MealType.values.byName(d['type'] as String),
    eatenAt: (d['eatenAt'] as Timestamp).toDate(),
    cost: (d['cost'] as num).toDouble(),
    calories: (d['calories'] as num).toInt(),
    protein: (d['protein'] as num? ?? 0).toDouble(),
    carbs: (d['carbs'] as num? ?? 0).toDouble(),
    fat: (d['fat'] as num? ?? 0).toDouble(),
    plannedId: (d['plannedId'] as num?)?.toInt(),
  );

  static PantryItem pantryFrom(Map<String, dynamic> d) => PantryItem(
    id: (d['id'] as num).toInt(),
    name: d['name'] as String,
    quantity: (d['quantity'] as num).toDouble(),
    unit: d['unit'] as String? ?? 'pcs',
    category: d['category'] as String? ?? 'Other',
    expiresOn: (d['expiresOn'] as Timestamp?)?.toDate(),
  );

  static ShoppingItem shoppingFrom(Map<String, dynamic> d) => ShoppingItem(
    id: (d['id'] as num).toInt(),
    name: d['name'] as String,
    quantity: (d['quantity'] as num).toDouble(),
    unit: d['unit'] as String? ?? 'pcs',
    category: d['category'] as String? ?? 'Other',
    bought: d['bought'] as bool? ?? false,
  );

  static PlannedMeal plannedFrom(Map<String, dynamic> d) => PlannedMeal(
    id: (d['id'] as num).toInt(),
    weekday: (d['weekday'] as num).toInt(),
    type: MealType.values.byName(d['type'] as String),
    name: d['name'] as String,
    cost: (d['cost'] as num).toDouble(),
    calories: (d['calories'] as num? ?? 0).toInt(),
    source: d['source'] as String? ?? 'campus',
    protein: (d['protein'] as num? ?? 0).toDouble(),
    carbs: (d['carbs'] as num? ?? 0).toDouble(),
    fat: (d['fat'] as num? ?? 0).toDouble(),
  );

  static CustomGoal goalFrom(Map<String, dynamic> d) => CustomGoal(
    id: (d['id'] as num).toInt(),
    title: d['title'] as String,
    doneOn: d['doneOn'] as String?,
  );

  @override
  void saveMeal(Meal meal) => _col('meals').doc('${meal.id}').set(mealTo(meal));

  @override
  void deleteMeal(int id) => _col('meals').doc('$id').delete();

  @override
  void savePantry(PantryItem item) => _col('pantry').doc('${item.id}').set({
    'id': item.id,
    'name': item.name,
    'quantity': item.quantity,
    'unit': item.unit,
    'category': item.category,
    'expiresOn': item.expiresOn == null
        ? null
        : Timestamp.fromDate(item.expiresOn!),
  });

  @override
  void deletePantry(int id) => _col('pantry').doc('$id').delete();

  @override
  void saveShopping(ShoppingItem item) => _col('shopping')
      .doc('${item.id}')
      .set({
        'id': item.id,
        'name': item.name,
        'quantity': item.quantity,
        'unit': item.unit,
        'category': item.category,
        'bought': item.bought,
      });

  @override
  void deleteShopping(int id) => _col('shopping').doc('$id').delete();

  @override
  void savePlanned(PlannedMeal meal) => _col('plan').doc('${meal.id}').set({
    'id': meal.id,
    'weekday': meal.weekday,
    'type': meal.type.name,
    'name': meal.name,
    'cost': meal.cost,
    'calories': meal.calories,
    'source': meal.source,
    'protein': meal.protein,
    'carbs': meal.carbs,
    'fat': meal.fat,
  });

  @override
  void deletePlanned(int id) => _col('plan').doc('$id').delete();

  @override
  void saveCustomGoal(CustomGoal goal) =>
      _col('goals')
          .doc('${goal.id}')
          .set({'id': goal.id, 'title': goal.title, 'doneOn': goal.doneOn});

  @override
  void deleteCustomGoal(int id) => _col('goals').doc('$id').delete();

  @override
  void saveSettings(Map<String, dynamic> settings) => _user.update(settings);

  @override
  void saveStats({
    required int itemsBought,
    required int xp,
    required int level,
  }) => _user.update({'itemsBought': itemsBought, 'xp': xp, 'level': level});
}
