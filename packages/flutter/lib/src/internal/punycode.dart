/// Writes a host name in ASCII, as browsers show one whose letters could pass
/// for others (RFC 3492).
library;

import 'dart:math' as math;

/// [host] with every label that is not ASCII written as `xn--`.
String asciiHost(String host) => host
    .split('.')
    .map(
      (label) => label.runes.every((rune) => rune < 128)
          ? label
          : 'xn--${_encode(label.runes.toList())}',
    )
    .join('.');

String _encode(List<int> input) {
  const base = 36, tMin = 1, tMax = 26, skew = 38, damp = 700;
  String digit(int value) =>
      String.fromCharCode(value < 26 ? 97 + value : 22 + value);

  final basic = input.where((c) => c < 128).toList();
  final output = StringBuffer(String.fromCharCodes(basic));
  if (basic.isNotEmpty) output.write('-');

  var point = 128, delta = 0, bias = 72;
  var done = basic.length;
  while (done < input.length) {
    final next = input.where((c) => c >= point).reduce(math.min);
    delta += (next - point) * (done + 1);
    point = next;
    for (final c in input) {
      if (c < point) delta++;
      if (c != point) continue;
      var q = delta;
      for (var k = base; ; k += base) {
        final t = (k - bias).clamp(tMin, tMax);
        if (q < t) break;
        output.write(digit(t + (q - t) % (base - t)));
        q = (q - t) ~/ (base - t);
      }
      output.write(digit(q));

      // Adapts the bias to the size of the last step.
      var d = done == basic.length ? delta ~/ damp : delta ~/ 2;
      d += d ~/ (done + 1);
      var k = 0;
      while (d > (base - tMin) * tMax ~/ 2) {
        d ~/= base - tMin;
        k += base;
      }
      bias = k + (base - tMin + 1) * d ~/ (d + skew);
      delta = 0;
      done++;
    }
    delta++;
    point++;
  }
  return output.toString();
}
