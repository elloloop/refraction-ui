import '../components/command_dialog.dart';

/// A heading and the results under it, as the palette lists them.
typedef CommandSection = ({
  String heading,
  List<RefractionCommandDialogItem> items,
});

/// The recent items, only while [query] is blank, then the groups; both
/// narrowed to the chip [filter], null for all of them. An item is listed once.
List<CommandSection> commandSections({
  required List<RefractionCommandDialogGroup> groups,
  required List<RefractionCommandDialogItem> recent,
  required String query,
  required String? filter,
  required int maxRecent,
  required String recentHeading,
}) {
  final seen = <String>{};
  List<RefractionCommandDialogItem> take(
    Iterable<RefractionCommandDialogItem> items,
    String? groupScope,
  ) => [
    for (final item in items)
      if ((filter == null || (item.scope ?? groupScope) == filter) &&
          seen.add(item.id))
        item,
  ];

  final recents = query.trim().isEmpty
      ? take(recent.take(maxRecent), null)
      : const <RefractionCommandDialogItem>[];
  return [
    if (recents.isNotEmpty) (heading: recentHeading, items: recents),
    for (final group in groups)
      if (take(group.items, group.scope) case final items when items.isNotEmpty)
        (heading: group.heading, items: items),
  ];
}

/// The recent items once [chosen] is picked: it goes first, once.
List<RefractionCommandDialogItem> mergeRecent(
  List<RefractionCommandDialogItem> recent,
  RefractionCommandDialogItem chosen,
  int maxRecent,
) => [
  chosen,
  ...recent.where((item) => item.id != chosen.id),
].take(maxRecent).toList();
