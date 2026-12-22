import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../data/meal_store.dart';
import 'section_card.dart';

// shown while there are no meals at all
class SampleCard extends StatelessWidget {
  const SampleCard({super.key, required this.store});

  final MealStore store;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: SectionCard(
        color: AppColors.blueSoft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'No meals yet. Log one on Fuel, or add two weeks of made-up '
              'meals to see how the app looks.',
            ),
            const SizedBox(height: 14),
            PopButton(
              label: 'Add sample meals',
              color: Colors.white,
              textColor: AppColors.ink,
              onPressed: store.addSamples,
            ),
          ],
        ),
      ),
    );
  }
}
