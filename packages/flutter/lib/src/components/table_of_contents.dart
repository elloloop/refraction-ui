import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../internal/focus_ring.dart';
import '../internal/pressable.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// A single heading item in the [RefractionTableOfContents].
class RefractionTocItem {
  /// Unique identifier for this heading.
  final String id;

  /// Display text for this heading.
  final String text;

  /// Heading level (e.g., 2 for h2, 3 for h3).
  /// Determines indentation in the table of contents.
  final int level;

  /// Creates a new TOC item.
  const RefractionTocItem({
    required this.id,
    required this.text,
    this.level = 2,
  });
}

/// The look of a [RefractionTableOfContents]. What a field leaves out comes from
/// the theme's tokens.
class RefractionTableOfContentsStyle
    extends RefractionComponentStyle<RefractionTableOfContentsStyle> {
  /// The entries.
  final Color? foreground;

  /// An entry under the pointer or in focus.
  final Color? hoverForeground;

  /// The section being read.
  final Color? currentForeground;

  /// The entries, on top of the theme's text.
  final TextStyle? textStyle;

  /// The section being read, on top of [textStyle].
  final TextStyle? currentTextStyle;

  /// The line along the entries.
  final Color? lineColor;

  /// The width of that line.
  final double? lineWidth;

  /// The bar beside the section being read.
  final Color? currentLineColor;

  /// The width of that bar.
  final double? currentLineWidth;

  /// The room around an entry, from the line on.
  final EdgeInsetsGeometry? padding;

  /// How far each deeper level moves in.
  final double? indent;

  /// The corners of the ring in an entry with the keyboard's focus.
  final BorderRadiusGeometry? borderRadius;

  /// The ring in an entry with the keyboard's focus.
  final Color? focusRingColor;

  /// The time an entry takes to change.
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionTableOfContentsStyle({
    this.foreground,
    this.hoverForeground,
    this.currentForeground,
    this.textStyle,
    this.currentTextStyle,
    this.lineColor,
    this.lineWidth,
    this.currentLineColor,
    this.currentLineWidth,
    this.padding,
    this.indent,
    this.borderRadius,
    this.focusRingColor,
    this.duration,
  });

  @override
  RefractionTableOfContentsStyle merge(RefractionTableOfContentsStyle? other) {
    if (other == null) return this;
    return RefractionTableOfContentsStyle(
      foreground: foreground ?? other.foreground,
      hoverForeground: hoverForeground ?? other.hoverForeground,
      currentForeground: currentForeground ?? other.currentForeground,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      currentTextStyle:
          other.currentTextStyle?.merge(currentTextStyle) ?? currentTextStyle,
      lineColor: lineColor ?? other.lineColor,
      lineWidth: lineWidth ?? other.lineWidth,
      currentLineColor: currentLineColor ?? other.currentLineColor,
      currentLineWidth: currentLineWidth ?? other.currentLineWidth,
      padding: padding ?? other.padding,
      indent: indent ?? other.indent,
      borderRadius: borderRadius ?? other.borderRadius,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      duration: duration ?? other.duration,
    );
  }
}

/// A table of contents: a line with an entry per heading beside it.
///
/// Takes a list of [RefractionTocItem]s and renders them as a vertical
/// list of links. Indentation is based on heading level. The piece of the line
/// beside the section being read takes another colour, so that the section is
/// told by more than the colour of its text.
///
/// ```dart
/// RefractionTableOfContents(
///   items: const [
///     RefractionTocItem(id: 'intro', text: 'Introduction'),
///     RefractionTocItem(id: 'setup', text: 'Setup', level: 3),
///   ],
///   activeId: _section,
///   onActiveIdChange: (id) {
///     setState(() => _section = id);
///     Scrollable.ensureVisible(_headings[id]!.currentContext!);
///   },
/// )
/// ```
class RefractionTableOfContents extends StatelessWidget {
  /// The list of heading items to display.
  final List<RefractionTocItem> items;

  /// The id of the entry to mark: the section being read.
  final String? activeId;

