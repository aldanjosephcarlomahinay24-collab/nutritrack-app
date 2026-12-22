
DateTime today() {
  DateTime now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

DateTime daysBefore(DateTime day, int count) {
  return DateTime(day.year, day.month, day.day - count);
}

String dayKey(DateTime day) {
  String month = day.month.toString().padLeft(2, '0');
  String date = day.day.toString().padLeft(2, '0');
  return '${day.year}-$month-$date';
}
