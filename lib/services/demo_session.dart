import 'package:flutter/widgets.dart';

class DemoSession extends InheritedWidget {
  const DemoSession({
    super.key,
    required this.sample,
    required this.onExit,
    required super.child,
  });

  final bool sample;
  final VoidCallback onExit;

  String get modeLabel => sample ? 'Sample week' : 'Empty';

  static DemoSession? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DemoSession>();

  @override
  bool updateShouldNotify(DemoSession oldWidget) => sample != oldWidget.sample;
}
