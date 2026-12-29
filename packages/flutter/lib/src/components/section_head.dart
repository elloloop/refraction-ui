import 'package:flutter/widgets.dart';

import '../internal/overlay_surface.dart';
import '../internal/shell_look.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// Horizontal alignment of the [RefractionSectionHead] cluster.
enum RefractionSectionHeadAlign {
  /// Center aligned with auto margins and constrained max width.
  center,

  /// Flush with the start of the line: the left, or the right in a language
  /// that is read from there.
  left,
}

/// The look of a [RefractionSectionHead]. What a field leaves out comes from the
/// theme's tokens.
class RefractionSectionHeadStyle
    extends RefractionComponentStyle<RefractionSectionHeadStyle> {
  /// The widest that a centred cluster gets.
  final double? maxWidth;

  /// The line above the title, on top of the theme's text.
  final TextStyle? kickerStyle;

  /// The title, on top of the theme's text.
  final TextStyle? titleStyle;

  /// The title in a window at least 640 wide, on top of [titleStyle].
  final TextStyle? wideTitleStyle;

  /// The paragraph below the title, on top of the theme's text.
  final TextStyle? ledeStyle;

  /// The room between kicker and title.
  final double? kickerGap;

  /// The room between title and lede.
  final double? ledeGap;

  /// Creates a style. Everything is optional.
  const RefractionSectionHeadStyle({
    this.maxWidth,
    this.kickerStyle,
    this.titleStyle,
    this.wideTitleStyle,
    this.ledeStyle,
    this.kickerGap,
    this.ledeGap,
  });

  @override
  RefractionSectionHeadStyle merge(RefractionSectionHeadStyle? other) {
    if (other == null) return this;
    return RefractionSectionHeadStyle(
      maxWidth: maxWidth ?? other.maxWidth,
      kickerStyle: other.kickerStyle?.merge(kickerStyle) ?? kickerStyle,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      wideTitleStyle:
          other.wideTitleStyle?.merge(wideTitleStyle) ?? wideTitleStyle,
      ledeStyle: other.ledeStyle?.merge(ledeStyle) ?? ledeStyle,
      kickerGap: kickerGap ?? other.kickerGap,
      ledeGap: ledeGap ?? other.ledeGap,
    );
  }
}

/// RefractionSectionHead — marketing section heading cluster.
///
/// Renders an optional small-caps kicker above a title with an optional
/// lede paragraph below. Alignment is controlled via the [align] parameter.
///
/// Mirrors the react-section-head / astro-section-head equivalents.
class RefractionSectionHead extends StatelessWidget {
  /// A few words above the title. A [Text] is shown in capitals.
  final Widget? kicker;

  /// Primary heading content.
  final Widget title;

  /// Optional lede paragraph rendered below the title.
  final Widget? lede;

  /// Horizontal alignment of the cluster. Defaults to [RefractionSectionHeadAlign.center].
  final RefractionSectionHeadAlign align;

  /// The place of the [title] among the headings of the page, from 1 to 6.
  final int headingLevel;

  /// The look of this one head, before the theme's own section head style.
  final RefractionSectionHeadStyle? style;

  /// Creates a [RefractionSectionHead].
  const RefractionSectionHead({
    super.key,
    this.kicker,
    required this.title,
    this.lede,
    this.align = RefractionSectionHeadAlign.center,
    this.headingLevel = 2,
    this.style,
  }) : assert(
         headingLevel >= 1 && headingLevel <= 6,
         'headingLevel must be from 1 to 6',
       );

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final type = theme.resolvedTypography;
    final colors = theme.colors;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final wide = MediaQuery.sizeOf(context).width >= 640;
    // 36 pixels, and 30 in a narrow window.
    final narrowing = wide ? 1.0 : 5 / 6;
    final isCenter = align == RefractionSectionHeadAlign.center;

    Widget text(Widget child, TextStyle textStyle) => DefaultTextStyle(
      style: textStyle,
      textAlign: isCenter ? TextAlign.center : TextAlign.start,
      child: child,
    );

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: isCenter
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        if (kicker != null) ...[
          text(
            inCapitals(kicker!),
            type.kicker
                .apply(letterSpacingFactor: 1.375)
                .copyWith(color: colors.primaryText, height: 16 / 11)
                .merge(style?.kickerStyle),
          ),
          SizedBox(height: style?.kickerGap ?? theme.spacingSm),
        ],
        Semantics(
          container: true,
          header: true,
          headingLevel: headingLevel,
          child: _balanced(
            text(
              title,
              type.display
                  .apply(
                    fontSizeFactor: narrowing,
                    letterSpacingFactor: type.display.letterSpacing == null
                        ? 1
                        : narrowing,
                  )
                  .copyWith(color: colors.foreground)
                  .merge(style?.titleStyle)
                  .merge(wide ? style?.wideTitleStyle : null),
            ),
            title,
          ),
        ),
        if (lede != null) ...[
          SizedBox(height: style?.ledeGap ?? theme.spacingMd),
          () {
            final words = text(
              lede!,
              type.body
                  .apply(fontSizeFactor: 8 / 7)
                  .copyWith(color: colors.mutedForeground)
                  .merge(style?.ledeStyle),
            );
            return isCenter ? _balanced(words, lede!) : words;
          }(),
        ],
      ],
    );
    // As wide as there is room for, so that the words stand at its start.
    if (!isCenter) {
      return Align(
        alignment: AlignmentDirectional.topStart,
        heightFactor: 1,
        child: content,
      );
    }

    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: style?.maxWidth ?? _maxWidth),
        child: content,
      ),
    );
  }

  /// Lines of like length. Only for a [Text]: other widgets may not be able to
  /// say how high they would be.
  static Widget _balanced(Widget shown, Widget words) =>
      words is Text ? BalancedLines(child: shown) : shown;

  /// The widest that centred text is easy to read.
  static const double _maxWidth = 672;
}
