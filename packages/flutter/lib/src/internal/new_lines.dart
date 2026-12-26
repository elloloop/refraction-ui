/// The entries of [now] that a reader of [before] has not heard: those after
/// what the two have in common.
///
/// A log grows at its end. It may drop its oldest entries as it does, and it
/// may start again.
Iterable<T> newLines<T>(
  List<T> before,
  List<T> now,
  bool Function(T a, T b) same,
) {
  for (var dropped = 0; dropped < before.length; dropped++) {
    final kept = before.length - dropped;
    if (kept > now.length) continue;
    var i = 0;
    while (i < kept && same(before[dropped + i], now[i])) {
      i++;
    }
    if (i == kept) return now.skip(kept);
  }
  // The last one was changed, as a count that goes up is.
  var i = 0;
  while (i < before.length && i < now.length && same(before[i], now[i])) {
    i++;
  }
  return now.skip(i);
}
