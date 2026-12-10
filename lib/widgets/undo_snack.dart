import 'package:flutter/material.dart';

import '../data/meal_store.dart';

void showUndo(ScaffoldMessengerState messenger, MealStore store, String text) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(label: 'Undo', onPressed: store.undo),
      ),
    );
}
