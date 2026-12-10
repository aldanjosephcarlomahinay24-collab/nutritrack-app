import 'package:flutter_test/flutter_test.dart';
import 'package:nutritrack/utils/validation.dart';

void main() {
  test('rejects negatives, text, NaN, Infinity and huge numbers', () {
    expect(numberError('-10', 'Cost'), isNotNull);
    expect(numberError('12abc', 'Cost'), isNotNull);
    expect(numberError('NaN', 'Cost'), isNotNull);
    expect(numberError('Infinity', 'Cost'), isNotNull);
    expect(numberError('1e5', 'Cost'), isNotNull);
    expect(numberError('99999999999', 'Cost'), isNotNull);
    expect(numberError('12.5', 'Calories', whole: true), isNotNull);
  });

  test('accepts valid numbers, zero cost and blank optional fields', () {
    expect(numberError('95', 'Cost'), isNull);
    expect(numberError('0', 'Cost'), isNull);
    expect(numberError('2.5', 'Protein'), isNull);
    expect(numberError('', 'Protein'), isNull);
    expect(numberError('', 'Cost', required: true), isNotNull);
    expect(numberError('0', 'Quantity', allowZero: false), isNotNull);
  });

  test('names are trimmed and cannot be blank', () {
    expect(nameError('   ', 'meal name'), isNotNull);
    expect(nameError('  Adobo ', 'meal name'), isNull);
  });
}
