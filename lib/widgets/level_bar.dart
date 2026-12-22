import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../data/game.dart';

const gameBlack = Color(0xFF14161C);
const gameGold = Color(0xFFFFD84A);
const gameGreen = Color(0xFF8FF0A4);

// 10 blocks, one for every 10 XP
class LevelBar extends StatelessWidget {
  const LevelBar({super.key, required this.xp});

  final int xp; // 0 to 99

  @override
  Widget build(BuildContext context) {
    List<Widget> blocks = [];
    for (int i = 0; i < 10; i++) {
      Color color = const Color(0xFF3A3D4A);
      if (xp >= (i + 1) * 10) {
        color = AppColors.pink;
      }
      blocks.add(
        Expanded(
          child: Container(
            height: 14,
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            color: color,
          ),
        ),
      );
    }
    return Row(children: blocks);
  }
}

// the black strip on Today. Tap it to open Progress
class LevelStrip extends StatelessWidget {
  const LevelStrip({super.key, required this.game, required this.onTap});

  final Game game;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: gameBlack,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(game.rankIcon, color: gameGold, size: 26),
              const SizedBox(width: 8),
              Text(
                'LV ${game.level}',
                style: const TextStyle(
                  fontFamily: monoFont,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: gameGold,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: LevelBar(xp: game.xpIntoLevel)),
              const SizedBox(width: 12),
              Text(
                '${game.xpIntoLevel}/${Game.xpPerLevel} XP',
                style: const TextStyle(
                  fontFamily: monoFont,
                  fontSize: 13,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
