import 'package:characters/characters.dart';

final _fence = RegExp(r'^ *(?:`{3,}|~{3,}).*$', multiLine: true);
final _link = RegExp(r'!?\[([^\]]*)\]\([^)]*\)');
final _lineMark = RegExp(r'^\s*(?:#{1,6}|>|[-*+]|\d+\.)\s+', multiLine: true);
final _mark = RegExp(r'\*\*|~~|`');
final _space = RegExp(r'\s+');

/// The start of a message in plain words, for a quote of one line: marks of
/// markdown and line breaks would only be noise there.
String quoteText(String content, {int max = 80}) {
  final words = content
      .replaceAll(_fence, ' ')
      .replaceAllMapped(_link, (match) => match[1]!)
      .replaceAll(_lineMark, '')
      .replaceAll(_mark, '')
      .replaceAll(_space, ' ')
      .trim();
  // By character, so that an emoji at the end is not cut in half.
  final characters = words.characters;
  return characters.length > max
      ? '${characters.take(max).toString().trimRight()}…'
      : words;
}
