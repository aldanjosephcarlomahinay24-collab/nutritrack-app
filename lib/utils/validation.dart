final _whole = RegExp(r'^\d+$');
final _decimal = RegExp(r'^(\d+\.?\d*|\.\d+)$');

String? numberError(
  String text,
  String label, {
  bool required = false,
  bool whole = false,
  bool allowZero = true,
  double max = 100000,
}) {
  final t = text.trim();
  if (t.isEmpty) return required ? '$label is required' : null;
  if (t.startsWith('-')) return '$label can\'t be negative';
  if (!(whole ? _whole : _decimal).hasMatch(t)) {
    return whole ? '$label must be a whole number' : '$label must be a number';
  }
  final v = double.parse(t);
  if (v > max) return '$label is too large';
  if (!allowZero && v == 0) return '$label must be above 0';
  return null;
}

double? numberValue(String text) {
  final t = text.trim();
  return t.isEmpty ? null : double.tryParse(t);
}

String? nameError(String text, String label) {
  final t = text.trim();
  if (t.isEmpty) return 'Enter a $label';
  if (t.length > 80) {
    return '${label[0].toUpperCase()}${label.substring(1)} is too long';
  }
  return null;
}
