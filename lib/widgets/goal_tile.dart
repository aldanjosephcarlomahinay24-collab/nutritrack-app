import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../models/goal.dart';
import 'section_card.dart';

// one of your own goals on the Today screen
class GoalTile extends StatelessWidget {
  const GoalTile({
    super.key,
    required this.goal,
    required this.amount,
    required this.done,
    required this.onCount,
    required this.onEdit,
  });

  final Goal goal;
  final double amount;
  final bool done;
  final ValueChanged<int> onCount; // +1 or -1
  final VoidCallback onEdit;

  // "5/8", "45/120g" or "max ₱50/₱200"
  String _progressText() {
    String now = '${amount.round()}';
    String target = '${goal.target}';
    if (goal.track == Track.cost) {
      now = peso(amount);
      target = peso(goal.target.toDouble());
    }
    if (goal.track == Track.calories) {
      target = '$target kcal';
    }
    if (trackUnit(goal.track) == 'grams') {
      target = '${target}g';
    }
    if (goal.atMost) {
      return 'max $now/$target';
    }
    return '$now/$target';
  }

  Widget _circle() {
    Color color = Colors.white;
    Widget? check;
    if (done) {
      color = AppColors.blue;
      check = const Icon(Icons.check, color: Colors.white, size: 20);
    }
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(color: AppColors.ink, width: 2.5),
      ),
      child: check,
    );
  }

  @override
  Widget build(BuildContext context) {
    bool byHand = goal.track == Track.me;
    TextDecoration? line;
    if (done) {
      line = TextDecoration.lineThrough;
    }

    List<Widget> parts = [];
    if (byHand && goal.target == 1) {
      // once a day: tap the circle itself
      parts.add(
        IconButton(
          tooltip: done ? 'Mark as not done' : 'Mark as done',
          padding: EdgeInsets.zero,
          icon: _circle(),
          onPressed: () {
            onCount(done ? -1 : 1);
          },
        ),
      );
    } else {
      parts.add(_circle());
    }
    parts.add(const SizedBox(width: 12));
    parts.add(
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              goal.name,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                decoration: line,
              ),
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Pill(_progressText()),
            ),
          ],
        ),
      ),
    );
    if (byHand && goal.target > 1) {
      VoidCallback? onMinus;
      if (amount > 0) {
        onMinus = () {
          onCount(-1);
        };
      }
      parts.add(
        IconButton(
          tooltip: 'One less',
          onPressed: onMinus,
          icon: const Icon(Icons.remove_circle_outline),
        ),
      );
      parts.add(
        IconButton(
          tooltip: 'One more',
          onPressed: () {
            onCount(1);
          },
          icon: const Icon(Icons.add_circle_outline),
        ),
      );
    }
    parts.add(
      IconButton(
        tooltip: 'Edit goal',
        onPressed: onEdit,
        icon: const Icon(Icons.edit_outlined, size: 20),
      ),
    );

    return SectionCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 4, 14),
      child: Row(children: parts),
    );
  }
}
