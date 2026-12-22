import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../data/days.dart';
import '../data/game.dart';
import '../data/meal_store.dart';
import '../models/goal.dart';
import '../widgets/goal_tile.dart';
import '../widgets/level_bar.dart';
import '../widgets/level_up.dart';
import '../widgets/sample_card.dart';
import '../widgets/section_card.dart';
import 'goal_form_screen.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
    required this.onOpenProgress,
  });

  final MealStore store;
  final VoidCallback onOpenProgress;

  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  String _dateLabel(DateTime date) {
    String weekday = _weekdays[date.weekday - 1];
    String month = _months[date.month - 1];
    return '$weekday, $month ${date.day}';
  }

  void _openGoalForm(BuildContext context, Goal? goal) {
    if (goal == null && store.activeGoals.length >= 8) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You can have up to 8 goals at once.')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) {
          return GoalFormScreen(store: store, goal: goal);
        },
      ),
    );
  }

  // tapped + or - (or the check circle) on a goal
  void _count(BuildContext context, Goal goal, int change) {
    Game before = store.game;
    store.countGoal(goal, change);
    Game after = store.game;
    if (after.goalsDone > before.goalsDone) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Goal done!  +${Game.xpPerGoal} XP')),
      );
    }
    if (after.level > before.level) {
      showLevelUp(context, after);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final totals = store.totalsOn(today());
        final meals = store.todayMeals;
        final streak = store.currentStreak;
        final game = store.game;
        final profile = store.profile;
        final goals = [
          _Goal('Log 3 meals', 'FOOD', '${meals.length}/3', meals.length >= 3),
          _Goal(
            'Stay under budget',
            'BUDGET',
            peso(totals.cost),
            totals.cost <= profile.dailyBudget && meals.isNotEmpty,
          ),
          _Goal(
            'Hit protein goal',
            'FUEL',
            '${totals.protein.round()}g',
            totals.protein >= profile.proteinGoal,
          ),
        ];
        // count done goals + make the rows
        int done = 0;
        List<Widget> goalRows = [];
        for (_Goal goal in goals) {
          if (goal.done) {
            done = done + 1;
          }
          goalRows.add(_GoalRow(goal: goal));
          goalRows.add(const SizedBox(height: 16));
        }

        // then the goals you made yourself
        List<Goal> myGoals = store.activeGoals;
        String now = dayKey(today());
        for (Goal goal in myGoals) {
          if (goal.doneOn(now, meals)) {
            done = done + 1;
          }
          goalRows.add(
            GoalTile(
              goal: goal,
              amount: goal.amountOn(now, meals),
              done: goal.doneOn(now, meals),
              onCount: (change) {
                _count(context, goal, change);
              },
              onEdit: () {
                _openGoalForm(context, goal);
              },
            ),
          );
          goalRows.add(const SizedBox(height: 16));
        }
        int total = goals.length + myGoals.length;

        List<Widget> page = [
          ScreenHeader(
            eyebrow: _dateLabel(DateTime.now()),
            title: '${store.greeting},\n${profile.name}',
          ),
          _StreakCard(streak: streak, best: game.bestStreak),
          const SizedBox(height: 22),
          LevelStrip(game: game, onTap: onOpenProgress),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.restaurant,
                  value: '${meals.length}/3',
                  label: 'Meals',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: StatCard(
                  icon: Icons.account_balance_wallet_outlined,
                  value: peso(totals.cost),
                  label: 'of ${peso(profile.dailyBudget.toDouble())}',
                  color: AppColors.pink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),
          SectionTitle("Today's goals", trailing: Pill('$done/$total done')),
          const SizedBox(height: 14),
        ];
        if (!store.hasMeals) {
          page.insert(1, SampleCard(store: store));
        }
        page.addAll(goalRows);
        page.add(
          OutlinedButton.icon(
            onPressed: () {
              _openGoalForm(context, null);
            },
            icon: const Icon(Icons.add),
            label: const Text('Add your own goal'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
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

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.streak, required this.best});

  final int streak;
  final int best;

  @override
  Widget build(BuildContext context) {
    bool isRecord = streak > 0 && streak >= best;

    String dayText = 'DAYS';
    if (streak == 1) {
      dayText = 'DAY';
    }

    // the fire badge
    List<Widget> badge = [
      Transform.rotate(
        angle: 0.12,
        child: Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.fromBorderSide(popBorder),
            boxShadow: popShadow,
          ),
          child: const Icon(
            Icons.local_fire_department,
            size: 40,
            color: AppColors.ink,
          ),
        ),
      ),
    ];
    if (isRecord) {
      badge.add(const SizedBox(height: 12));
      badge.add(
        Transform.rotate(
          angle: 0.08,
          child: const Pill(
            'NEW PR',
            color: AppColors.ink,
            textColor: Colors.white,
          ),
        ),
      );
    }
    return SectionCard(
      color: AppColors.blue,
      padding: const EdgeInsets.fromLTRB(24, 22, 18, 22),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Label('Logging streak', color: Colors.white),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$streak',
                      style: const TextStyle(
                        fontSize: 72,
                        height: 1,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            dayText,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Pill('BEST $best'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(children: badge),
        ],
      ),
    );
  }
}

class _Goal {
  const _Goal(this.title, this.tag, this.value, this.done);

  final String title;
  final String tag;
  final String value;
  final bool done;
}

class _GoalRow extends StatelessWidget {
  const _GoalRow({required this.goal});

  final _Goal goal;

  @override
  Widget build(BuildContext context) {
    // done goal = blue check + crossed out
    Color circleColor = Colors.white;
    Widget? checkIcon;
    TextDecoration? line;
    if (goal.done) {
      circleColor = AppColors.blue;
      checkIcon = const Icon(Icons.check, color: Colors.white, size: 20);
      line = TextDecoration.lineThrough;
    }

    return SectionCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: circleColor,
              border: Border.all(color: AppColors.ink, width: 2.5),
            ),
            child: checkIcon,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  goal.title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    decoration: line,
                  ),
                ),
                const SizedBox(height: 8),
                Pill(goal.tag),
              ],
            ),
          ),
          Pill(goal.value),
        ],
      ),
    );
  }
}