  /// Called with the id of an entry that is pressed: show its section, and make
  /// it the [activeId]. Without it the entries are disabled.
  final ValueChanged<String>? onActiveIdChange;

  /// What a screen reader calls the entries.
  final String semanticLabel;

  /// The look of this one table, before the theme's own table of contents
  /// style.
  final RefractionTableOfContentsStyle? style;

  /// Creates a table of contents.
  const RefractionTableOfContents({
    super.key,
    required this.items,
    this.activeId,
    this.onActiveIdChange,
    this.semanticLabel = 'Table of contents',
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final onActiveIdChange = this.onActiveIdChange;
    final entries = DecoratedBox(
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(
            color: style?.lineColor ?? theme.colors.border,
            width: style?.lineWidth ?? theme.lineWidth,
          ),
        ),
      ),
      // As wide as the longest entry, and every entry as wide as that: the
      // whole row is the link.
      child: IntrinsicWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final item in items)
              _TocEntry(
                item: item,
                isActive: activeId == item.id,
                style: style,
                onPressed: onActiveIdChange == null
                    ? null
                    : () => onActiveIdChange(item.id),
              ),
          ],
        ),
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.navigation,
      label: semanticLabel,
      child: entries,
    );
  }
}

class _TocEntry extends StatelessWidget {
  final RefractionTocItem item;
  final bool isActive;
  final RefractionTableOfContentsStyle? style;
  final VoidCallback? onPressed;

  const _TocEntry({
    required this.item,
    required this.isActive,
    required this.style,
    required this.onPressed,
  });

  /// How many steps the entry moves in: none for a first or second level
  /// heading, one for a third, two for all below.
  int get _depth => (item.level - 2).clamp(0, 2);

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final direction = Directionality.of(context);
    final motion = motionOf(context, style?.duration);
    final bar = style?.currentLineColor ?? colors.primary;
    final indent = _depth * (style?.indent ?? theme.spacingLg);

    var text = DefaultTextStyle.of(context).style
        .merge(theme.resolvedTypography.body)
        .copyWith(
          color: style?.foreground ?? colors.mutedForeground,
          // Closer than running text, for a name that takes two lines.
          height: 1.375,
        )
        .merge(style?.textStyle);
    if (isActive) {
      text = text
          .copyWith(
            color: style?.currentForeground ?? colors.foreground,
            fontWeight: FontWeight.w500,
          )
          .merge(style?.currentTextStyle);
    }

    return Pressable(
      link: true,
      onPressed: onPressed,
      builder: (context, hovered, focused) => Semantics(
        selected: isActive,
        child: AnimatedContainer(
          duration: motion,
          curve: theme.motionCurve,
          foregroundDecoration: BoxDecoration(
            border: BorderDirectional(
              start: BorderSide(
                color: isActive ? bar : bar.withValues(alpha: 0),
                width: style?.currentLineWidth ?? 2,
              ),
            ),
          ),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration:
                focusRing(
                  shown: focused,
                  color: style?.focusRingColor ?? colors.ring,
                  width: theme.focusRingWidth,
                  borderRadius:
                      (style?.borderRadius ??
                              BorderRadiusDirectional.horizontal(
                                end: Radius.circular(theme.radiusSm),
                              ))
                          .resolve(direction),
                  gap: -theme.focusRingWidth,
                ) ??
                const BoxDecoration(),
            child: Padding(
              padding:
                  style?.padding ??
                  EdgeInsetsDirectional.fromSTEB(
                    theme.spacingMd,
                    theme.spacingXs,
                    theme.spacingXs,
                    theme.spacingXs,
                  ),
              child: Padding(
                padding: EdgeInsetsDirectional.only(start: indent)
                    .resolve(direction),
                child: AnimatedDefaultTextStyle(
                  duration: motion,
                  curve: theme.motionCurve,
                  style: isActive || !(hovered || focused)
                      ? text
                      : text.copyWith(
                          color: style?.hoverForeground ?? colors.foreground,
                        ),
                  child: Text(item.text),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
