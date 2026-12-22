import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../data/meal_store.dart';
import '../widgets/section_card.dart';

class PlannedMeal {
  const PlannedMeal(this.slot, this.name, this.cost, this.source);

  final String slot;
  final String name;
  final double cost;
  final String source;
}

class MealPlanScreen extends StatefulWidget {
  const MealPlanScreen({super.key, required this.store});

  final MealStore store;

  @override
  State<MealPlanScreen> createState() => _MealPlanScreenState();
}

class _MealPlanScreenState extends State<MealPlanScreen> {
  static const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const plan = {
    'Mon': [
      PlannedMeal('Breakfast', 'Champorado', 35, 'home'),
      PlannedMeal('Lunch', 'Pork sinigang + rice', 90, 'campus'),
      PlannedMeal('Dinner', 'Tortang talong', 40, 'home'),
    ],
    'Tue': [
      PlannedMeal('Breakfast', 'Egg + rice', 30, 'home'),
      PlannedMeal('Lunch', 'Chicken adobo + rice', 95, 'campus'),
      PlannedMeal('Dinner', 'Pancit canton', 45, 'home'),
    ],
    'Wed': [
      PlannedMeal('Breakfast', 'Pandesal + coffee', 45, 'bakery'),
      PlannedMeal('Lunch', 'Lumpia + rice', 80, 'campus'),
      PlannedMeal('Dinner', 'Ginisang monggo', 50, 'home'),
    ],
    'Thu': [
      PlannedMeal('Breakfast', 'Oatmeal', 25, 'home'),
      PlannedMeal('Lunch', 'Fried fish + rice', 85, 'campus'),
      PlannedMeal('Dinner', 'Egg fried rice', 35, 'home'),
    ],
    'Fri': [
      PlannedMeal('Breakfast', 'Banana + bread', 30, 'home'),
      PlannedMeal('Lunch', 'Bicol express + rice', 95, 'campus'),
      PlannedMeal('Dinner', 'Sardines + rice', 40, 'home'),
    ],
    'Sat': [
      PlannedMeal('Breakfast', 'Tapsilog', 85, 'carinderia'),
      PlannedMeal('Lunch', 'Pancit bihon', 60, 'home'),
      PlannedMeal('Dinner', 'Tinolang manok + rice', 75, 'home'),
    ],
    'Sun': [
      PlannedMeal('Breakfast', 'Arroz caldo', 40, 'home'),
      PlannedMeal('Lunch', 'Chicken inasal + rice', 110, 'carinderia'),
      PlannedMeal('Dinner', 'Pinakbet + rice', 55, 'home'),
    ],
  };

  // open on today. weekday: Monday = 1 ... Sunday = 7
  String selectedDay = days[DateTime.now().weekday - 1];

  @override
  Widget build(BuildContext context) {
    List<PlannedMeal> meals = plan[selectedDay]!;

    double total = 0;
    for (PlannedMeal meal in meals) {
      total = total + meal.cost;
    }

    // a chip for each day
    List<Widget> dayChips = [];
    for (String day in days) {
      dayChips.add(
        ChoiceChip(
          label: Text(day),
          selected: selectedDay == day,
          showCheckmark: false,
          onSelected: (value) {
            setState(() {
              selectedDay = day;
            });
          },
        ),
      );
    }

    // a card per meal, colors take turns
    const List<Color> colors = [
      AppColors.blueSoft,
      Colors.white,
      AppColors.pink,
    ];
    List<Widget> cards = [];
    for (int i = 0; i < meals.length; i++) {
      cards.add(_mealCard(meals[i], colors[i]));
      cards.add(const SizedBox(height: 18));
    }

    List<Widget> page = [
      const ScreenHeader(eyebrow: 'This week', title: 'Meal plan'),
      Wrap(spacing: 8, runSpacing: 8, children: dayChips),
      const SizedBox(height: 22),
    ];
    page.addAll(cards);
    page.add(
      Row(
        children: [
          Expanded(
            child: StatCard(
              label: 'Planned',
              value: peso(total),
              color: AppColors.blue,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: StatCard(
              label: 'Budget',
              value: peso(widget.store.profile.dailyBudget.toDouble()),
            ),
          ),
        ],
      ),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: page,
    );
  }

  Widget _mealCard(PlannedMeal meal, Color color) {
    return SectionCard(
      color: color,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Label(meal.slot),
                const SizedBox(height: 8),
                Text(
                  meal.name,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                peso(meal.cost),
                style: const TextStyle(
                  fontFamily: monoFont,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Pill(meal.source.toUpperCase()),
            ],
          ),
        ],
      ),
    );
  }
}
