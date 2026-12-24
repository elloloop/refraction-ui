/// Finds the row that typed letters point to, in a list or menu.
///
/// Searching wraps. One letter, or the same one repeated, starts after
/// [current] so that pressing it again moves on; a longer query starts at
/// [current] so that it stays while it still matches. A null label never
/// matches. Returns -1 when nothing does.
int typeaheadIndex(List<String?> labels, String query, int current) {
  if (query.isEmpty || labels.isEmpty) return -1;
  final repeated = query.split('').every((letter) => letter == query[0]);
  final needle = (repeated ? query[0] : query).toLowerCase();
  final start = repeated ? current + 1 : (current < 0 ? 0 : current);
  for (var offset = 0; offset < labels.length; offset++) {
    final index = (start + offset) % labels.length;
    final label = labels[index];
    if (label != null && label.trim().toLowerCase().startsWith(needle)) {
      return index;
    }
  }
  return -1;
}
