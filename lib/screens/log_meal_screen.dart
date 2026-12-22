import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../data/meal_store.dart';
import '../models/meal.dart';
import '../widgets/section_card.dart';

class LogMealScreen extends StatefulWidget {
  const LogMealScreen({
    super.key,
    required this.store,
    this.meal,
    this.initialType,
    this.day,
  });

  final MealStore store;
  final Meal? meal;
  final MealType? initialType;
  final DateTime? day;

  @override
  State<LogMealScreen> createState() => _LogMealScreenState();
}

class _LogMealScreenState extends State<LogMealScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _cost = TextEditingController();
  final TextEditingController _calories = TextEditingController();
  final TextEditingController _protein = TextEditingController();
  final TextEditingController _carbs = TextEditingController();
  final TextEditingController _fat = TextEditingController();
  MealType _type = MealType.lunch;
  TimeOfDay _time = TimeOfDay.now();
  String? _error;

  bool get _editing {
    return widget.meal != null;
  }

  bool get _canSave {
    bool hasName = _name.text.trim().isNotEmpty;
    bool hasCost = _cost.text.trim().isNotEmpty;
    return hasName && hasCost;
  }

  @override
  void initState() {
    super.initState();
    if (widget.initialType != null) {
      _type = widget.initialType!;
    }
    if (_editing) {
      Meal meal = widget.meal!;
      _name.text = meal.name;
      _cost.text = grams(meal.cost);
      _calories.text = meal.calories.toString();
      _protein.text = grams(meal.protein);
      _carbs.text = grams(meal.carbs);
      _fat.text = grams(meal.fat);
      _type = meal.type;
      _time = TimeOfDay.fromDateTime(meal.eatenAt);
    }
  }

  double? _readNumber(String text) {
    if (text.trim().isEmpty) {
      return 0;
    }
    double? number = double.tryParse(text.trim());
    if (number == null || !number.isFinite || number < 0) {
      return null;
    }
    return number;
  }

  void _showError(String message) {
    setState(() {
      _error = message;
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _cost.dispose();
    _calories.dispose();
    _protein.dispose();
    _carbs.dispose();
    _fat.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) {
      setState(() {
        _time = picked;
      });
    }
  }

  void _save() {
    DateTime date = DateTime.now();
    if (widget.day != null) {
      date = widget.day!;
    }
    if (_editing) {
      date = widget.meal!.eatenAt;
    }

    DateTime eatenAt = DateTime(
      date.year,
      date.month,
      date.day,
      _time.hour,
      _time.minute,
    );
    String name = _name.text.trim();
    double? cost = _readNumber(_cost.text);
    double? calories = _readNumber(_calories.text);
    double? protein = _readNumber(_protein.text);
    double? carbs = _readNumber(_carbs.text);
    double? fat = _readNumber(_fat.text);

    if (cost == null) {
      _showError('Cost must be a number, like 95 or 1200 (no commas).');
      return;
    }
    if (calories == null || calories % 1 != 0) {
      _showError('Calories must be a whole number.');
      return;
    }
    if (protein == null || carbs == null || fat == null) {
      _showError('Protein, carbs and fat must be numbers (or left blank).');
      return;
    }
    if (calories > 20000 ||
        cost > 100000 ||
        protein > 2000 ||
        carbs > 2000 ||
        fat > 2000) {
      _showError('That number is too big. Check for an extra digit.');
      return;
    }
    if (eatenAt.isAfter(DateTime.now())) {
      _showError('That time has not happened yet. Pick an earlier time.');
      return;
    }

    if (_editing) {
      Meal updated = Meal(
        id: widget.meal!.id,
        name: name,
        type: _type,
        eatenAt: eatenAt,
        cost: cost,
        calories: calories.round(),
        protein: protein,
        carbs: carbs,
        fat: fat,
      );
      widget.store.putMeal(updated);
    } else {
      widget.store.addMeal(
        name: name,
        type: _type,
        eatenAt: eatenAt,
        cost: cost,
        calories: calories.round(),
        protein: protein,
        carbs: carbs,
        fat: fat,
      );
    }
    Navigator.pop(context, true);
  }

  Widget _field(
    String label,
    TextEditingController controller,
    String hint, {
    bool decimal = true,
    bool watch = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Label(label),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: TextInputType.numberWithOptions(decimal: decimal),
          decoration: InputDecoration(hintText: hint),
          onChanged: (text) {
            if (watch) {
              setState(() {});
            }
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> typeChips = [];
    for (MealType type in MealType.values) {
      typeChips.add(
        ChoiceChip(
          label: Text(mealTypeLabel(type)),
          selected: _type == type,
          showCheckmark: false,
          onSelected: (value) {
            setState(() {
              _type = type;
            });
          },
        ),
      );
    }

    String title = 'Log a meal';
    String buttonText = 'Save meal';
    if (_editing) {
      title = 'Edit meal';
      buttonText = 'Save changes';
    }

    VoidCallback? onSave;
    if (_canSave) {
      onSave = _save; 
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: RoundIconButton(
                icon: Icons.arrow_back,
                tooltip: 'Back',
                size: 46,
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ),
            const SizedBox(height: 12),
            ScreenHeader(title: title),
            const Label('Meal name'),
            const SizedBox(height: 8),
            TextField(
              controller: _name,
              maxLength: 80,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Chicken adobo + rice',
                counterText: '', 
              ),
              onChanged: (text) {
                setState(() {});
              },
            ),
            const SizedBox(height: 20),
            const Label('Meal type'),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: typeChips),
            const SizedBox(height: 20),
            const Label('Time'),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _pickTime,
              icon: const Icon(Icons.schedule),
              label: Text(_time.format(context)),
              style: OutlinedButton.styleFrom(
                alignment: Alignment.centerLeft,
                minimumSize: const Size.fromHeight(54),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: _field('Cost (₱)', _cost, '95', watch: true)),
                const SizedBox(width: 12),
                Expanded(
                  child: _field('Calories', _calories, '620', decimal: false),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: _field('Protein g', _protein, '34')),
                const SizedBox(width: 10),
                Expanded(child: _field('Carbs g', _carbs, '68')),
                const SizedBox(width: 10),
                Expanded(child: _field('Fat g', _fat, '20')),
              ],
            ),
            const SizedBox(height: 30),
            if (_error != null) ErrorText(_error!),
            PopButton(
              label: buttonText,
              color: AppColors.blue,
              onPressed: onSave,
            ),
          ],
        ),
      ),
    );
  }
}
