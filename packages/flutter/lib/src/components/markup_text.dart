import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../internal/code_text.dart';
import '../internal/filled_text.dart';
import '../internal/focus_ring.dart';
import '../internal/link_address.dart';
import '../internal/markup_parser.dart';
import '../internal/pressable.dart';
import '../internal/selectable_words.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

export '../internal/markup_parser.dart'
    show RefractionMarkupMode, RefractionMention;

/// The look of what stands out in a [RefractionMarkupText].
///
/// What a field leaves out comes from the theme's tokens, and each text style
/// goes on top of the one of the text around it.
///
/// ```dart
/// RefractionMarkupText(
///   message.text,
///   mode: RefractionMarkupMode.message,
///   mentions: message.mentions,
///   markStyle: const RefractionMarkupTextStyle(
///     mentionBackground: Color(0x00000000),
///     mentionStyle: TextStyle(fontWeight: FontWeight.w700),
///   ),
/// )
/// ```
class RefractionMarkupTextStyle
    extends RefractionComponentStyle<RefractionMarkupTextStyle> {
  /// The bold words.
  final TextStyle? strongStyle;

  /// The links.
  final TextStyle? linkStyle;

  /// A link under the pointer, on top of [linkStyle].
  final TextStyle? linkHoverStyle;

  /// The code.
  final TextStyle? codeStyle;

  /// The fill of code. It goes before a `backgroundColor` of [codeStyle].
  final Color? codeBackground;

  /// The corners of the fill of code.
  final BorderRadius? codeBorderRadius;

  /// How far the fill of code reaches past its letters. Beside them, plain
  /// words make that room, as on a web page; above and below it takes none.
  /// 0.375 of their size beside them and 0.125 above and below.
  final EdgeInsetsGeometry? codePadding;

  /// The words of a mention.
  final TextStyle? mentionStyle;

  /// The words of a mention under the pointer, when a press does something, on
  /// top of [mentionStyle].
  final TextStyle? mentionHoverStyle;

  /// The fill of a mention.
  final Color? mentionBackground;

  /// The fill of a mention under the pointer, when a press does something.
  final Color? mentionHoverBackground;

  /// The room beside the words of a mention, and how far its fill reaches above
  /// and below them, which takes no room. 0.25 and 0.0625 of their size.
  final EdgeInsetsGeometry? mentionPadding;

  /// The corners of a mention, and of the focus ring of a link.
  final BorderRadius? mentionBorderRadius;

  /// The focus ring of links and mentions.
  final Color? focusRingColor;

  /// The width of the focus ring.
  final double? focusRingWidth;

  /// Creates a style. Everything is optional.
  const RefractionMarkupTextStyle({
    this.strongStyle,
    this.linkStyle,
    this.linkHoverStyle,
    this.codeStyle,
    this.codeBackground,
    this.codeBorderRadius,
    this.codePadding,
    this.mentionStyle,
    this.mentionHoverStyle,
    this.mentionBackground,
    this.mentionHoverBackground,
    this.mentionPadding,
    this.mentionBorderRadius,
    Color? focusRingColor,
    double? focusRingWidth,
    @Deprecated('Use focusRingColor') Color? focusColor,
    @Deprecated('Use focusRingWidth') double? focusWidth,
  }) : focusRingColor = focusRingColor ?? focusColor,
       focusRingWidth = focusRingWidth ?? focusWidth;

  /// The old name of [focusRingColor].
  @Deprecated('Use focusRingColor')
  Color? get focusColor => focusRingColor;

  /// The old name of [focusRingWidth].
  @Deprecated('Use focusRingWidth')
  double? get focusWidth => focusRingWidth;

  @override
  RefractionMarkupTextStyle merge(RefractionMarkupTextStyle? other) {
    if (other == null) return this;
    return RefractionMarkupTextStyle(
      strongStyle: other.strongStyle?.merge(strongStyle) ?? strongStyle,
      linkStyle: other.linkStyle?.merge(linkStyle) ?? linkStyle,
      linkHoverStyle:
          other.linkHoverStyle?.merge(linkHoverStyle) ?? linkHoverStyle,
      codeStyle: other.codeStyle?.merge(codeStyle) ?? codeStyle,
      codeBackground:
          codeBackground ?? codeStyle?.backgroundColor ?? other.codeBackground,
      codeBorderRadius: codeBorderRadius ?? other.codeBorderRadius,
      codePadding: codePadding ?? other.codePadding,
      mentionStyle: other.mentionStyle?.merge(mentionStyle) ?? mentionStyle,
      mentionHoverStyle:
          other.mentionHoverStyle?.merge(mentionHoverStyle) ??
          mentionHoverStyle,
      mentionBackground: mentionBackground ?? other.mentionBackground,
      mentionHoverBackground:
          mentionHoverBackground ?? other.mentionHoverBackground,
      mentionPadding: mentionPadding ?? other.mentionPadding,
      mentionBorderRadius: mentionBorderRadius ?? other.mentionBorderRadius,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      focusRingWidth: focusRingWidth ?? other.focusRingWidth,
    );
  }
}

