import 'dart:math' as math;

import 'package:characters/characters.dart';

import 'canonical_decompositions.g.dart';

/// A span of UTF-16 code units, without its end.
typedef MatchSpan = ({int start, int end});

final RegExp _mark = RegExp(r'\p{M}', unicode: true);
final RegExp _marks = RegExp(r'\p{M}+', unicode: true);
final RegExp _wordCharacter = RegExp(r'[\p{L}\p{N}\p{M}\p{Pc}]', unicode: true);

/// Splits a Hangul syllable into its letters, as Unicode defines it.
String? _splitHangul(int codePoint) {
  const first = 0xac00, last = 0xd7a3;
  const leads = 0x1100, vowels = 0x1161, tails = 0x11a7;
  const vowelCount = 21, tailCount = 28;
  if (codePoint < first || codePoint > last) return null;
  final index = codePoint - first;
  final tail = index % tailCount;
  return String.fromCharCodes([
    leads + index ~/ (vowelCount * tailCount),
    vowels + index % (vowelCount * tailCount) ~/ tailCount,
    if (tail > 0) tails + tail,
  ]);
}

/// Finds where terms occur in a text.
///
/// Matching runs on a folded copy: letters are split from their marks, made
/// lower case, and the marks are dropped. Folding changes lengths, so the copy
/// remembers which character of the text each of its units came from.
class HighlightMatcher {
  final bool caseSensitive;
  final bool diacriticSensitive;
  final bool wholeWord;

  const HighlightMatcher({
    this.caseSensitive = false,
    this.diacriticSensitive = false,
    this.wholeWord = false,
  });

  /// The spans of [text] that hold one of [terms] or are in [ranges]: in
  /// order, apart from each other, and never cutting a character in half.
  List<MatchSpan> find(
    String text, {
    Iterable<String> terms = const [],
    Iterable<MatchSpan> ranges = const [],
  }) {
    if (text.isEmpty) return const [];
    final edges = [0];
    for (final character in text.characters) {
      edges.add(edges.last + character.length);
    }
    MatchSpan whole(MatchSpan span) => (
      start: edges.lastWhere((edge) => edge <= span.start),
      end: edges.firstWhere((edge) => edge >= span.end),
    );

    final found = <MatchSpan>[
      for (final range in ranges)
        if (math.max(0, range.start) < math.min(text.length, range.end))
          whole((
            start: math.max(0, range.start),
            end: math.min(text.length, range.end),
          )),
    ];

    final folded = _fold(text);
    for (final term in terms) {
      final needle = _fold(term.trim()).value;
      if (needle.isEmpty) continue;
      for (
        var at = folded.value.indexOf(needle);
        at != -1;
        at = folded.value.indexOf(needle, at + 1)
      ) {
        final after = at + needle.length;
        // Where marks count, "e" is not the start of "é".
        if (diacriticSensitive &&
            _mark.matchAsPrefix(folded.value, after) != null) {
          continue;
        }
        final span = whole((
          start: folded.origins[at].start,
          end: folded.origins[after - 1].end,
        ));
        if (wholeWord && !_isWholeWord(text, span)) continue;
        found.add(span);
      }
    }
    return _merge(found);
  }

  ({String value, List<MatchSpan> origins}) _fold(String text) {
    final value = StringBuffer();
    final origins = <MatchSpan>[];
    var offset = 0;
    for (final codePoint in text.runes) {
      final character = String.fromCharCode(codePoint);
      var folded =
          canonicalDecompositions[codePoint] ??
          _splitHangul(codePoint) ??
          character;
      if (!caseSensitive) folded = folded.toLowerCase();
      if (!diacriticSensitive) folded = folded.replaceAll(_marks, '');
      final origin = (start: offset, end: offset + character.length);
      value.write(folded);
      origins.addAll(Iterable.generate(folded.length, (_) => origin));
      offset = origin.end;
    }
    return (value: value.toString(), origins: origins);
  }

  static bool _isWholeWord(String text, MatchSpan span) {
    final before = text.substring(0, span.start).runes;
    final after = text.substring(span.end).runes;
    bool isWord(int codePoint) =>
        _wordCharacter.hasMatch(String.fromCharCode(codePoint));
    return !(before.isNotEmpty && isWord(before.last)) &&
        !(after.isNotEmpty && isWord(after.first));
  }

  /// Joins spans that touch, so that they are read and drawn as one.
  static List<MatchSpan> _merge(List<MatchSpan> spans) {
    spans.sort((a, b) => a.start.compareTo(b.start));
    final merged = <MatchSpan>[];
    for (final span in spans) {
      if (merged.isNotEmpty && span.start <= merged.last.end) {
        final last = merged.removeLast();
        merged.add((start: last.start, end: math.max(last.end, span.end)));
      } else {
        merged.add(span);
      }
    }
    return merged;
  }
}
