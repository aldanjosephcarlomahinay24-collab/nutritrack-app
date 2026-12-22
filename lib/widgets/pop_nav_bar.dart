import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';

class PopNavItem {
  const PopNavItem(this.icon, this.label);

  final IconData icon;
  final String label;
}

class PopNavBar extends StatelessWidget {
  const PopNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<PopNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    // a button for each tab
    List<Widget> buttons = [];
    for (int i = 0; i < items.length; i++) {
      buttons.add(
        Expanded(
          child: _NavButton(
            item: items[i],
            selected: i == selectedIndex,
            onTap: () {
              onSelected(i);
            },
          ),
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: popBorder),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
          child: Row(children: buttons),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final PopNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color iconColor = AppColors.ink;
    Color textColor = AppColors.muted;
    BoxDecoration? decoration;
    if (selected) {
      iconColor = Colors.white;
      textColor = Colors.white;
      decoration = BoxDecoration(
        color: AppColors.blue,
        borderRadius: BorderRadius.circular(24),
        border: Border.fromBorderSide(popBorder),
        boxShadow: popShadow,
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
          decoration: decoration,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(item.icon, color: iconColor, size: 26),
              const SizedBox(height: 4),
              // shrinks the word a bit if 5 tabs don't fit
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.label.toUpperCase(),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
