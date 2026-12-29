// Generates `lib/src/data/emoji_dataset.g.dart` from the dataset and aliases of
// the web picker (`packages/emoji-picker/src`), so that both offer the same
// emoji under the same names, with the further aliases and the Unicode versions
// of `tool/emoji_source.json` (the gemoji dataset). Run offline whenever one of
// them changes, then format what it wrote:
//
//   dart run tool/generate_emoji_data.dart
//   dart format lib/src/data/emoji_dataset.g.dart lib/src/data/twemoji_index.g.dart
//
// The app NEVER fetches emoji data at runtime — this tool bakes the full set
// into a committed `.dart` file that is the single source of truth for both
// `RefractionEmojiPicker` and the composer's `refractionDefaultShortcodes()`.
//
// This script uses only `dart:io`/`dart:convert` (no pub deps) so it runs
// with a bare `dart run`.
import 'dart:convert';
import 'dart:io';

/// The `EmojiCategory` member names, in the order the web dataset counts them.
const List<String> _categories = [
  'smileys',
  'people',
  'nature',
  'food',
  'travel',
  'activities',
  'objects',
  'symbols',
  'flags',
];

/// Escapes a string for a single-quoted Dart literal.
String _lit(String value) {
  final escaped = value
      .replaceAll(r'\', r'\\')
      .replaceAll(r'$', r'\$')
      .replaceAll("'", r"\'")
      .replaceAll('\n', r'\n')
      .replaceAll('\r', r'\r');
  return "'$escaped'";
}

String _listLit(List<String> values) {
  if (values.isEmpty) return 'const []';
  return '[${values.map(_lit).join(', ')}]';
}

/// The punctuation of the names, in the order a reader's sorting gives it: it
/// comes before the digits, and those before the letters.
const String _punctuation = ' -,:!.’“”()*&#';

/// The accented letters of the names, sorted as their plain letters.
const Map<String, String> _plainLetters = {
  'ã': 'a',
  'å': 'a',
  'ç': 'c',
  'é': 'e',
  'í': 'i',
  'ñ': 'n',
  'ô': 'o',
  'ü': 'u',
};

/// What a name is sorted by. A character without a known place stops the run,
/// rather than sorting the name somewhere else than the web does.
List<int> _sortKey(String name) => [
  for (final rune in name.toLowerCase().runes)
    _weight(String.fromCharCode(rune), name),
];

int _weight(String character, String name) {
  final punctuation = _punctuation.indexOf(character);
  if (punctuation >= 0) return punctuation;
  final plain = _plainLetters[character] ?? character;
  final code = plain.codeUnitAt(0);
  final digit = code >= 0x30 && code <= 0x39;
  final letter = code >= 0x61 && code <= 0x7a;
  if (plain.length == 1 && (digit || letter)) return _punctuation.length + code;
  throw StateError('No sorting place for "$character" in "$name"');
}

int _byName(String a, String b) {
  final first = _sortKey(a);
  final second = _sortKey(b);
  for (var i = 0; i < first.length && i < second.length; i++) {
    if (first[i] != second[i]) return first[i].compareTo(second[i]);
  }
  final byLength = first.length.compareTo(second.length);
  return byLength != 0 ? byLength : a.compareTo(b);
}

/// The text of [source] between [start] and the next [end].
String _between(String source, String start, String end) {
  final from = source.indexOf(start);
  final to = from < 0 ? -1 : source.indexOf(end, from + start.length);
  if (to < 0) throw StateError('"$start" is not in the web source');
  return source.substring(from + start.length, to);
}

/// An emoji without the mark that asks for its picture form.
String _bare(String emoji) => emoji.replaceAll('\uFE0F', '');

void main() {
  final scriptDir = File(Platform.script.toFilePath()).parent;
  final packageDir = scriptDir.parent;
  final webDir = '${packageDir.parent.path}/emoji-picker/src';
  final sourceFile = File('${scriptDir.path}/emoji_source.json');
  final outFile = File('${packageDir.path}/lib/src/data/emoji_dataset.g.dart');

  // Each is [emoji, name, category, shortcode, keywords].
  final tuples = File('$webDir/emoji-dataset.generated.ts')
      .readAsStringSync()
      .split('export const EMOJI_TUPLES')[1]
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.startsWith('["'))
      .map(
        (line) =>
            jsonDecode(line.replaceFirst(RegExp(r',$'), '')) as List<dynamic>,
      )
      .toList();

  final block = _between(
    File('$webDir/emoji-data.ts').readAsStringSync(),
    'export const SHORTCODE_ALIASES: Record<string, string> = {',
    '\n}',
  );
  final aliasLine = RegExp(
    r"^\s*'?(\w+)'?: '((?:\\u\{[0-9A-Fa-f]+\})+)',",
    multiLine: true,
  );
  final escape = RegExp(r'\\u\{([0-9A-Fa-f]+)\}');
  final aliases = <String, String>{
    for (final match in aliasLine.allMatches(block))
      match[1]!: match[2]!.replaceAllMapped(
        escape,
        (code) => String.fromCharCode(int.parse(code[1]!, radix: 16)),
      ),
  };

  final gemoji = <String, Map<String, dynamic>>{
    for (final item
        in (jsonDecode(sourceFile.readAsStringSync()) as List<dynamic>)
            .cast<Map<String, dynamic>>())
      _bare(item['emoji'] as String): item,
  };

  // Which emoji a short name of the web stands for: an alias of gemoji does not
  // take it from that one.
  final claimed = <String, String>{
    for (final tuple in tuples) tuple[3] as String: tuple[0] as String,
    ...aliases,
  };

  final buffer = StringBuffer();
  buffer.writeln('// GENERATED CODE - DO NOT MODIFY BY HAND.');
  buffer.writeln('//');
  buffer.writeln('// Source: the dataset and aliases of the web picker');
  buffer.writeln(
    '// (packages/emoji-picker/src/emoji-dataset.generated.ts and emoji-data.ts),',
  );
  buffer.writeln('// with the further aliases of tool/emoji_source.json.');
  buffer.writeln('// ignore_for_file: lines_longer_than_80_chars');
  buffer.writeln();
  buffer.writeln("import 'emoji_types.dart';");
  buffer.writeln();
  buffer.writeln('/// The complete emoji dataset, in canonical Unicode order.');
  buffer.writeln('///');
  buffer.writeln(
    '/// The single source of truth consumed by [EmojiData] and the composer',
  );
  buffer.writeln('/// shortcode resolver. Do not hand-edit.');
  buffer.writeln('const List<EmojiEntry> kRefractionEmojiDataset = [');

  final seenShortcodes = <String>{};
  for (final tuple in tuples) {
    final emoji = tuple[0] as String;
    final keywords = tuple[4] as String;
    final further = gemoji[_bare(emoji)];
    final shortcodes = <String>{
      tuple[3] as String,
      for (final MapEntry(:key, :value) in aliases.entries)
        if (value == emoji) key,
      for (final alias
          in (further?['aliases'] as List<dynamic>? ?? const []).cast<String>())
        if (!claimed.containsKey(alias) || claimed[alias] == emoji) alias,
    };
    seenShortcodes.addAll(shortcodes);
    final unicodeVersion = further?['unicode_version'] as String?;

    buffer.writeln('  EmojiEntry(');
    buffer.writeln('    emoji: ${_lit(emoji)},');
    buffer.writeln('    name: ${_lit(tuple[1] as String)},');
    buffer.writeln(
      '    category: EmojiCategory.${_categories[tuple[2] as int]},',
    );
    if (keywords.isNotEmpty) {
      buffer.writeln('    keywords: ${_listLit(keywords.split(' '))},');
    }
    buffer.writeln('    shortcodes: ${_listLit(shortcodes.toList())},');
    if (unicodeVersion != null && unicodeVersion.isNotEmpty) {
      buffer.writeln('    unicodeVersion: ${_lit(unicodeVersion)},');
    }
    buffer.writeln('  ),');
  }
  buffer.writeln('];');

  buffer.writeln();
  buffer.writeln(
    '/// The short names that people type, which the names of the emoji do not give.',
  );
  buffer.writeln('const Map<String, String> kRefractionEmojiAliases = {');
  for (final MapEntry(:key, :value) in aliases.entries) {
    buffer.writeln('  ${_lit(key)}: ${_lit(value)},');
  }
  buffer.writeln('};');

  final names = [...tuples]
    ..sort((a, b) => _byName(a[1] as String, b[1] as String));
  buffer.writeln();
  buffer.writeln(
    '/// The place of each emoji when all of them are in the order of their names, as',
  );
  buffer.writeln('/// a reader sorts them. A search breaks its ties with it.');
  buffer.writeln('const Map<String, int> kRefractionEmojiNameOrder = {');
  for (var i = 0; i < names.length; i++) {
    buffer.writeln('  ${_lit(names[i][0] as String)}: $i,');
  }
  buffer.writeln('};');

  outFile.writeAsStringSync(buffer.toString());
  stdout.writeln('Wrote ${outFile.path}');
  stdout.writeln('  entries: ${tuples.length}');
  stdout.writeln('  unique shortcodes: ${seenShortcodes.length}');

  _writeTwemojiIndex(packageDir);
}

