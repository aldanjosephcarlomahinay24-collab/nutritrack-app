import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../data/meal_store.dart';
import '../models/profile.dart';
import '../widgets/section_card.dart';

// Change your name, budget and daily limits, or log out.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.store, required this.onLogOut});

  final MealStore store;
  final VoidCallback onLogOut;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _budget = TextEditingController();
  final TextEditingController _calories = TextEditingController();
  final TextEditingController _protein = TextEditingController();
  final TextEditingController _carbs = TextEditingController();
  final TextEditingController _fat = TextEditingController();
  Profile? _shown; // the profile that is in the boxes now

  @override
  void initState() {
    super.initState();
    _fill();
    widget.store.addListener(_fill);
  }

  @override
  void dispose() {
    widget.store.removeListener(_fill);
    _name.dispose();
    _budget.dispose();
    _calories.dispose();
    _protein.dispose();
    _carbs.dispose();
    _fat.dispose();
    super.dispose();
  }

  // The store changes often (every meal). Only refill the boxes
  // when it's the profile that changed, or we'd erase your typing.
  void _fill() {
    Profile profile = widget.store.profile;
    if (identical(profile, _shown)) {
      return;
    }
    _shown = profile;
    _name.text = profile.name;
    _budget.text = '${profile.dailyBudget}';
    _calories.text = '${profile.calorieGoal}';
    _protein.text = '${profile.proteinGoal}';
    _carbs.text = '${profile.carbsGoal}';
    _fat.text = '${profile.fatGoal}';
  }

  // a whole number from 1 to 100000, or null
  int? _read(TextEditingController controller) {
    int? value = int.tryParse(controller.text.trim());
    if (value == null || value < 1 || value > 100000) {
      return null;
    }
    return value;
  }

  void _save() {
    String name = _name.text.trim();
    int? budget = _read(_budget);
    int? calories = _read(_calories);
    int? protein = _read(_protein);
    int? carbs = _read(_carbs);
    int? fat = _read(_fat);

    String message = 'Goals saved';
    if (name.isEmpty) {
      message = 'Enter your name.';
    } else if (budget == null ||
        calories == null ||
        protein == null ||
        carbs == null ||
        fat == null) {
      message = 'Goals must be whole numbers from 1 to 100000.';
    } else {
      widget.store.saveProfile(
        Profile(
          name: name,
          email: widget.store.profile.email,
          dailyBudget: budget,
          calorieGoal: calories,
          proteinGoal: protein,
          carbsGoal: carbs,
          fatGoal: fat,
        ),
      );
    }
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    bool number = true,
  }) {
    TextInputType keyboard = TextInputType.name;
    if (number) {
      keyboard = TextInputType.number;
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Label(label),
          const SizedBox(height: 8),
          TextField(controller: controller, keyboardType: keyboard),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, child) {
        List<Widget> page = [
          const ScreenHeader(title: 'Profile'),
          Text(
            widget.store.profile.email,
            style: const TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 16),
          SectionCard(
            child: Column(
              children: [
                _field('Name', _name, number: false),
                _field('Daily budget (₱)', _budget),
                _field('Calories (kcal)', _calories),
                _field('Protein (g)', _protein),
                _field('Carbs (g)', _carbs),
                _field('Fat (g)', _fat),
                PopButton(
                  label: 'Save goals',
                  color: AppColors.blue,
                  onPressed: _save,
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
        ];
        if (widget.store.hasSamples) {
          page.add(
            PopButton(
              label: 'Remove sample meals',
              icon: Icons.delete_outline,
              color: Colors.white,
              textColor: AppColors.ink,
              onPressed: widget.store.removeSamples,
            ),
          );
          page.add(const SizedBox(height: 20));
        }
        page.add(
          PopButton(
            label: 'Log out',
            icon: Icons.logout,
            color: Colors.white,
            textColor: AppColors.ink,
            onPressed: widget.onLogOut,
          ),
        );
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: page,
        );
      },
    );
  }
}
