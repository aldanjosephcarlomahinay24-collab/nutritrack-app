import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../data/days.dart';
import '../data/game.dart';
import '../data/meal_store.dart';
import '../models/meal.dart';
import '../widgets/charts.dart';
import '../widgets/level_up.dart';
import '../widgets/meal_tile.dart';
import '../widgets/section_card.dart';
import 'log_meal_screen.dart';

class FuelScreen extends StatefulWidget {
  const FuelScreen({super.key, required this.store});

  final MealStore store;

  @override
  State<FuelScreen> createState() => _FuelScreenState();
}

class _FuelScreenState extends State<FuelScreen> {
  int daysBack = 0;

  String get _dayLabel {
    if (daysBack == 0) {
      return 'Today';
    }
    if (daysBack == 1) {
      return 'Yesterday';
    }
    DateTime day = daysBefore(today(), daysBack);
    return '${day.month}/${day.day}';
  }

  void _shiftDay(int days) {
    if (daysBack + days < 0) {
      return; 
    }
    setState(() {
      daysBack = daysBack + days;
    });
  }

  Future<void> _openForm({Meal? meal, MealType? type}) async {
    Game before = widget.store.game;
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) {
          return LogMealScreen(
            store: widget.store,
            meal: meal,
            initialType: type,
            day: daysBefore(today(), daysBack),
          );
        },
      ),
    );
    if (saved == true && mounted) {
      String message = 'Meal logged';
      if (meal != null) {
        message = 'Meal updated';
      }
      Game after = widget.store.game;
      int gained = after.xp - before.xp;
      if (gained > 0) {
        message = '$message  +$gained XP';
      }
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
      if (after.level > before.level) {
        showLevelUp(context, after);
      }
    }
  }

  void _delete(Meal meal) {
    widget.store.deleteMeal(meal.id);
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${meal.name} deleted'),
        action: SnackBarAction(
          label: 'Undo',
          textColor: Colors.white,
          onPressed: () {
            widget.store.putMeal(meal);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        DateTime day = daysBefore(today(), daysBack);
        List<Meal> meals = store.mealsOn(day);
        DayTotals totals = store.totalsOn(day);

        int remaining = store.profile.calorieGoal - totals.calories;
        String remainingLabel = 'Left';
        if (remaining < 0) {
          remainingLabel = 'Over';
          remaining = -remaining;
        }

        VoidCallback? onNext;
        if (daysBack > 0) {
          onNext = () {
            _shiftDay(-1);
          };
        }

        String mealsTitle = 'Meals';
        if (daysBack == 0) {
          mealsTitle = "Today's meals";
        }

        List<Widget> mealSection = [
          SectionTitle(mealsTitle),
          const SizedBox(height: 8),
        ];
        for (MealType type in MealType.values) {
          List<Meal> mealsOfType = [];
          for (Meal meal in meals) {
            if (meal.type == type) {
              mealsOfType.add(meal);
            }
          }
          mealSection.add(
            _MealGroup(
              type: type,
              meals: mealsOfType,
              onAdd: () {
                _openForm(type: type);
              },
              onEdit: (meal) {
                _openForm(meal: meal);
              },
              onDelete: _delete,
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            ScreenHeader(
              title: 'Fuel',
              actions: [
                RoundIconButton(
                  icon: Icons.add,
                  tooltip: 'Log a meal',
                  onPressed: () {
                    _openForm();
                  },
                ),
              ],
            ),
            SectionCard(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              radius: 40,
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      _shiftDay(1);
                    },
                    tooltip: 'Previous day',
                    icon: const Icon(Icons.chevron_left, size: 30),
                  ),
                  Expanded(
                    child: Text(
                      _dayLabel,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onNext,
                    tooltip: 'Next day',
                    icon: const Icon(Icons.chevron_right, size: 30),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            SectionCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      CalorieRing(
                        value: totals.calories,
                        goal: store.profile.calorieGoal,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          children: [
                            _KeyValue(
                              'Goal',
                              '${store.profile.calorieGoal} kcal',
                            ),
                            const SizedBox(height: 12),
                            _KeyValue(remainingLabel, '$remaining kcal'),
                            const SizedBox(height: 12),
                            _KeyValue('Spent', peso(totals.cost)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: MacroChip(
                          label: 'Protein',
                          value: totals.protein,
                          goal: store.profile.proteinGoal.toDouble(),
                          color: AppColors.blueSoft,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: MacroChip(
                          label: 'Carbs',
                          value: totals.carbs,
                          goal: store.profile.carbsGoal.toDouble(),
                          color: AppColors.blueMid,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: MacroChip(
                          label: 'Fat',
                          value: totals.fat,
                          goal: store.profile.fatGoal.toDouble(),
                          color: AppColors.blueLight,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionTitle('14-day history'),
                  const SizedBox(height: 18),
                  HistoryChart(
                    values: store.calorieHistory(14),
                    endDay: today(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: mealSection,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _KeyValue extends StatelessWidget {
  const _KeyValue(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 16, color: AppColors.muted),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontFamily: monoFont,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MealGroup extends StatelessWidget {
  const _MealGroup({
    required this.type,
    required this.meals,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  final MealType type;
  final List<Meal> meals;
  final VoidCallback onAdd;
  final ValueChanged<Meal> onEdit;
  final ValueChanged<Meal> onDelete;

  @override
  Widget build(BuildContext context) {
    int kcal = 0;
    for (Meal meal in meals) {
      kcal = kcal + meal.calories;
    }

    List<Widget> rows = [
      Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: AppColors.blue,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.ink, width: 2),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            mealTypeLabel(type),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(width: 10),
          Text(
            '$kcal kcal',
            style: const TextStyle(
              fontFamily: monoFont,
              fontSize: 15,
              color: AppColors.muted,
            ),
          ),
          const Spacer(),
          RoundIconButton(
            icon: Icons.add,
            tooltip: 'Add ${mealTypeLabel(type).toLowerCase()}',
            size: 38,
            shadow: false,
            onPressed: onAdd,
          ),
        ],
      ),
    ];
    for (Meal meal in meals) {
      rows.add(
        MealTile(
          meal: meal,
          onEdit: () {
            onEdit(meal);
          },
          onDelete: () {
            onDelete(meal);
          },
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(children: rows),
    );
  }
}
