import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_tracker/store.dart';

void main() {
  test('dayKey formats dates', () {
    expect(dayKey(DateTime(2026, 1, 5)), '2026-01-05');
  });
}
