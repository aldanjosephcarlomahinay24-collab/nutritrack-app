import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../data/days.dart';
import '../data/game.dart';
import '../data/meal_store.dart';
import '../widgets/level_bar.dart';
import '../widgets/section_card.dart';

// The XP tab: level, quest log and badges.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key, required this.store});

  final MealStore store;

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  int daysShown = 7;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, child) {
        Game game = widget.store.game;
        List<Widget> page = [
          const ScreenHeader(title: 'Progress'),
          _LevelCard(game: game),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.bolt,
                  value: '${game.xp}',
                  label: 'XP',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  icon: Icons.local_fire_department,
                  value: '${widget.store.currentStreak}d',
                  label: 'Streak',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  icon: Icons.flag,
                  value: '${game.goalsDone}',
                  label: 'Goals',
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),
          const SectionTitle('Quest log'),
          const SizedBox(height: 14),
          _QuestLog(game: game, daysShown: daysShown),
        ];
        if (game.log.length > daysShown) {
          page.add(const SizedBox(height: 14));
          page.add(
            TextButton(
              onPressed: () {
                setState(() {
                  daysShown = daysShown + 14;
                });
              },
              child: const Text('Show older days'),
            ),
          );
        }
        page.add(const SizedBox(height: 26));
        page.add(
          SectionTitle(
            'Badges',
            trailing: Pill('${game.badgesEarned}/${game.badges.length}'),
          ),
        );
        page.add(const SizedBox(height: 14));
        for (GameBadge badge in game.badges) {
          page.add(_BadgeRow(badge: badge));
          page.add(const SizedBox(height: 14));
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: page,
        );
      },
    );
  }
}

// the black card: icon, level, rank and the XP bar
class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      color: gameBlack,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(game.rankIcon, size: 64, color: gameGold),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LV ${game.level}',
                      style: const TextStyle(
                        fontFamily: monoFont,
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        color: gameGold,
                      ),
                    ),
                    Text(
                      game.rank,
                      style: const TextStyle(
                        fontFamily: monoFont,
                        fontSize: 17,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          LevelBar(xp: game.xpIntoLevel),
          const SizedBox(height: 10),
          Text(
            '${game.xpIntoLevel}/${Game.xpPerLevel} XP '
            'to level ${game.level + 1}',
            style: const TextStyle(fontFamily: monoFont, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

// what happened on each day, like a game console
class _QuestLog extends StatelessWidget {
  const _QuestLog({required this.game, required this.daysShown});

  final Game game;
  final int daysShown;

  TextStyle _style(Color color) {
    return TextStyle(
      fontFamily: monoFont,
      fontSize: 14,
      height: 1.5,
      color: color,
    );
  }

  Widget _line(LogLine line) {
    IconData icon = Icons.chevron_right;
    Color color = Colors.white;
    if (line.kind == LineKind.levelUp) {
      icon = Icons.arrow_circle_up;
      color = gameGold;
    }
    if (line.kind == LineKind.badge) {
      icon = Icons.verified;
      color = AppColors.pink;
    }
    List<Widget> parts = [
      Icon(icon, size: 18, color: color),
      const SizedBox(width: 6),
      Expanded(child: Text(line.text, style: _style(color))),
    ];
    if (line.xp > 0) {
      parts.add(Text(' +${line.xp}', style: _style(gameGreen)));
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: parts);
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> rows = [];
    for (LogDay day in game.log.take(daysShown)) {
      String title = '${day.date.month}/${day.date.day}';
      if (day.date == today()) {
        title = 'TODAY';
      }
      if (rows.isNotEmpty) {
        rows.add(const SizedBox(height: 16));
      }
      rows.add(
        Row(
          children: [
            Expanded(child: Text(title, style: _style(AppColors.blueLight))),
            Text('+${day.xp} XP', style: _style(gameGreen)),
          ],
        ),
      );
      for (LogLine line in day.lines) {
        rows.add(_line(line));
      }
    }
    if (rows.isEmpty) {
      rows.add(
        Text(
          'No quests yet. Log a meal to start your adventure.',
          style: _style(Colors.white),
        ),
      );
    }
    return SectionCard(
      color: gameBlack,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: rows,
      ),
    );
  }
}

class _BadgeRow extends StatelessWidget {
  const _BadgeRow({required this.badge});

  final GameBadge badge;

  @override
  Widget build(BuildContext context) {
    // locked badges are grey with a lock
    Color color = const Color(0xFFEEEEEE);
    IconData mark = Icons.lock_outline;
    if (badge.earned) {
      color = gameGold;
      mark = Icons.check_circle;
    }
    return SectionCard(
      color: color,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(badge.icon, size: 34),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  badge.title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(badge.description),
              ],
            ),
          ),
          Icon(mark, size: 22),
        ],
      ),
    );
  }
}
