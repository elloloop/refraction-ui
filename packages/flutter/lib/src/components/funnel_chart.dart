import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/funnel_math.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionFunnelChart]. What a field leaves out comes from
/// the theme's tokens; a text style is laid over the one they give.
class RefractionFunnelChartStyle
    extends RefractionComponentStyle<RefractionFunnelChartStyle> {
  /// Behind a step. Defaults to [RefractionColors.card].
  final Color? backgroundColor;

  /// The outline of a step. Defaults to [RefractionColors.border].
  final Color? borderColor;

  /// The thickness of the outline, 0 for none. Defaults to the borders of the
  /// theme, and to 1 where it has none.
  final double? borderWidth;

  /// The corners of a step.
  final BorderRadius? borderRadius;

  /// The room around the content of a step.
  final EdgeInsetsGeometry? padding;

  /// The room between number, name and figures.
  final double? gap;

  /// The bar of a step. Defaults to a tint of [RefractionColors.primary].
  final Color? barColor;

  /// The line at the end of a bar. Defaults to [RefractionColors.primary].
  final Color? barBorderColor;

  /// The thickness of that line. Defaults to 0, no line: on a short bar it
  /// would run through the text.
  final double? barBorderWidth;

  /// The number of a step.
  final Color? iconColor;

  /// The name of a step.
  final TextStyle? labelStyle;

  /// The count of a step.
  final TextStyle? valueStyle;

  /// The description, the share, and what a step gained.
  final TextStyle? noteStyle;

  /// How many continued.
  final TextStyle? conversionStyle;

  /// How many were lost.
  final TextStyle? droppedStyle;

  /// Creates a style. Everything is optional.
  const RefractionFunnelChartStyle({
    this.backgroundColor,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.padding,
    this.gap,
    this.barColor,
    this.barBorderColor,
    this.barBorderWidth,
    this.iconColor,
    this.labelStyle,
    this.valueStyle,
    this.noteStyle,
    this.conversionStyle,
    this.droppedStyle,
  });

  @override
  RefractionFunnelChartStyle merge(RefractionFunnelChartStyle? other) {
    if (other == null) return this;
    return RefractionFunnelChartStyle(
      backgroundColor: backgroundColor ?? other.backgroundColor,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      barColor: barColor ?? other.barColor,
      barBorderColor: barBorderColor ?? other.barBorderColor,
      barBorderWidth: barBorderWidth ?? other.barBorderWidth,
      iconColor: iconColor ?? other.iconColor,
      labelStyle: other.labelStyle?.merge(labelStyle) ?? labelStyle,
      valueStyle: other.valueStyle?.merge(valueStyle) ?? valueStyle,
      noteStyle: other.noteStyle?.merge(noteStyle) ?? noteStyle,
      conversionStyle:
          other.conversionStyle?.merge(conversionStyle) ?? conversionStyle,
      droppedStyle: other.droppedStyle?.merge(droppedStyle) ?? droppedStyle,
    );
  }
}

/// One step of a [RefractionFunnelChart].
@immutable
class RefractionFunnelStep {
  /// The step's name.
  final String label;

  /// A second line under the name.
  final String? description;

  /// How many reached this step.
  final num value;

  /// Creates a step.
  const RefractionFunnelStep({
    required this.label,
    required this.value,
    this.description,
  }) : assert(value >= 0, 'value must not be negative');
}

/// A vertical conversion funnel: one bar per step, filled to its share of the
/// first step, with what continued and what was lost between two steps.
///
/// Every figure is text, so a screen reader reads the funnel as a list.
///
/// ```dart
/// RefractionFunnelChart(
///   steps: const [
///     RefractionFunnelStep(label: 'Visitors', value: 12500),
///     RefractionFunnelStep(label: 'Sign-ups', value: 3100),
///     RefractionFunnelStep(label: 'Purchases', value: 420),
///   ],
/// )
/// ```
class RefractionFunnelChart extends StatelessWidget {
  /// The steps, top first.
  final List<RefractionFunnelStep> steps;

  /// Writes a count. Commas between the thousands by default.
  final String Function(num value)? formatValue;

  /// Writes a percent from 0 to 100. One decimal by default.
  final String Function(double percent)? formatPercent;

  /// The smallest bar width in percent, so that a tiny step stays visible.
  final double minBarPercent;

  /// The text for a step's share of the first step.
  final String Function(String percent) shareLabel;

  /// The text for how many continued to the next step.
  final String Function(String percent) conversionLabel;

  /// The text for how many were lost before the next step.
  final String Function(String count) droppedLabel;

