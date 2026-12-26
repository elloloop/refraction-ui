import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/internal/new_lines.dart';

void main() {
  test('Tells what a log has gained', () {
    for (final (before, now, gained) in const [
      ('', 'abc', 'abc'),
      ('abc', 'abc', ''),
      ('abc', 'abcd', 'd'),
      // Its oldest lines went.
      ('abc', 'bcd', 'd'),
      ('aaa', 'aaaa', 'a'),
      // It was cleared, and started again.
      ('abc', '', ''),
      ('abc', 'xy', 'xy'),
      // Its last line changed, or went.
      ('abc', 'abx', 'x'),
      ('abc', 'ab', ''),
    ]) {
      expect(
        newLines(before.split(''), now.split(''), (a, b) => a == b).join(),
        gained,
        reason: '$before → $now',
      );
    }
  });
}
