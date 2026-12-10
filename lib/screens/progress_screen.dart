import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../data/meal_store.dart';
import '../services/app_session.dart';
import '../services/demo_session.dart';
import 'profile_screen.dart';
import '../widgets/section_card.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.store});

  final MealStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final badges = store.badges;
        final earned = badges.where((b) => b.earned).length;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            ScreenHeader(
              eyebrow: 'Level ${store.level}',
              title: 'Progress',
              actions: [
                if (DemoSession.maybeOf(context) case final demo?)
                  RoundIconButton(
                    icon: Icons.logout,
                    tooltip: 'Exit demo (${demo.modeLabel})',
                    onPressed: () => _exitDemo(context, demo),
                  ),
                if (AppSession.maybeOf(context) case final session?)
                  RoundIconButton(
                    icon: Icons.person_outline,
                    tooltip: 'Profile',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ProfileScreen(session: session),
                      ),
                    ),
                  ),
              ],
            ),
            _LevelCard(store: store),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'Best streak',
                    value: '${store.bestStreak}d',
                    icon: Icons.local_fire_department,
                    color: AppColors.pink,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: StatCard(
                    label: 'Under budget',
                    value: '${store.daysUnderBudget}d',
                    icon: Icons.savings_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),
            const SectionTitle('How you earned XP'),
            const SizedBox(height: 14),
            SectionCard(
              child: Column(
                children: [
                  _XpRow(
                    'Meals logged',
                    '${store.mealsLogged} x ${MealStore.xpPerMeal}',
                    store.xpFromMeals,
                  ),
                  const Divider(height: 24),
                  _XpRow(
                    'Days under budget',
                    '${store.daysUnderBudget} x ${MealStore.xpPerBudgetDay}',
                    store.xpFromBudget,
                  ),
                  const Divider(height: 24),
                  _XpRow(
                    'Shopping items bought',
                    '${store.itemsBought} x ${MealStore.xpPerItemBought}',
                    store.xpFromShopping,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            SectionTitle(
              'Badges',
              trailing: Pill(
                '$earned/${badges.length}',
                color: AppColors.blueSoft,
              ),
            ),
            const SizedBox(height: 14),
            if (store.nextBadge case final next?) ...[
              _NextBadgeCard(next),
              const SizedBox(height: 16),
            ],
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.78,
              padding: const EdgeInsets.only(bottom: 8, right: 4),
              children: [for (final badge in badges) _BadgeTile(badge)],
            ),
          ],
        );
      },
    );
  }
}

Future<void> _exitDemo(BuildContext context, DemoSession demo) async {
  final leave = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Exit demo (${demo.modeLabel})?'),
      content: const Text('Demo data is not saved and will be cleared.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Exit demo'),
        ),
      ],
    ),
  );
  if (leave == true) demo.onExit();
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.store});

  final MealStore store;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      color: AppColors.blue,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 58,
                height: 58,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.fromBorderSide(popBorder),
                ),
                child: Text(
                  '${store.level}',
                  style: const TextStyle(
                    fontFamily: monoFont,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      store.levelTitle,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '${store.totalXp} XP total',
                      style: const TextStyle(
                        fontFamily: monoFont,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 22,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.ink, width: 2.5),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: store.xpIntoLevel / MealStore.xpPerLevel,
                child: Container(color: AppColors.pink),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${store.xpToNextLevel} XP to level ${store.level + 1}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _XpRow extends StatelessWidget {
  const _XpRow(this.label, this.math, this.xp);

  final String label;
  final String math;
  final int xp;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                math,
                style: const TextStyle(
                  fontFamily: monoFont,
                  fontSize: 13,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ),
        Text(
          '+$xp XP',
          style: const TextStyle(
            fontFamily: monoFont,
            fontSize: 17,
            fontWeight: FontWeight.w900,
            color: AppColors.blue,
          ),
        ),
      ],
    );
  }
}

class _BadgeMeter extends StatelessWidget {
  const _BadgeMeter(this.badge, {this.fill = AppColors.blue});

  final AchievementBadge badge;
  final Color fill;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            height: 14,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.ink, width: 2),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: badge.progress,
              child: Container(color: fill),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          badge.earned ? 'Unlocked' : '${badge.shown} / ${badge.target}',
          style: const TextStyle(
            fontFamily: monoFont,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _BadgeIcon extends StatelessWidget {
  const _BadgeIcon(this.badge, {this.size = 64});

  final AchievementBadge badge;
  final double size;

  @override
  Widget build(BuildContext context) {
    final on = badge.earned;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: on ? Colors.white : AppColors.blueSoft,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.ink, width: 2.5),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            badge.icon,
            size: size * 0.5,
            color: on ? AppColors.ink : AppColors.muted,
          ),
          if (!on)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  color: AppColors.ink,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.lock, size: size * 0.2, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}

class _NextBadgeCard extends StatelessWidget {
  const _NextBadgeCard(this.badge);

  final AchievementBadge badge;

  @override
  Widget build(BuildContext context) {
    final left = badge.target - badge.current;
    return SectionCard(
      color: AppColors.blueSoft,
      child: Row(
        children: [
          _BadgeIcon(badge, size: 76),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Label('Almost there'),
                const SizedBox(height: 4),
                Text(
                  badge.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  '$left more to unlock',
                  style: const TextStyle(fontSize: 14, color: AppColors.muted),
                ),
                const SizedBox(height: 10),
                _BadgeMeter(badge, fill: AppColors.pink),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile(this.badge);

  final AchievementBadge badge;

  @override
  Widget build(BuildContext context) {
    final on = badge.earned;
    return SectionCard(
      color: on ? AppColors.pink : Colors.white,
      radius: 22,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BadgeIcon(badge),
          const Spacer(),
          Text(
            badge.title,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: on ? AppColors.ink : AppColors.muted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            badge.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12.5, color: AppColors.ink),
          ),
          const SizedBox(height: 10),
          _BadgeMeter(badge),
        ],
      ),
    );
  }
}
