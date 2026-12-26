import 'package:flutter/material.dart';

import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionProgressDisplay]. What a field leaves out comes
/// from the theme's tokens; a text style is laid over the one they give.
class RefractionProgressDisplayStyle
    extends RefractionComponentStyle<RefractionProgressDisplayStyle> {
  /// The part that is done. Defaults to [RefractionColors.primary].
  final Color? color;

  /// The part that is left. Defaults to a tint of
  /// [RefractionColors.mutedForeground].
  final Color? trackColor;

  /// The label.
  final TextStyle? labelStyle;

  /// The height of a linear bar. Defaults to 8.
  final double? height;

  /// The corners of a linear bar.
  final BorderRadius? borderRadius;

  /// The width and height of a circle. Defaults to 48.
  final double? diameter;

  /// The width of the line of a circle. Defaults to 4.
  final double? strokeWidth;

  /// The room between the label and the bar or circle.
  final double? spacing;

  /// Creates a style. Everything is optional.
  const RefractionProgressDisplayStyle({
    this.color,
    this.trackColor,
    this.labelStyle,
    this.height,
    this.borderRadius,
    this.diameter,
    this.strokeWidth,
    this.spacing,
  });

  @override
  RefractionProgressDisplayStyle merge(RefractionProgressDisplayStyle? other) {
    if (other == null) return this;
    return RefractionProgressDisplayStyle(
      color: color ?? other.color,
      trackColor: trackColor ?? other.trackColor,
      labelStyle: other.labelStyle?.merge(labelStyle) ?? labelStyle,
      height: height ?? other.height,
      borderRadius: borderRadius ?? other.borderRadius,
      diameter: diameter ?? other.diameter,
      strokeWidth: strokeWidth ?? other.strokeWidth,
      spacing: spacing ?? other.spacing,
    );
  }
}

/// The shape of a [RefractionProgressDisplay].
enum ProgressDisplayType {
  /// A bar, with its label above it.
  linear,

  /// A circle, with its label below it.
  circular,
}

/// How much of something is done, as a bar or a circle with a label.
class RefractionProgressDisplay extends StatelessWidget {
  /// The part that is done, 0 to 1. Values outside this range are clamped.
  final double value;

  /// What this is the progress of.
  final String? label;

  /// A bar or a circle. Defaults to a bar.
  final ProgressDisplayType type;

  /// The colour of the part that is done. Defaults to that of [style], and
  /// then to the theme's primary color.
  final Color? color;

  /// The look of this progress. What it leaves out comes from the
  /// [RefractionProgressDisplayStyle] of the theme, and then from its tokens.
  final RefractionProgressDisplayStyle? style;

  /// Creates a [RefractionProgressDisplay].
  const RefractionProgressDisplay({
    super.key,
    required this.value,
    this.label,
    this.type = ProgressDisplayType.linear,
    this.color,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final themed = theme.componentStyle<RefractionProgressDisplayStyle>();
    final look = style?.merge(themed) ?? themed;

    final linear = type == ProgressDisplayType.linear;
    final fraction = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);
    final trackColor =
        look?.trackColor ?? colors.mutedForeground.withValues(alpha: 0.2);
    final valueColor = AlwaysStoppedAnimation<Color>(
      color ?? look?.color ?? colors.primary,
    );

    final indicator = TweenAnimationBuilder<double>(
      tween: Tween(end: fraction),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : theme.motionDuration,
      curve: theme.motionCurve,
      builder: (context, drawn, _) => linear
          ? LinearProgressIndicator(
              value: drawn,
              semanticsValue: '${(fraction * 100).round()}%',
              backgroundColor: trackColor,
              valueColor: valueColor,
              minHeight: look?.height ?? 8,
              borderRadius:
                  look?.borderRadius ?? BorderRadius.circular(theme.radiusPill),
            )
          : SizedBox.square(
              dimension: look?.diameter ?? 48,
              child: CircularProgressIndicator(
                value: drawn,
                semanticsValue: '${(fraction * 100).round()}%',
                backgroundColor: trackColor,
                valueColor: valueColor,
                strokeWidth: look?.strokeWidth ?? 4,
                // A round cap would leave a dot where nothing is done.
                strokeCap: drawn > 0 ? StrokeCap.round : StrokeCap.butt,
              ),
            ),
    );

    final text = switch (label) {
      final label? => Text(
        label,
        style: theme.resolvedTypography.label
            .copyWith(color: colors.foreground)
            .merge(look?.labelStyle),
      ),
      null => null,
    };

    // The label and the progress are read as one.
    return MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: linear
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        spacing: look?.spacing ?? theme.spacingSm,
        children: linear ? [?text, indicator] : [indicator, ?text],
      ),
    );
  }
}
