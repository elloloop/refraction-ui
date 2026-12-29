import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/internal/filled_text.dart';

void main() {
  test('room lies on the first and last letter, and the text stays', () {
    final spans = textWithRoom('abc', spacing: 1, before: 2, after: 3);
    expect([for (final span in spans) span.text], ['a', 'b', 'c']);
    expect([for (final span in spans) span.style?.letterSpacing], [3, null, 4]);
    expect(textWithRoom('', before: 2).single.text, '');
    expect(
      textWithRoom('a', before: 2, after: 3).single.style!.letterSpacing,
      5,
    );
  });
}