/// Text with a few marks in it: bold words, code, and widgets in the line; or,
/// for a chat message, links and mentions.
///
/// ```dart
/// RefractionMarkupText(
///   'Press {key}, then choose **Privacy & Security**.',
///   inline: {'key': RefractionKeycap(label: 'Esc')},
/// )
///
/// RefractionMarkupText(
///   message.text,
///   mode: RefractionMarkupMode.message,
///   mentions: message.mentions,
///   onLinkTap: open,
/// )
/// ```
///
/// A mark without its partner, such as one `**`, is shown as it was typed. In
/// [RefractionMarkupMode.markup] spaces and new lines are one space, as on a web
/// page; a message keeps its lines. Only http, https and mailto addresses become
/// links. A mention is always a place
/// that the app gives in [mentions]; "@name" in the text alone is plain text.
class RefractionMarkupText extends StatefulWidget {
  /// The text with its marks.
  final String text;

  /// Which marks count.
  final RefractionMarkupMode mode;

  /// The widget for each `{token}`. A token without one draws nothing, and is
  /// reported in a debug build.
  final Map<String, Widget> inline;

  /// The mentions in a message. One that is out of bounds, cuts a character in
  /// half or overlaps an earlier one is left out.
  final List<RefractionMention> mentions;

  /// What a press on a mention does. Without it a mention is only marked.
  final ValueChanged<RefractionMention>? onMentionTap;

  /// Opens a link. Without it a web page opens the address itself, and a phone
  /// or desktop app only marks it.
  final ValueChanged<Uri>? onLinkTap;

  /// The style of the text, on top of the one around it.
  final TextStyle? style;

  /// The style of the bold words, on top of their own.
  final TextStyle? strongStyle;

  /// The look of the bold words, links, code and mentions here. It comes before
  /// the theme's [RefractionMarkupTextStyle].
  final RefractionMarkupTextStyle? markStyle;

  /// How the text is aligned.
  final TextAlign? textAlign;

  /// The most lines to draw.
  final int? maxLines;

  /// What to do with text that does not fit.
  final TextOverflow? overflow;

