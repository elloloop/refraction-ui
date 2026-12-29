import 'key_display.dart';
import 'natural_order.dart';

/// Modifiers in the order that they are printed.
const List<String> _modifiers = ['Ctrl', 'Alt', 'Shift', 'Meta'];

/// Other words that a key is found by, on either keyboard.
const Map<String, List<String>> _synonyms = {
  'Meta': ['cmd', 'command', 'meta', 'win', 'super'],
  'Ctrl': ['ctrl', 'control'],
  'Alt': ['alt', 'option', 'opt'],
  'Enter': ['enter', 'return'],
  'Escape': ['esc', 'escape'],
  'Delete': ['del', 'delete'],
  ' ': ['space'],
  '/': ['slash'],
  '?': ['question'],
};

/// The keys of [words] on one keyboard, modifiers first and none twice.
List<String> orderKeys(Iterable<String> words, {required bool apple}) {
  final keys = {
    for (final word in words)
      if (word == ' ' || word.trim().isNotEmpty) keyOf(word, apple: apple),
  };
  return [
    ..._modifiers.where(keys.contains),
    ...keys.where((key) => !_modifiers.contains(key)),
  ];
}

/// Shortcuts that do the same thing, as one row of the list.
class ShortcutRow {
  /// Creates a row with no combinations yet.
  ShortcutRow(this.group, this.description);

  /// The heading that it is under.
  final String group;

  /// What the shortcut does.
  final String description;

  /// Each combination of keys that does it.
  final List<List<String>> combos = [];

  /// The keys as they are read: "Command + K or ?".
  String keysLabel(String alternative, {required bool apple}) => combos
      .map(
        (combo) => combo.map((key) => keyName(key, apple: apple)).join(' + '),
      )
      .join(' $alternative ');

  bool _matches(List<String> terms, {required bool apple}) {
    final text = [
      description,
      group,
      for (final combo in combos)
        for (final key in combo) ...[
          key,
          keyName(key, apple: apple),
          (apple ? appleKeyDisplay : otherKeyDisplay)[key] ?? '',
          ...?_synonyms[key],
        ],
    ].join(' ').toLowerCase();
    return terms.every(text.contains);
  }
}

/// The rows that [query] finds, under their headings. A combination that is
/// listed twice keeps the first; headings in [groupOrder] come first, the rest
/// by the alphabet, and so do the rows under each. Capitals and accents do not
/// count, and numbers go by their amount.
List<(String, List<ShortcutRow>)> shortcutSections(
  Iterable<({List<String> keys, String description, String? group})>
  shortcuts, {
  required bool apple,
  required String defaultGroup,
  required List<String> groupOrder,
  String query = '',
}) {
  final taken = <String>{};
  final rows = <(String, String), ShortcutRow>{};
  for (final shortcut in shortcuts) {
    final keys = orderKeys(shortcut.keys, apple: apple);
    final description = shortcut.description.trim();
    if (keys.isEmpty ||
        description.isEmpty ||
        !taken.add(keys.join('+').toLowerCase())) {
      continue;
    }
    final named = shortcut.group?.trim() ?? '';
    final group = named.isEmpty ? defaultGroup : named;
    rows
        .putIfAbsent((
          group,
          description,
        ), () => ShortcutRow(group, description))
        .combos
        .add(keys);
  }
  // "Ctrl+K" and "ctrl k" find the same.
  final terms = query
      .toLowerCase()
      .split(RegExp(r'[\s+]+'))
      .where((term) => term.isNotEmpty)
      .toList();
  final sections = <String, List<ShortcutRow>>{};
  for (final row in rows.values) {
    if (row._matches(terms, apple: apple)) {
      (sections[row.group] ??= []).add(row);
    }
  }
  int rank(String group) {
    final at = groupOrder.indexOf(group);
    return at < 0 ? groupOrder.length : at;
  }

  int byName(String a, String b) => NaturalText(a).compareTo(NaturalText(b));
  final groups = sections.keys.toList()
    ..sort((a, b) {
      final order = rank(a) - rank(b);
      return order != 0 ? order : byName(a, b);
    });
  return [
    for (final group in groups)
      (
        group,
        sections[group]!..sort((a, b) => byName(a.description, b.description)),
      ),
  ];
}
