import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../data/meal_store.dart';
import '../models/goal.dart';
import '../widgets/section_card.dart';

// a ready-made goal to fill the form with
class QuickPick {
  const QuickPick(this.name, this.track, this.atMost, this.target);

  final String name;
  final Track track;
  final bool atMost;
  final int target;
}

// One form for adding AND editing a goal.
class GoalFormScreen extends StatefulWidget {
  const GoalFormScreen({super.key, required this.store, this.goal});

  final MealStore store;
  final Goal? goal;

  @override
  State<GoalFormScreen> createState() => _GoalFormScreenState();
}

class _GoalFormScreenState extends State<GoalFormScreen> {
  static const picks = [
    QuickPick('Drink 8 glasses of water', Track.me, false, 8),
    QuickPick('Eat a vegetable', Track.me, false, 1),
    QuickPick('Eat fruit', Track.me, false, 1),
    QuickPick('Walk after a meal', Track.me, false, 1),
    QuickPick('Spend ₱200 or less', Track.cost, true, 200),
  ];

  final TextEditingController _name = TextEditingController();
  final TextEditingController _target = TextEditingController(text: '1');
  Track _track = Track.me;
  bool _atMost = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    Goal? goal = widget.goal;
    if (goal != null) {
      _name.text = goal.name;
      _target.text = '${goal.target}';
      _track = goal.track;
      _atMost = goal.atMost;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    super.dispose();
  }

  void _usePick(QuickPick pick) {
    setState(() {
      _name.text = pick.name;
      _target.text = '${pick.target}';
      _track = pick.track;
      _atMost = pick.atMost;
      _error = null;
    });
  }

  void _pickTrack(Track track) {
    setState(() {
      _track = track;
      _atMost = track == Track.cost;
      _target.text = '';
    });
  }

  void _save() {
    String name = _name.text.trim();
    int target = int.tryParse(_target.text.trim()) ?? 0;
    String? error;
    if (name.isEmpty) {
      error = 'Enter a name for the goal.';
    } else if (target <= 0) {
      error = 'The target must be a whole number above 0.';
    } else if (target > 100000) {
      error = 'That target is too big.';
    }
    if (error != null) {
      setState(() {
        _error = error;
      });
      return;
    }

    Goal? goal = widget.goal;
    if (goal == null) {
      widget.store.addGoal(
        name: name,
        track: _track,
        atMost: _atMost,
        target: target,
      );
    } else {
      widget.store.editGoal(
        goal,
        name: name,
        track: _track,
        atMost: _atMost,
        target: target,
      );
    }
    Navigator.pop(context);
  }

  void _delete() {
    Goal goal = widget.goal!;
    MealStore store = widget.store;
    store.deleteGoal(goal);
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Goal deleted'),
        action: SnackBarAction(
          label: 'Undo',
          textColor: Colors.white,
          onPressed: () {
            store.putGoal(goal);
          },
        ),
      ),
    );
    Navigator.pop(context);
  }

  Widget _chip(String text, bool selected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(text),
      selected: selected,
      showCheckmark: false,
      onSelected: (value) {
        onTap();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    bool editing = widget.goal != null;
    List<Widget> page = [
      Align(
        alignment: Alignment.centerLeft,
        child: RoundIconButton(
          icon: Icons.arrow_back,
          tooltip: 'Back',
          size: 46,
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      const SizedBox(height: 12),
      ScreenHeader(title: editing ? 'Edit goal' : 'New goal'),
    ];

    if (!editing) {
      List<Widget> pickChips = [];
      for (QuickPick pick in picks) {
        pickChips.add(
          _chip(pick.name, false, () {
            _usePick(pick);
          }),
        );
      }
      page.add(const Label('Quick picks'));
      page.add(const SizedBox(height: 10));
      page.add(Wrap(spacing: 8, runSpacing: 8, children: pickChips));
      page.add(const SizedBox(height: 22));
    }

    page.add(const Label('Goal name'));
    page.add(const SizedBox(height: 8));
    page.add(
      TextField(
        controller: _name,
        maxLength: 50,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          hintText: 'Drink water',
          counterText: '',
        ),
      ),
    );
    page.add(const SizedBox(height: 22));

    List<Widget> trackChips = [];
    for (Track track in Track.values) {
      trackChips.add(
        _chip(trackLabel(track), _track == track, () {
          _pickTrack(track);
        }),
      );
    }
    page.add(const Label('How it is tracked'));
    page.add(const SizedBox(height: 10));
    page.add(Wrap(spacing: 8, runSpacing: 8, children: trackChips));
    page.add(const SizedBox(height: 18));

    String note = 'You mark this one yourself on Today.';
    if (_track != Track.me) {
      note = 'This one fills in by itself from the meals you log.';
      if (_atMost) {
        note = '$note It pays out when the day is over.';
      }
      page.add(
        Wrap(
          spacing: 8,
          children: [
            _chip('At least', !_atMost, () {
              setState(() {
                _atMost = false;
              });
            }),
            _chip('At most', _atMost, () {
              setState(() {
                _atMost = true;
              });
            }),
          ],
        ),
      );
      page.add(const SizedBox(height: 18));
    }

    page.add(Label('Target (${trackUnit(_track)})'));
    page.add(const SizedBox(height: 8));
    page.add(
      TextField(controller: _target, keyboardType: TextInputType.number),
    );
    page.add(const SizedBox(height: 14));
    page.add(Text(note, style: const TextStyle(color: AppColors.muted)));
    page.add(const SizedBox(height: 22));
    if (_error != null) {
      page.add(ErrorText(_error!));
    }
    page.add(
      PopButton(
        label: editing ? 'Save changes' : 'Add goal',
        color: AppColors.blue,
        onPressed: _save,
      ),
    );
    if (editing) {
      page.add(const SizedBox(height: 18));
      page.add(
        TextButton(
          onPressed: _delete,
          child: const Text('Delete this goal'),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: page,
        ),
      ),
    );
  }
}
