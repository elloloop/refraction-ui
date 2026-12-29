import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/refraction_theme_data.dart';
import 'chart_look.dart';

/// One value in a tooltip, and what it is of.
typedef ChartTooltipRow = ({Color color, String? name, String value});

/// The colour of a series beside its name: a piece of its line, or a square for
/// bars, points and slices.
class ChartSwatch extends StatelessWidget {
  /// The room to the name beside it.
  static const double gap = 6;

  final Color color;
  final bool line;

  const ChartSwatch(this.color, {super.key, required this.line});

  Size get size => line ? const Size(12, 3) : const Size.square(10);

  @override
  Widget build(BuildContext context) => SizedBox.fromSize(
    size: size,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(line ? size.height / 2 : 2),
      ),
    ),
  );
}

/// What the tooltip of a chart is drawn with, once the style of the chart and
/// the tokens are joined.
class ChartTooltipLook {
  final Decoration surface;
  final EdgeInsetsGeometry padding;

  /// The category and the values.
  final TextStyle value;

  /// The names of the series.
  final TextStyle name;

  const ChartTooltipLook._({
    required this.surface,
    required this.padding,
    required this.value,
    required this.name,
  });

  factory ChartTooltipLook.of(
    RefractionThemeData theme, {
    required double borderWidth,
    Color? color,
    Color? borderColor,
    BorderRadius? borderRadius,
    List<BoxShadow>? shadow,
    EdgeInsetsGeometry? padding,
    TextStyle? style,
    TextStyle? nameStyle,
  }) {
    final colors = theme.colors;
    // The line height of the web's tooltip, which makes a row 18 high.
    final text = theme.resolvedTypography.caption.copyWith(height: 1.5);
    return ChartTooltipLook._(
      surface: BoxDecoration(
        color: color ?? colors.popover,
        // A line without a width would still be drawn, one pixel wide.
        border: borderWidth > 0
            ? Border.all(
                color: borderColor ?? colors.border,
                width: borderWidth,
              )
            : null,
        borderRadius: borderRadius ?? BorderRadius.circular(theme.radiusSm),
        boxShadow: shadow ?? theme.dropdownShadow,
      ),
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      value: text
          .copyWith(
            color: colors.popoverForeground,
            fontWeight: FontWeight.w500,
            fontFeatures: chartFigures,
          )
          .merge(style),
      name: text.copyWith(color: colors.mutedForeground).merge(nameStyle),
    );
  }
}

/// The values at one place of a chart. A screen reader hears it when it opens.
class ChartTooltip extends StatelessWidget {
  /// The room between a name and its value.
  static const double _nameGap = 18;

  final ChartTooltipLook look;
  final String semanticLabel;
  final String? label;
  final List<ChartTooltipRow> rows;

  /// Whether the values are those of lines.
  final bool lines;

  const ChartTooltip({
    super.key,
    required this.look,
    required this.semanticLabel,
    required this.label,
    required this.rows,
    required this.lines,
  });

  Widget _text(String text, TextStyle style) =>
      Text(text, style: style, maxLines: 1, overflow: TextOverflow.ellipsis);

  /// Where there is little [room] a name is cut off, and its value is not.
  Widget _row(ChartTooltipRow row, double room) {
    final swatch = ChartSwatch(row.color, line: lines);
    final gap = row.name == null ? 0.0 : _nameGap;
    return Row(
      children: [
        swatch,
        const SizedBox(width: ChartSwatch.gap),
        Expanded(child: _text(row.name ?? '', look.name)),
        SizedBox(width: gap),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: math.max(
              0,
              room - swatch.size.width - ChartSwatch.gap - gap,
            ),
          ),
          child: _text(row.value, look.value),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: semanticLabel,
    excludeSemantics: true,
    child: Container(
      decoration: look.surface,
      padding: look.padding,
      child: LayoutBuilder(
        builder: (context, constraints) => IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (label case final label? when label.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: _text(label, look.value),
                ),
              for (final row in rows) _row(row, constraints.maxWidth),
            ],
          ),
        ),
      ),
    ),
  );
}

/// What a tooltip is about, and the room between the two. Without a y the
/// tooltip is at the top of the chart.
typedef ChartTooltipAnchor = ({double x, double? y, double gap});

/// Puts a tooltip beside what it is about, on the side with more room: over it,
/// it would hide the values.
class ChartTooltipPlace extends SingleChildLayoutDelegate {
  /// Less than this would show nothing of a value. A tooltip in a chart without
  /// the room runs over what it is about.
  static const double _leastWidth = 96;

  /// The anchor in a chart of a size.
  final ChartTooltipAnchor Function(Size size) anchorIn;

  const ChartTooltipPlace(this.anchorIn);

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final width = constraints.maxWidth;
    final (:x, y: _, :gap) = anchorIn(constraints.biggest);
    return BoxConstraints(
      maxWidth: math.max(_leastWidth, math.max(x, width - x) - gap),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final (:x, :y, :gap) = anchorIn(size);
    return Offset(
      x > size.width / 2 ? x - gap - childSize.width : x + gap,
      y == null
          ? 8
          : (y - childSize.height / 2).clamp(
              0.0,
              math.max(0.0, size.height - childSize.height),
            ),
    );
  }

  // It is made anew when something has changed.
  @override
  bool shouldRelayout(ChartTooltipPlace oldDelegate) => true;
}
