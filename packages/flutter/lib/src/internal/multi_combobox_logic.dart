/// Whether [label] matches what was typed: it holds the trimmed query,
/// ignoring case. A blank query matches everything.
bool queryMatches(String label, String query) =>
    label.trim().toLowerCase().contains(query.trim().toLowerCase());

/// Whether "Create …" is offered: something was typed, and no label is it.
bool offersCreate(String query, Iterable<String> labels) {
  final needle = query.trim().toLowerCase();
  return needle.isNotEmpty &&
      !labels.any((label) => label.trim().toLowerCase() == needle);
}

/// The next row that can be chosen from [current], [step] rows on and round
/// the ends. From outside the list, a step down finds the first and a step up
/// the last. -1 when none can.
int stepEnabled(List<bool> enabled, int current, int step) {
  final count = enabled.length;
  if (count == 0) return -1;
  final start = current >= 0 && current < count
      ? current
      : step > 0
      ? -1
      : count;
  for (var offset = 1; offset <= count; offset++) {
    final index = (start + step * offset) % count;
    if (enabled[index]) return index;
  }
  return -1;
}
