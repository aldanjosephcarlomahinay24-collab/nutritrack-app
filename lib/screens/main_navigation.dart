import 'package:flutter/material.dart';

import '../data/meal_store.dart';
import '../widgets/pop_nav_bar.dart';
import 'fuel_screen.dart';
import 'meal_plan_screen.dart';
import 'pantry_screen.dart';
import 'progress_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key, required this.store});

  final MealStore store;

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      const _ComingSoon('Today'),
      FuelScreen(store: widget.store),
      const MealPlanScreen(),
      PantryScreen(store: widget.store),
      ProgressScreen(store: widget.store),
    ];
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: selectedIndex, children: screens),
      ),
      bottomNavigationBar: PopNavBar(
        selectedIndex: selectedIndex,
        onSelected: (i) => setState(() => selectedIndex = i),
        items: const [
          PopNavItem(Icons.wb_sunny_outlined, 'Today'),
          PopNavItem(Icons.local_fire_department_outlined, 'Fuel'),
          PopNavItem(Icons.calendar_month_outlined, 'Plan'),
          PopNavItem(Icons.kitchen_outlined, 'Pantry'),
          PopNavItem(Icons.emoji_events_outlined, 'XP'),
        ],
      ),
    );
  }
}

class _ComingSoon extends StatelessWidget {
  const _ComingSoon(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        '$title is coming soon',
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
    );
  }
}