  /// Creates text with marks.
  const RefractionMarkupText(
    this.text, {
    super.key,
    this.mode = RefractionMarkupMode.markup,
    this.inline = const {},
    this.mentions = const [],
    this.onMentionTap,
    this.onLinkTap,
    this.style,
    this.strongStyle,
    this.markStyle,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  @override
  State<RefractionMarkupText> createState() => _RefractionMarkupTextState();
}

class _RefractionMarkupTextState extends State<RefractionMarkupText> {
  late List<MarkupSegment> _segments = _parse();

  List<MarkupSegment> _parse() {
    final segments = parseMarkup(
      widget.text,
      mode: widget.mode,
      mentions: widget.mentions,
    );
    assert(() {
      for (final segment in segments) {
        if (segment is MarkupToken &&
            !widget.inline.containsKey(segment.name)) {
          debugPrint(
            'RefractionMarkupText: "{${segment.name}}" has no widget in '
            '`inline`, so nothing is drawn for it.',
          );
        }
      }
      return true;
    }());
    return segments;
  }

  @override
  void didUpdateWidget(RefractionMarkupText old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text ||
        old.mode != widget.mode ||
        !listEquals(old.mentions, widget.mentions)) {
      _segments = _parse();
    }
  }

  /// [child] in the line of the text, on its baseline.
  ///
  /// The line already makes it larger with the text of the device, so the text
  /// in it must not be made larger again.
  static WidgetSpan _inLine(
    Widget child, {
    PlaceholderAlignment alignment = PlaceholderAlignment.baseline,
  }) => WidgetSpan(
    alignment: alignment,
    baseline: TextBaseline.alphabetic,
    child: MediaQuery.withNoTextScaling(child: child),
  );

  InlineSpan _span(
    MarkupSegment segment,
    TextStyle around,
    RefractionMarkupTextStyle? look,
  ) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final strong = segment.strong
        ? const TextStyle(
            fontWeight: FontWeight.w600,
          ).merge(look?.strongStyle).merge(widget.strongStyle)
        : null;
    final style = around.merge(strong);
    final radius =
        look?.mentionBorderRadius ??
        _cornersFor(style.fontSize ?? kDefaultFontSize);
    BoxDecoration ring(bool focused) =>
        focusRing(
          shown: focused,
          color: look?.focusRingColor ?? colors.ring,
          width: look?.focusRingWidth ?? theme.focusRingWidth,
          borderRadius: radius,
          // Close by: there are words right beside it.
          gap: 1,
        ) ??
        const BoxDecoration();

    switch (segment) {
      case MarkupText(:final text):
        return TextSpan(
          text: widget.mode == RefractionMarkupMode.markup
              ? text.replaceAll(_spaces, ' ')
              : text,
          style: strong,
        );
      case MarkupToken(:final name):
        return _inLine(
          widget.inline[name] ?? const SizedBox.shrink(),
          alignment: PlaceholderAlignment.middle,
        );
      case MarkupCode(:final text):
        final size = style.fontSize;
        return TextSpan(
          text: text,
          style: codeText(theme, style)
              .copyWith(
                fontSize: size == null ? null : size * 0.875,
                color: colors.foreground,
              )
              .merge(look?.codeStyle)
              // Its fill is drawn behind the letters.
              .copyWith(backgroundColor: Colors.transparent),
        );
      case MarkupLink(:final text, :final uri):
        final tap = widget.onLinkTap;
        final browser = linkBrowser;
        final VoidCallback? open = tap != null
            ? () => tap(uri)
            : browser == null
            ? null
            : () => browser.follow(uri, newTab: uri.scheme != 'mailto');
        final link = style
            .copyWith(
              color: colors.primaryText,
              decoration: TextDecoration.underline,
              decorationThickness: 1,
            )
            .merge(look?.linkStyle);
        final faint = link.copyWith(
          decorationColor:
              link.decorationColor ??
              link.color?.withValues(alpha: link.color!.a * 0.4),
        );
        // Nothing here can open it: it is marked as a link all the same.
        if (open == null) return TextSpan(text: text, style: faint);
        return _inLine(
          Pressable(
            link: true,
            linkUrl: followable(uri),
            onPressed: open,
            builder: (context, hovered, focused) => DecoratedBox(
              decoration: ring(focused),
              position: DecorationPosition.foreground,
              child: Text(
                text,
                style: hovered
                    ? link
                          .copyWith(decorationThickness: 2)
                          .merge(look?.linkHoverStyle)
                    : faint,
              ),
            ),
          ),
        );
      case MarkupMention(:final text, :final mention):
        final fill = look?.mentionBackground ?? colors.accent;
        final fillHovered =
            look?.mentionHoverBackground ??
            Color.alphaBlend(
              colors.accentForeground.withValues(alpha: 0.1),
              fill,
            );
        final words = style
            .copyWith(
              color: colors.accentForeground,
              fontWeight: segment.strong ? null : FontWeight.w500,
            )
            .merge(look?.mentionStyle);
        final size = words.fontSize ?? kDefaultFontSize;
        final padding =
            look?.mentionPadding?.resolve(Directionality.of(context)) ??
            EdgeInsets.symmetric(
              horizontal: size * 0.25,
              vertical: size * 0.0625,
            );
        Widget chip({bool hovered = false, bool focused = false}) =>
            TweenAnimationBuilder<Color?>(
              duration: motionOf(context),
              curve: theme.motionCurve,
              tween: ColorTween(end: hovered ? fillHovered : fill),
              builder: (context, color, _) => DecoratedBox(
                decoration: ring(focused),
                position: DecorationPosition.foreground,
                child: Padding(
                  padding: padding.copyWith(top: 0, bottom: 0),
                  child: FilledText(
                    fills: [
                      (
                        start: 0,
                        end: text.length,
                        color: color!,
                        borderRadius: radius,
                        padding: padding,
                      ),
                    ],
                    child: Text(
                      text,
                      // A name keeps its "@" in front of it in a line that
                      // runs the other way.
                      textDirection: _directionOf(text),
                      style: hovered
                          ? words.merge(look?.mentionHoverStyle)
                          : words,
                    ),
                  ),
                ),
              ),
            );
        final onTap = widget.onMentionTap;
        return _inLine(
          onTap == null
              ? chip()
              : Pressable(
                  onPressed: () => onTap(mention),
                  builder: (context, hovered, focused) =>
                      chip(hovered: hovered, focused: focused),
                ),
        );
    }
  }

