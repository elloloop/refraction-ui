import 'package:flutter/foundation.dart';

/// The rows of a task list that are selected, and the one a range goes from.
/// The same rules as on the web, where they are exported.
@immutable
class TaskSelection {
  final Set<String> ids;

  /// The row that was toggled last by itself: a range goes from there.
  final String? anchor;

  const TaskSelection([this.ids = const {}, this.anchor]);

  /// Turns one row over. A range then goes from it.
  TaskSelection toggled(String id) =>
      TaskSelection(ids.contains(id) ? ids.difference({id}) : {...ids, id}, id);

  /// Gives every row from the anchor to [id], in the [order] on the screen,
  /// what [id] turns to. The anchor stays, so that the range can be corrected.
  /// Without one it only turns [id] over.
  TaskSelection extendedTo(String id, List<String> order) {
    final anchor = this.anchor;
    final from = anchor == null ? -1 : order.indexOf(anchor);
    final to = order.indexOf(id);
    if (from == -1 || to == -1) return toggled(id);
    final range = from < to
        ? order.sublist(from, to + 1)
        : order.sublist(to, from + 1);
    return TaskSelection(
      ids.contains(id) ? ids.difference(range.toSet()) : {...ids, ...range},
      anchor,
    );
  }

  /// What the box above the list does: selects all of the [visible] rows too,
  /// or nothing where they all are.
  TaskSelection toggledAll(Iterable<String> visible) => covers(visible) == true
      ? const TaskSelection()
      : TaskSelection({...ids, ...visible}, anchor);

  /// Whether all of the [visible] rows are selected. Null for some of them.
  bool? covers(Iterable<String> visible) {
    final count = visible.where(ids.contains).length;
    if (count == 0) return false;
    return count == visible.length ? true : null;
  }
}
