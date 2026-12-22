import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/days.dart';
import '../data/meal_store.dart';
import '../widgets/pop_nav_bar.dart';
import 'fuel_screen.dart';
import 'meal_plan_screen.dart';
import 'profile_screen.dart';
import 'progress_screen.dart';
import 'today_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({
    super.key,
    required this.store,
    required this.onLogOut,
  });

  final MealStore store;
  final VoidCallback onLogOut;

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selectedIndex = 0;
  DateTime _day = today();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    widget.store.addListener(_showError);
    _timer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (_day != today()) {
        _day = today();
        widget.store.refresh();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    widget.store.removeListener(_showError);
    super.dispose();
  }

  void _showError() {
    String? message = widget.store.errorMessage;
    if (message == null) {
      return;
    }
    widget.store.errorMessage = null;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _openTab(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  void _logOut() {
    ScaffoldMessenger.of(context).clearSnackBars();
    widget.onLogOut();
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> screens = [
      TodayScreen(
        store: widget.store,
        onOpenProgress: () {
          _openTab(2);
        },
      ),
      FuelScreen(store: widget.store),
      ProgressScreen(store: widget.store),
      MealPlanScreen(store: widget.store),
      ProfileScreen(store: widget.store, onLogOut: _logOut),
    ];
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: selectedIndex, children: screens),
      ),
      bottomNavigationBar: PopNavBar(
        selectedIndex: selectedIndex,
        onSelected: _openTab,
        items: const [
          PopNavItem(Icons.wb_sunny_outlined, 'Today'),
          PopNavItem(Icons.local_fire_department_outlined, 'Fuel'),
          PopNavItem(Icons.emoji_events_outlined, 'XP'),
          PopNavItem(Icons.calendar_month_outlined, 'Plan'),
          PopNavItem(Icons.person_outline, 'Profile'),
        ],
      ),
    );
  }
}