  /// The text for how many more the next step has, where it grows.
  final String Function(String count) gainedLabel;

  /// Names the whole chart for a screen reader.
  final String semanticLabel;

  /// The look of this funnel. What it leaves out comes from the
  /// [RefractionFunnelChartStyle] of the theme, and then from its tokens.
  final RefractionFunnelChartStyle? style;

  /// Creates a funnel.
  const RefractionFunnelChart({
    super.key,
    required this.steps,
    this.formatValue,
    this.formatPercent,
    this.minBarPercent = 6,
    this.shareLabel = _share,
    this.conversionLabel = _conversion,
    this.droppedLabel = _dropped,
    this.gainedLabel = _gained,
    this.semanticLabel = 'Funnel',
    this.style,
  }) : assert(
         minBarPercent >= 0 && minBarPercent <= 100,
         'minBarPercent is a percent',
       );

  static String _share(String percent) => '$percent of top';
  static String _conversion(String percent) => '$percent continue';
  static String _dropped(String count) =>
      count == '0' ? '0 dropped' : '−$count dropped';
  static String _gained(String count) => '+$count added';

  @override
  Widget build(BuildContext context) {
    final look = _Look.of(context, style);
    final value = formatValue ?? groupThousands;
    final percent = formatPercent ?? (p) => '${p.toStringAsFixed(1)}%';
    final figures = funnelFigures([
      for (final step in steps) step.value,
    ], minBarPercent);

    return Semantics(
      role: SemanticsRole.list,
      label: semanticLabel,
      explicitChildNodes: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < steps.length; i++)
            Semantics(
              role: SemanticsRole.listItem,
              container: true,
              explicitChildNodes: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MergeSemantics(
                    child: _Bar(
                      look: look,
                      number: i + 1,
                      step: steps[i],
                      value: value(steps[i].value),
                      share: shareLabel(percent(figures[i].shareOfTop)),
                      barPercent: figures[i].barPercent,
                    ),
                  ),
                  if (figures[i].conversion case final conversion?)
                    _transition(
                      look,
                      conversionLabel(percent(conversion)),
                      figures[i].dropped!,
                      value,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _transition(
    _Look look,
    String conversion,
    num dropped,
    String Function(num) value,
  ) => MergeSemantics(
    child: Padding(
      padding: look.transitionPadding,
      // Clips the dot in front of the loss where that wraps to a line of its
      // own.
      child: ClipRect(
        child: Wrap(
          spacing: look.dotGap * 2.5,
          children: [
            Text(conversion, style: look.conversion),
            Stack(
              clipBehavior: Clip.none,
              children: [
                PositionedDirectional(
                  start: look.dotGap * -1.5,
                  child: ExcludeSemantics(child: Text('·', style: look.note)),
                ),
                Text(
                  dropped < 0
                      ? gainedLabel(value(-dropped))
                      : droppedLabel(value(dropped)),
                  style: dropped > 0 ? look.dropped : look.gained,
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// What a funnel is drawn with, once style, theme style and tokens are joined.
class _Look {
  final Decoration background;
  final Decoration outline;
  final double outlineWidth;
  final Decoration bar;

  /// The least width of a number, so that the names stand in one line.
  final double numberWidth;
  final EdgeInsetsGeometry padding;
  final double gap;
  final EdgeInsetsGeometry transitionPadding;
  final double dotGap;
  final TextStyle number;
  final TextStyle label;
  final TextStyle value;
  final TextStyle note;
  final TextStyle share;
  final TextStyle conversion;
  final TextStyle dropped;
  final TextStyle gained;

  const _Look({
    required this.background,
    required this.outline,
    required this.outlineWidth,
    required this.bar,
    required this.numberWidth,
    required this.padding,
    required this.gap,
    required this.transitionPadding,
    required this.dotGap,
    required this.number,
    required this.label,
    required this.value,
    required this.note,
    required this.share,
    required this.conversion,
    required this.dropped,
    required this.gained,
  });

  factory _Look.of(BuildContext context, RefractionFunnelChartStyle? own) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final themed = theme.componentStyle<RefractionFunnelChartStyle>();
    final style = own?.merge(themed) ?? themed;
    final direction = Directionality.of(context);
    final radius = style?.borderRadius ?? BorderRadius.circular(theme.radiusLg);
    final border = style?.borderWidth ?? theme.lineWidth;
    final barBorder = style?.barBorderWidth ?? 0;
    final padding =
        style?.padding ??
        EdgeInsets.symmetric(
          horizontal: theme.spacingLg,
          vertical: theme.spacingMd,
        );
    final gap = style?.gap ?? theme.spacingMd;
    final inside = padding.add(EdgeInsets.all(border)).resolve(direction);
    final numberWidth = MediaQuery.textScalerOf(context).scale(16);
    const figures = [FontFeature.tabularFigures()];
    final note = type.caption
        .copyWith(color: colors.mutedForeground, height: _lineHeight)
        .merge(style?.noteStyle);
    final share = note.copyWith(fontFeatures: figures);
    final strong = share.copyWith(fontWeight: FontWeight.w500);
    return _Look(
      background: BoxDecoration(
        color: style?.backgroundColor ?? colors.card,
        borderRadius: radius,
      ),
      outline: BoxDecoration(
        borderRadius: radius,
        // A line of no width is still drawn, one device pixel thin.
        border: border > 0
            ? Border.all(
                color: style?.borderColor ?? colors.border,
                width: border,
              )
            : null,
      ),
      bar: BoxDecoration(
        color: style?.barColor ?? colors.primary.withValues(alpha: 0.15),
        border: barBorder > 0
            ? BorderDirectional(
                end: BorderSide(
                  color: style?.barBorderColor ?? colors.primary,
                  width: barBorder,
                ),
              )
            : null,
      ),
      outlineWidth: border,
      numberWidth: numberWidth,
      padding: inside,
      gap: gap,
      // Under the name of the step: past the padding, the number and the gap.
      transitionPadding: EdgeInsetsDirectional.fromSTEB(
        (direction == TextDirection.ltr ? inside.left : inside.right) +
            numberWidth +
            gap,
        theme.spacingSm,
        (direction == TextDirection.ltr ? inside.right : inside.left) - border,
        theme.spacingSm,
      ),
      dotGap: theme.spacingSm,
      number: note.copyWith(
        color: style?.iconColor ?? colors.primaryText,
        fontWeight: FontWeight.w600,
        fontFeatures: figures,
      ),
      label: type.body
          .copyWith(
            color: colors.foreground,
            fontWeight: FontWeight.w600,
            height: _lineHeight,
          )
          .merge(style?.labelStyle),
      value: type.body
          .apply(fontSizeFactor: 8 / 7)
          .copyWith(
            color: colors.foreground,
            fontWeight: FontWeight.w600,
            height: _lineHeight,
            fontFeatures: figures,
          )
          .merge(style?.valueStyle),
      note: note,
      share: share,
      conversion: strong
          .copyWith(color: colors.successText)
          .merge(style?.conversionStyle),
      dropped: strong
          .copyWith(color: colors.destructiveText)
          .merge(style?.droppedStyle),
      gained: strong,
    );
  }
}

/// The height of a line of text for its size.
const double _lineHeight = 1.375;

/// The room between the two lines of a step.
const double _lineGap = 2;

class _Bar extends StatelessWidget {
  final _Look look;
  final int number;
  final RefractionFunnelStep step;
  final String value;
  final String share;
  final double barPercent;

  const _Bar({
    required this.look,
    required this.number,
    required this.step,
    required this.value,
    required this.share,
    required this.barPercent,
  });

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: look.background,
    // In front, so that the bar does not paint over the outline.
    foregroundDecoration: look.outline,
    child: Stack(
      children: [
        // Inside the outline, as in a browser.
        Positioned.fill(
          left: look.outlineWidth,
          top: look.outlineWidth,
          right: look.outlineWidth,
          bottom: look.outlineWidth,
          child: ExcludeSemantics(
            child: FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: barPercent / 100,
              child: DecoratedBox(decoration: look.bar),
            ),
          ),
        ),
        Padding(
          padding: look.padding,
          child: Row(
            spacing: look.gap,
            children: [
              // Which step it is. No icon: a chevron looked like a row that
              // opens. The list says the place to a screen reader.
              ExcludeSemantics(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: look.numberWidth),
                  child: Text(
                    '$number',
                    textAlign: TextAlign.center,
                    style: look.number,
                  ),
                ),
              ),
              Expanded(
                // The figures end at the edge, whatever room they need.
                child: LayoutBuilder(
                  builder: (context, room) => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    spacing: look.gap,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: _lineGap,
                          children: [
                            Text(step.label, style: look.label),
                            if (step.description case final description?
                                when description.isNotEmpty)
                              Text(description, style: look.note),
                          ],
                        ),
                      ),
                      // As wide as they are, on one line each, and cut off
                      // where even the whole step is too narrow.
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: math.max(0, room.maxWidth - look.gap),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          spacing: _lineGap,
                          children: [
                            Text(value, softWrap: false, style: look.value),
                            Text(share, softWrap: false, style: look.share),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
