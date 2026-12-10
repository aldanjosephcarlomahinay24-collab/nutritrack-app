import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutritrack/widgets/unsaved_guard.dart';

Widget _app(ValueNotifier<String> text) => MaterialApp(
  home: Builder(
    builder: (context) => TextButton(
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => UnsavedGuard(
            changed: () => text.value != '',
            child: Scaffold(
              body: TextButton(
                onPressed: () => Navigator.maybePop(context),
                child: const Text('Back'),
              ),
            ),
          ),
        ),
      ),
      child: const Text('Open'),
    ),
  ),
);

void main() {
  testWidgets('no changes closes without asking', (t) async {
    final text = ValueNotifier('');
    await t.pumpWidget(_app(text));
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('Discard changes?'), findsNothing);
    expect(find.text('Open'), findsOneWidget);
  });

  testWidgets('changes ask Keep editing or Discard', (t) async {
    final text = ValueNotifier('Rice');
    await t.pumpWidget(_app(text));
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();

    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await t.tap(find.text('Keep editing'));
    await t.pumpAndSettle();
    expect(find.text('Back'), findsOneWidget);

    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await t.tap(find.text('Discard'));
    await t.pumpAndSettle();
    expect(find.text('Open'), findsOneWidget);
  });
}
