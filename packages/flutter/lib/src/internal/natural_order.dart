import 'canonical_decompositions.g.dart';

final RegExp _accents = RegExp('[\u0300-\u036f]');

/// A text, to be sorted as a person looks for it: capitals and accents do not
/// count, and a number inside it counts by its amount, so that "Step 9" comes
/// before "Step 10".
///
/// Dart has no order of letters by language. A column that needs one brings
/// its own comparison.
class NaturalText implements Comparable<NaturalText> {
  final String _folded;

  NaturalText(String text) : _folded = _fold(text);

  static String _fold(String text) {
    final folded = StringBuffer();
    for (final codePoint in text.runes) {
      folded.write(
        canonicalDecompositions[codePoint] ?? String.fromCharCode(codePoint),
      );
    }
    return folded.toString().toLowerCase().replaceAll(_accents, '');
  }

  static bool _isDigit(int unit) => unit >= 0x30 && unit <= 0x39;

  /// The number that begins at [start], without leading zeros, and its end.
  static (String, int) _number(String text, int start) {
    var end = start;
    while (end < text.length && _isDigit(text.codeUnitAt(end))) {
      end++;
    }
    var first = start;
    while (first < end && text.codeUnitAt(first) == 0x30) {
      first++;
    }
    return (text.substring(first, end), end);
  }

  @override
  int compareTo(NaturalText other) {
    final a = _folded, b = other._folded;
    var i = 0, j = 0;
    while (i < a.length && j < b.length) {
      final x = a.codeUnitAt(i), y = b.codeUnitAt(j);
      if (_isDigit(x) && _isDigit(y)) {
        final (numberA, endA) = _number(a, i);
        final (numberB, endB) = _number(b, j);
        // Of two numbers without leading zeros, the longer is the larger.
        final byLength = numberA.length - numberB.length;
        final order = byLength != 0 ? byLength : numberA.compareTo(numberB);
        if (order != 0) return order;
        i = endA;
        j = endB;
      } else {
        if (x != y) return x - y;
        i++;
        j++;
      }
    }
    return (a.length - i) - (b.length - j);
  }
}
