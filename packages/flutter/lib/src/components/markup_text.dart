import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../internal/markup_parser.dart';
import '../internal/pressable.dart';
import '../theme/refraction_theme.dart';

export '../internal/markup_parser.dart'
    show RefractionMarkupMode, RefractionMention;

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
/// A mark without its partner, such as one `**`, is shown as it was typed. Only
/// http, https and mailto addresses become links. A mention is always a place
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

  /// Opens a link. Without it an address is plain text.
  final ValueChanged<Uri>? onLinkTap;

  /// The style of the text, on top of the one around it.
  final TextStyle? style;

  /// The style of the bold words, on top of their own.
  final TextStyle? strongStyle;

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

  InlineSpan _span(MarkupSegment segment, TextStyle around) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final strong = segment.strong
        ? const TextStyle(fontWeight: FontWeight.w600).merge(widget.strongStyle)
        : null;
    final style = around.merge(strong);

    switch (segment) {
      case MarkupText(:final text):
        return TextSpan(text: text, style: strong);
      case MarkupToken(:final name):
        return _inLine(
          widget.inline[name] ?? const SizedBox.shrink(),
          alignment: PlaceholderAlignment.middle,
        );
      case MarkupCode(:final text):
        final size = style.fontSize;
        return TextSpan(
          text: text,
          style: style.copyWith(
            fontFamily: theme.resolvedTypography.fontMono,
            fontSize: size == null ? null : size * 0.875,
            color: colors.foreground,
            backgroundColor: colors.muted,
          ),
        );
      case MarkupLink(:final text, :final uri):
        final open = widget.onLinkTap;
        if (open == null) return TextSpan(text: text, style: strong);
        return _inLine(
          Pressable(
            link: true,
            onPressed: () => open(uri),
            builder: (context, hovered, focused) => DecoratedBox(
              decoration: _focusRing(focused, colors.ring),
              position: DecorationPosition.foreground,
              child: Text(
                text,
                style: style.copyWith(
                  color: colors.primary,
                  decoration: TextDecoration.underline,
                  decorationColor: colors.primary,
                  decorationThickness: hovered ? 2 : 1,
                ),
              ),
            ),
          ),
        );
      case MarkupMention(:final text, :final mention):
        Widget chip({bool hovered = false, bool focused = false}) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: hovered ? colors.primary : colors.accent,
            borderRadius: BorderRadius.circular(4),
          ),
          foregroundDecoration: _focusRing(focused, colors.ring),
          child: Text(
            text,
            style: style.copyWith(
              color: hovered
                  ? colors.primaryForeground
                  : colors.accentForeground,
              fontWeight: segment.strong ? null : FontWeight.w500,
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

  static BoxDecoration _focusRing(bool focused, Color color) => BoxDecoration(
    borderRadius: BorderRadius.circular(4),
    border: focused ? Border.all(color: color, width: 2) : null,
  );

  @override
  Widget build(BuildContext context) {
    final around = DefaultTextStyle.of(context).style.merge(widget.style);
    return Text.rich(
      TextSpan(
        children: [for (final segment in _segments) _span(segment, around)],
      ),
      style: widget.style,
      textAlign: widget.textAlign,
      maxLines: widget.maxLines,
      overflow: widget.overflow,
    );
  }
}