  /// What a web page takes for one space.
  static final _spaces = RegExp(r'[ \t\r\n\f]+');

  /// The direction of the first letter of [text].
  static TextDirection _directionOf(String text) {
    final letter = RegExp(r'\p{L}', unicode: true).firstMatch(text)?.group(0);
    return letter != null &&
            RegExp(
              r'[\u0590-\u08FF\uFB1D-\uFDFF\uFE70-\uFEFF]',
            ).hasMatch(letter)
        ? TextDirection.rtl
        : TextDirection.ltr;
  }

  /// The corners of something one line high: large ones would make it a pill.
  BorderRadius _cornersFor(double size) => BorderRadius.circular(
    math.min(context.refractionTheme.radiusMd, size * 0.375),
  );

  /// The fill behind [code], whose letters start at [start].
  TextFill _codeFill(
    TextSpan code,
    int start,
    RefractionMarkupTextStyle? look,
  ) {
    final size = MediaQuery.textScalerOf(
      context,
    ).scale(code.style?.fontSize ?? kDefaultFontSize);
    return (
      start: start,
      end: start + code.text!.length,
      color:
          look?.codeBackground ??
          look?.codeStyle?.backgroundColor ??
          // A tint, so that it also shows on a muted surface.
          context.refractionColors.foreground.withValues(alpha: 0.07),
      borderRadius: look?.codeBorderRadius ?? _cornersFor(size),
      padding:
          look?.codePadding?.resolve(Directionality.of(context)) ??
          EdgeInsets.symmetric(
            horizontal: size * 0.375,
            vertical: size * 0.125,
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final around = DefaultTextStyle.of(context).style.merge(widget.style);
    final look = RefractionComponentStyle.resolve(context, widget.markStyle);
    final spans = <InlineSpan>[];
    final fills = <TextFill>[];
    var length = 0;
    for (final segment in _segments) {
      final span = _span(segment, around, look);
      if (segment is MarkupCode) {
        fills.add(_codeFill(span as TextSpan, length, look));
      }
      spans.add(span);
      length += span.toPlainText().length;
    }
    // The room of each fill, in the plain words beside it.
    var code = 0;
    final before = <int, double>{};
    final after = <int, double>{};
    for (final (index, segment) in _segments.indexed) {
      if (segment is! MarkupCode) continue;
      final padding = fills[code++].padding;
      after[index - 1] = padding.left;
      before[index + 1] = padding.right;
    }
    for (final (index, segment) in _segments.indexed) {
      if (segment is! MarkupText) continue;
      if (before[index] == null && after[index] == null) continue;
      final span = spans[index] as TextSpan;
      spans[index] = TextSpan(
        children: textWithRoom(
          span.text!,
          style: span.style,
          spacing: span.style?.letterSpacing ?? around.letterSpacing ?? 0,
          before: before[index] ?? 0,
          after: after[index] ?? 0,
        ),
      );
    }
    return SelectableWords(
      child: FilledText(
        fills: fills,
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
