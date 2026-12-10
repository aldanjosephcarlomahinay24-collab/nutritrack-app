import 'package:flutter/material.dart';

class CustomGoal {
  final int id;
  final String title;
  final String? doneOn;

  const CustomGoal({required this.id, required this.title, this.doneOn});

  static String todayKey() =>
      DateUtils.dateOnly(DateTime.now()).toIso8601String().substring(0, 10);

  bool get doneToday => doneOn == todayKey();

  CustomGoal toggled() =>
      CustomGoal(id: id, title: title, doneOn: doneToday ? null : todayKey());

  CustomGoal renamed(String newTitle) =>
      CustomGoal(id: id, title: newTitle, doneOn: doneOn);
}
