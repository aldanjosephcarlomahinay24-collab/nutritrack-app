import 'package:flutter/material.dart';

/// Asks "Keep editing / Discard" when the user leaves a form with changes
/// that have not been saved. Saving should close the screen with
/// Navigator.pop, which skips this check; back buttons use maybePop.
class UnsavedGuard extends StatelessWidget {
  const UnsavedGuard({super.key, required this.changed, required this.child});

  final bool Function() changed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        if (!changed() || await confirmDiscard(context)) nav.pop();
      },
      child: child,
    );
  }
}

Future<bool> confirmDiscard(BuildContext context) async {
  final discard = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Discard changes?'),
      content: const Text("Your changes haven't been saved."),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Keep editing'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Discard'),
        ),
      ],
    ),
  );
  return discard ?? false;
}