/// Emits `twemoji_index.g.dart`, a const set of the twemoji codepoint slugs
/// actually bundled under `assets/twemoji/` — so the renderer can decide
/// SVG-vs-native without a per-glyph asset-load try/catch.
void _writeTwemojiIndex(Directory packageDir) {
  final assetsDir = Directory('${packageDir.path}/assets/twemoji');
  final outFile = File('${packageDir.path}/lib/src/data/twemoji_index.g.dart');
  final slugs = <String>[];
  if (assetsDir.existsSync()) {
    for (final entity in assetsDir.listSync()) {
      if (entity is File && entity.path.endsWith('.svg')) {
        slugs.add(entity.uri.pathSegments.last.replaceAll('.svg', ''));
      }
    }
  }
  slugs.sort();

  final buffer = StringBuffer();
  buffer.writeln('// GENERATED CODE - DO NOT MODIFY BY HAND.');
  buffer.writeln('//');
  buffer.writeln('// Regenerate with: dart run tool/generate_emoji_data.dart');
  buffer.writeln('// Source: the SVG files under assets/twemoji/.');
  buffer.writeln('// ignore_for_file: lines_longer_than_80_chars');
  buffer.writeln();
  buffer.writeln('/// Twemoji codepoint slugs bundled under assets/twemoji/.');
  buffer.writeln('const Set<String> kTwemojiAvailable = {');
  for (final slug in slugs) {
    buffer.writeln("  '$slug',");
  }
  buffer.writeln('};');
  outFile.writeAsStringSync(buffer.toString());
  stdout.writeln('Wrote ${outFile.path}');
  stdout.writeln('  bundled twemoji svgs: ${slugs.length}');
}
