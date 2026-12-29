import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../internal/filled_text.dart';
import '../internal/highlight_matcher.dart';
import '../internal/selectable_words.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of the marks of a [RefractionHighlightText].
///
/// What it leaves out comes from the theme's tokens. Give it to one text as its
/// [RefractionHighlightText.look], or to a theme for all of them:
///
/// ```dart
/// RefractionThemeData.light().copyWith(
///   componentStyles: const [
///     RefractionHighlightTextStyle(
///       background: Color(0x33F59E0B),
///       borderRadius: BorderRadius.all(Radius.circular(4)),
///     ),
///   ],
/// )
/// ```
class RefractionHighlightTextStyle
    extends RefractionComponentStyle<RefractionHighlightTextStyle> {
  /// The fill of a mark. It goes before a `backgroundColor` of [markStyle].
  final Color? background;

  /// The letters of a mark.
  final TextStyle? markStyle;

  /// The corners of a mark. Those of the theme, and 0.1875 of the size of the
  /// letters at most.
  final BorderRadius? borderRadius;

  /// How far the fill reaches past the letters. It takes no room. One pixel at
  /// the sides; above and below, half a pixel more.
  final double? spread;

  /// Creates a style. Everything is optional.
  const RefractionHighlightTextStyle({
    this.background,
    this.markStyle,
    this.borderRadius,
    this.spread,
  });

  @override
  RefractionHighlightTextStyle merge(RefractionHighlightTextStyle? other) {
    if (other == null) return this;
    return RefractionHighlightTextStyle(
      background: background ?? markStyle?.backgroundColor ?? other.background,
      markStyle: other.markStyle?.merge(markStyle) ?? markStyle,
      borderRadius: borderRadius ?? other.borderRadius,
      spread: spread ?? other.spread,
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
/// // One phrase.
/// RefractionHighlightText('Crème brûlée recipe', query: 'creme brulee')
///
/// // Each word on its own.
/// RefractionHighlightText(
///   'Crème brûlée recipe',
///   terms: RefractionHighlightText.splitQuery('creme recipe'),
/// )
/// ```
class RefractionHighlightText extends StatefulWidget {
  /// The whole text.
  final String text;

  /// What to mark: one phrase, such as what a person typed.
  final String? query;

  /// What to mark when it is more than one phrase. Each is found on its own.
  /// See [splitQuery].
  final List<String> terms;

  /// Spans of [text] to mark besides the [query] and the [terms], such as those
  /// a search service returned. One that reaches past the text is cut to it. A
  /// [TextRange] takes no offset below -1.
  final List<TextRange> ranges;

  /// Whether "a" and "A" differ.
  final bool caseSensitive;

  /// Whether "e" and "é" differ.
  final bool diacriticSensitive;

  /// Whether a term must be a whole word: "cat" is then not in "concat".
  final bool wholeWord;

  /// The style of the text, on top of the one around it.
  final TextStyle? style;

  /// The style of the marks, on top of their own and of that in [look].
  final TextStyle? markStyle;

  /// The look of the marks here. What it leaves out comes from the
  /// [RefractionHighlightTextStyle] of the theme, and then from its tokens.
  final RefractionHighlightTextStyle? look;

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
    this.query,
    this.terms = const [],
    this.ranges = const [],
    this.caseSensitive = false,
    this.diacriticSensitive = false,
    this.wholeWord = false,
    this.style,
    this.markStyle,
    this.look,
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
        terms: [?widget.query, ...widget.terms],
        ranges: [
          for (final range in widget.ranges)
            (start: range.start, end: range.end),
        ],
      );

  @override
  void didUpdateWidget(RefractionHighlightText old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text ||
        old.query != widget.query ||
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
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final look = RefractionComponentStyle.resolve(context, widget.look);
    final markStyle =
        TextStyle(
              backgroundColor: colors.warning,
              color: colors.warningForeground,
              fontWeight: FontWeight.w600,
            )
            .merge(look?.markStyle)
            .copyWith(backgroundColor: look?.background)
            .merge(widget.markStyle);
    final fill = markStyle.backgroundColor;
    final size = MediaQuery.textScalerOf(context).scale(
      markStyle.fontSize ??
          DefaultTextStyle.of(context).style.merge(widget.style).fontSize ??
          kDefaultFontSize,
    );
    final borderRadius =
        look?.borderRadius ??
        BorderRadius.circular(math.min(theme.radiusMd, size * 0.1875));

    final text = widget.text;
    var end = 0;
    final spans = <TextSpan>[];
    for (final mark in _marks) {
      spans
        ..add(TextSpan(text: text.substring(end, mark.start)))
        ..add(
          TextSpan(
            text: text.substring(mark.start, mark.end),
            style: fill == null
                ? markStyle
                : markStyle.copyWith(backgroundColor: Colors.transparent),
          ),
        );
      end = mark.end;
    }
    spans.add(TextSpan(text: text.substring(end)));

    return SelectableWords(
      child: FilledText(
        fills: [
          if (fill != null)
            for (final mark in _marks)
              (
                start: mark.start,
                end: mark.end,
                color: fill,
                borderRadius: borderRadius,
                padding: EdgeInsets.symmetric(
                  horizontal: look?.spread ?? 1,
                  // A web page's fill is as high as its font, which is a pixel
                  // more than the box of the letters here.
                  vertical: (look?.spread ?? 1) + 0.5,
                ),
              ),
        ],
        child: Text.rich(
          TextSpan(children: spans),
          style: widget.style,
          textAlign: widget.textAlign,
          maxLines: widget.maxLines,
          overflow: widget.overflow,
        ),
      ),
    );
  }
}
