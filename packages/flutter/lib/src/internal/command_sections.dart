import '../components/command_dialog.dart';

/// A heading and the results under it, as the palette lists them.
typedef CommandSection = ({
  String heading,
  List<RefractionCommandDialogItem> items,
});

/// The id of the chip that shows every scope.
const allFilterId = 'all';

/// The chips: the one for every scope first, called [allLabel] unless [filters]
/// has one of that id, and each id once. None without any [filters].
List<RefractionCommandDialogFilter> filterChips(
  List<RefractionCommandDialogFilter> filters,
  String allLabel,
) {
  if (filters.isEmpty) return const [];
  final own = filters.where((filter) => filter.id == allFilterId).firstOrNull;
  final seen = {allFilterId};
  return [
    own ?? RefractionCommandDialogFilter(id: allFilterId, label: allLabel),
    for (final filter in filters)
      if (seen.add(filter.id)) filter,
  ];
}

/// The recent items, only while [query] is blank, then the groups; both
/// narrowed to the chip [filter]. An item is listed once.
List<CommandSection> commandSections({
  required List<RefractionCommandDialogGroup> groups,
  required List<RefractionCommandDialogItem> recent,
  required String query,
  required String filter,
  required int maxRecent,
  required String recentHeading,
}) {
  final seen = <String>{};
  List<RefractionCommandDialogItem> take(
    Iterable<RefractionCommandDialogItem> items,
    String? groupScope,
  ) => [
    for (final item in items)
      if ((filter == allFilterId || (item.scope ?? groupScope) == filter) &&
          seen.add(item.id))
        item,
  ];

  final recents = query.trim().isEmpty
      ? take(_firsts(recent, maxRecent), null)
      : const <RefractionCommandDialogItem>[];
  return [
    if (recents.isNotEmpty) (heading: recentHeading, items: recents),
    for (final group in groups)
      if (take(group.items, group.scope) case final items when items.isNotEmpty)
        (heading: group.heading, items: items),
  ];
}

/// [item] with the scope of its group in [groups], for a list that has none,
/// such as the recent items. One of a class of the caller's own is kept as it
/// is.
RefractionCommandDialogItem withScope(
  RefractionCommandDialogItem item,
  List<RefractionCommandDialogGroup> groups,
) {
  if (item.scope != null || item.runtimeType != RefractionCommandDialogItem) {
    return item;
  }
  final scope = groups
      .where((group) => group.items.contains(item))
      .firstOrNull
      ?.scope;
  if (scope == null) return item;
  return RefractionCommandDialogItem(
    id: item.id,
    label: item.label,
    description: item.description,
    scope: scope,
    icon: item.icon,
    disabled: item.disabled,
  );
}

/// The recent items once [chosen] is picked: it goes first, once.
List<RefractionCommandDialogItem> mergeRecent(
  List<RefractionCommandDialogItem> recent,
  RefractionCommandDialogItem chosen,
  int maxRecent,
) => _firsts([chosen, ...recent], maxRecent);

/// The first [most] of [items], each id once.
List<RefractionCommandDialogItem> _firsts(
  List<RefractionCommandDialogItem> items,
  int most,
) {
  final seen = <String>{};
  return items.where((item) => seen.add(item.id)).take(most).toList();
}
