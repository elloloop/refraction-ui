import 'emoji_dataset.g.dart';
import 'emoji_entry_lookup.dart';
import 'emoji_types.dart';

export 'emoji_renderers.dart';
export 'emoji_types.dart';

/// The library's complete, canonical emoji dataset.
///
/// Backed by the generated [kRefractionEmojiDataset] (see
/// `tool/generate_emoji_data.dart`) — the single source of truth that both
/// [RefractionEmojiPicker] and the composer's `refractionDefaultShortcodes()`
/// consume, so a picker selection and a `:shortcode:` always agree.
class EmojiData {
  const EmojiData._();

  /// Representative glyph per category (for tab affordances).
  static const Map<EmojiCategory, String> categoryIcons =
      EmojiCategoryMeta.icons;

  /// Human-readable category names.
  static const Map<EmojiCategory, String> categoryLabels =
      EmojiCategoryMeta.labels;

  /// All content categories in canonical order.
  static const List<EmojiCategory> categories = EmojiCategory.values;

  /// The flat dataset in canonical Unicode order.
  static const List<EmojiEntry> all = kRefractionEmojiDataset;

  static Map<EmojiCategory, List<EmojiEntry>>? _grouped;

  /// The dataset grouped by category (lazily computed once, then cached).
  static Map<EmojiCategory, List<EmojiEntry>> get data {
    final cached = _grouped;
    if (cached != null) return cached;
    final map = <EmojiCategory, List<EmojiEntry>>{
      for (final c in EmojiCategory.values) c: <EmojiEntry>[],
    };
    for (final entry in kRefractionEmojiDataset) {
      map[entry.category]!.add(entry);
    }
    return _grouped = {
      for (final e in map.entries) e.key: List.unmodifiable(e.value),
    };
  }

  /// Every emoji, flat.
  static List<EmojiEntry> getAllEmojis() => kRefractionEmojiDataset;

  /// Case-insensitive search over shortcode, name, keywords and aliases, the
  /// best match first and at most [limit] of them, ranked as the web picker
  /// ranks them. Equal matches stand in the order of their names. The colons of
  /// a `:shortcode:` are left out.
  static List<EmojiEntry> search(String rawQuery, {int limit = 50}) {
    final query = rawQuery
        .toLowerCase()
        .replaceAll(RegExp(r'^:|:$'), '')
        .trim();
    if (query.isEmpty) return const [];
    final scores = <String, (int, EmojiEntry)>{};
    for (final entry in kRefractionEmojiDataset) {
      final score = _score(entry, query);
      if (score != null) scores[entry.emoji] = (score, entry);
    }
    // An alias can find its emoji better than the emoji's own words do.
    for (final MapEntry(key: alias, value: emoji)
        in kRefractionEmojiAliases.entries) {
      if (!alias.contains(query)) continue;
      final score = alias == query
          ? 95
          : alias.startsWith(query)
          ? 60
          : 20;
      if (score <= (scores[emoji]?.$1 ?? -1)) continue;
      scores[emoji] = (score, emojiEntryForGrapheme(emoji));
    }
    int order(EmojiEntry entry) => kRefractionEmojiNameOrder[entry.emoji] ?? 0;
    final ranked = scores.values.toList()
      ..sort((a, b) {
        final byScore = b.$1.compareTo(a.$1);
        return byScore != 0 ? byScore : order(a.$2).compareTo(order(b.$2));
      });
    return [for (final (_, entry) in ranked.take(limit)) entry];
  }

  /// How well [entry] matches [query]; null where it does not.
  static int? _score(EmojiEntry entry, String query) {
    final code = entry.shortcode;
    final name = entry.name.toLowerCase();
    if (code == query) return 100;
    if (code.startsWith(query)) return 80;
    if (name.startsWith(query)) return 70;
    if (code.contains(query)) return 50;
    if (name.contains(query)) return 40;
    if (entry.keywords.any((k) => k.startsWith(query))) return 30;
    if (entry.keywords.any((k) => k.contains(query))) return 15;
    return null;
  }
}
