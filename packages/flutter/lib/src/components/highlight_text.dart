import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../internal/highlight_matcher.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// How a theme draws the marks of every [RefractionHighlightText].
///
/// What it leaves out comes from the theme's tokens. A single text changes its
/// marks with [RefractionHighlightText.markStyle].
///
/// ```dart
/// RefractionThemeData.light().copyWith(
///   componentStyles: const [
///     RefractionHighlightTextStyle(
///       markStyle: TextStyle(backgroundColor: Color(0x33F59E0B)),
///     ),
///   ],
/// )
/// ```
class RefractionHighlightTextStyle
    extends RefractionComponentStyle<RefractionHighlightTextStyle> {
  /// The marks: their fill is `backgroundColor`.
  final TextStyle? markStyle;

  /// Creates a style. Everything is optional.
  const RefractionHighlightTextStyle({this.markStyle});

  @override
  RefractionHighlightTextStyle merge(RefractionHighlightTextStyle? other) {
    if (other == null) return this;
    return RefractionHighlightTextStyle(
      markStyle: other.markStyle?.merge(markStyle) ?? markStyle,
    );
  }
}

/// Text with the parts that match a search marked.
///
/// Marks are a colour and a heavier weight, so they do not depend on colour
/// alone. By default "creme" finds "Crème": letter case and accents do not
/// count. The text itself never changes, and a mark never cuts a character,
/// such as an emoji, in half.
///
/// ```dart
/// RefractionHighlightText(
///   'Crème brûlée recipe',
///   terms: RefractionHighlightText.splitQuery('creme recipe'),
/// )
/// ```
class RefractionHighlightText extends StatefulWidget {
  /// The whole text.
  final String text;

  /// What to mark. Each term is found on its own; a term with a space in it is
  /// a phrase. See [splitQuery].
  final List<String> terms;

  /// Spans of [text] to mark besides the [terms], such as those a search
  /// service returned.
  final List<TextRange> ranges;

  /// Whether "a" and "A" differ.
  final bool caseSensitive;

  /// Whether "e" and "é" differ.
  final bool diacriticSensitive;

  /// Whether a term must be a whole word: "cat" is then not in "concat".
  final bool wholeWord;

  /// The style of the text, on top of the one around it.
  final TextStyle? style;

  /// The style of the marks, on top of the theme's
  /// [RefractionHighlightTextStyle] and of their own.
  final TextStyle? markStyle;

  /// How the text is aligned.
  final TextAlign? textAlign;

  /// The most lines to draw.
  final int? maxLines;

  /// What to do with text that does not fit.
  final TextOverflow? overflow;

  /// Creates text with the parts that match marked.
  const RefractionHighlightText(
    this.text, {
    super.key,
    this.terms = const [],
    this.ranges = const [],
    this.caseSensitive = false,
    this.diacriticSensitive = false,
    this.wholeWord = false,
    this.style,
    this.markStyle,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  /// The words of what a person typed in a search box.
  static List<String> splitQuery(String input) => [
    for (final word in input.split(RegExp(r'\s+')))
      if (word.isNotEmpty) word,
  ];

  @override
  State<RefractionHighlightText> createState() =>
      _RefractionHighlightTextState();
}

class _RefractionHighlightTextState extends State<RefractionHighlightText> {
  late List<MatchSpan> _marks = _find();

  List<MatchSpan> _find() =>
      HighlightMatcher(
        caseSensitive: widget.caseSensitive,
        diacriticSensitive: widget.diacriticSensitive,
        wholeWord: widget.wholeWord,
      ).find(
        widget.text,
        terms: widget.terms,
        ranges: [
          for (final range in widget.ranges)
            (start: range.start, end: range.end),
        ],
      );

  @override
  void didUpdateWidget(RefractionHighlightText old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text ||
        !listEquals(old.terms, widget.terms) ||
        !listEquals(old.ranges, widget.ranges) ||
        old.caseSensitive != widget.caseSensitive ||
        old.diacriticSensitive != widget.diacriticSensitive ||
        old.wholeWord != widget.wholeWord) {
      _marks = _find();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.refractionColors;
    final themed =
        RefractionComponentStyle.resolve<RefractionHighlightTextStyle>(
          context,
          null,
        );
    final markStyle = TextStyle(
      backgroundColor: colors.warning,
      color: colors.warningForeground,
      fontWeight: FontWeight.w600,
    ).merge(themed?.markStyle).merge(widget.markStyle);

    final text = widget.text;
    var end = 0;
    final spans = <TextSpan>[];
    for (final mark in _marks) {
      spans
        ..add(TextSpan(text: text.substring(end, mark.start)))
        ..add(
          TextSpan(
            text: text.substring(mark.start, mark.end),
            style: markStyle,
          ),
        );
      end = mark.end;
    }
    spans.add(TextSpan(text: text.substring(end)));

    return Text.rich(
      TextSpan(children: spans),
      style: widget.style,
      textAlign: widget.textAlign,
      maxLines: widget.maxLines,
      overflow: widget.overflow,
    );
  }
}
