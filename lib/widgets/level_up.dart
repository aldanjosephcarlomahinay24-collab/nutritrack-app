import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../data/game.dart';
import 'level_bar.dart';
import 'section_card.dart';

// the popup when you reach a new level
void showLevelUp(BuildContext context, Game game) {
  showDialog<void>(
    context: context,
    builder: (context) {
      return Dialog(
        backgroundColor: gameBlack,
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(game.rankIcon, size: 96, color: gameGold),
              const SizedBox(height: 16),
              const Text(
                'LEVEL UP!',
                style: TextStyle(
                  fontFamily: monoFont,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: gameGold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'You reached level ${game.level}\n${game.rank}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: monoFont,
                  fontSize: 17,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              PopButton(
                label: 'Continue',
                color: AppColors.blue,
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}
