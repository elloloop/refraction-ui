/// Messages sent before: the pure rules behind ArrowUp/ArrowDown and the
/// search. The core owns the list and the walk through it.
library;

import 'composer_types.dart';

/// Whether [caret] is on the first line of [value].
bool caretOnFirstLine(String value, int caret) =>
    !value.substring(0, caret).contains('\n');

/// Whether [caret] is on the last line of [value].
bool caretOnLastLine(String value, int caret) => !value.contains('\n', caret);

/// The newest [max] of [entries].
List<ComposerHistoryEntry> capHistory(
  List<ComposerHistoryEntry> entries,
  int max,
) => max <= 0
    ? const []
    : entries.sublist(entries.length > max ? entries.length - max : 0);

/// Adds a sent message as the newest. A blank one adds nothing, and neither
/// does the same one twice in a row.
List<ComposerHistoryEntry> appendHistory(
  List<ComposerHistoryEntry> entries,
  ComposerHistoryEntry entry,
  int max,
) => capHistory([
  ...entries,
  if (entry.text.trim().isNotEmpty &&
      (entries.isEmpty || entries.last != entry))
    entry,
], max);

/// The entries that hold [query], ignoring case: newest first, each once.
List<ComposerHistoryEntry> searchHistory(
  List<ComposerHistoryEntry> entries,
  String query,
) {
  final needle = query.toLowerCase();
  return List.unmodifiable({
    for (final entry in entries.reversed)
      if (entry.text.toLowerCase().contains(needle)) entry,
  });
}
