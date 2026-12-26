import 'package:flutter/material.dart';

import '../internal/corrected_style.dart';
import '../internal/focus_ring.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionMasteryBar]. What a field leaves out comes from
/// the theme's tokens; a text style is laid over the one they give.
class RefractionMasteryBarStyle
    extends RefractionComponentStyle<RefractionMasteryBarStyle> {
  /// The fill. Defaults to [RefractionColors.primary].
  final Color? color;

  /// The fill of a muted bar.
  final Color? mutedColor;

  /// The track behind the fill.
  final Color? trackColor;

  /// The height of the track in every size that [sizes] leaves out.
  final double? height;

  /// Corrections for single sizes, such as a [height] of 16 for the largest.
  /// They win over the fields beside them.
  final Map<RefractionMasteryBarSize, RefractionMasteryBarStyle> sizes;

  /// How long the fill takes to a new value. Defaults to twice
  /// [RefractionThemeData.motionDuration], and to nothing under reduced motion.
  final Duration? duration;

  /// The corners of the track and the fill.
  final BorderRadius? borderRadius;

  /// The room between the labels and the track.
  final double? spacing;

  /// The label at the start.
  final TextStyle? leadingLabelStyle;

  /// The label at the end.
  final TextStyle? labelStyle;

  /// Creates a style. Everything is optional.
  const RefractionMasteryBarStyle({
    this.color,
    this.mutedColor,
    this.trackColor,
    this.height,
    this.sizes = const {},
    this.duration,
    this.borderRadius,
    this.spacing,
    this.leadingLabelStyle,
    this.labelStyle,
  });

  @override
  RefractionMasteryBarStyle merge(RefractionMasteryBarStyle? other) {
    if (other == null) return this;
    return RefractionMasteryBarStyle(
      color: color ?? other.color,
      mutedColor: mutedColor ?? other.mutedColor,
      trackColor: trackColor ?? other.trackColor,
      height: height ?? other.height,
      sizes: {
        ...other.sizes,
        for (final MapEntry(:key, :value) in sizes.entries)
          key: value.merge(other.sizes[key]),
      },
      duration: duration ?? other.duration,
      borderRadius: borderRadius ?? other.borderRadius,
      spacing: spacing ?? other.spacing,
      leadingLabelStyle:
          other.leadingLabelStyle?.merge(leadingLabelStyle) ??
          leadingLabelStyle,
      labelStyle: other.labelStyle?.merge(labelStyle) ?? labelStyle,
    );
  }

  /// The style of a bar of [size].
  RefractionMasteryBarStyle of(RefractionMasteryBarSize size) =>
      sizes[size]?.merge(this) ?? this;
}

/// Height presets for the [RefractionMasteryBar] track.
enum RefractionMasteryBarSize {
  /// Height of 6.0.
  sm,

  /// Height of 8.0.
  md,

  /// Height of 12.0.
  lg,
}

/// RefractionMasteryBar — a labelled linear progress bar for skill/concept mastery.
///
/// Renders a progress bar with an optional header row containing a leading label (left)
/// and a trailing label (right).
///
/// Mirrors the react-mastery-bar / astro-mastery-bar equivalents.
class RefractionMasteryBar extends StatelessWidget {
  /// Progress value (0–100). Values outside this range are clamped.
  final double value;

  /// Label shown on the right side of the header row.
  final String? label;

  /// Label shown on the left side of the header row.
  final String? leadingLabel;

  /// Visual size of the track. Defaults to [RefractionMasteryBarSize.md].
  final RefractionMasteryBarSize size;

  /// Renders the fill at reduced opacity to indicate a muted/secondary state.
  final bool muted;

  /// What a screen reader calls the bar. Defaults to [leadingLabel], and
  /// without one to 'Mastery progress'.
  final String? semanticLabel;

  /// The look of this bar. What it leaves out comes from the
  /// [RefractionMasteryBarStyle] of the theme, and then from its tokens.
  final RefractionMasteryBarStyle? style;

  /// Creates a [RefractionMasteryBar].
  const RefractionMasteryBar({
    super.key,
    required this.value,
    this.label,
    this.leadingLabel,
    this.size = RefractionMasteryBarSize.md,
    this.muted = false,
    this.semanticLabel,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final look = correctedStyle(context, style, (each) => each.of(size));
    final type = theme.resolvedTypography.caption;

    final fraction = value.isNaN ? 0.0 : value.clamp(0.0, 100.0) / 100;
    final radius =
        look?.borderRadius ?? BorderRadius.circular(theme.radiusPill);
    final height =
        look?.height ??
        switch (size) {
          RefractionMasteryBarSize.sm => 6.0,
          RefractionMasteryBarSize.md => 8.0,
          RefractionMasteryBarSize.lg => 12.0,
        };
    final fill = muted
        ? look?.mutedColor ?? colors.primary.withValues(alpha: 0.5)
        : look?.color ?? colors.primary;

    final header = Padding(
      padding: EdgeInsets.only(bottom: look?.spacing ?? 6),
      child: Row(
        // A lone label at the end keeps its place there.
        mainAxisAlignment: leadingLabel == null
            ? MainAxisAlignment.end
            : MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: theme.spacingMd,
        children: [
          if (leadingLabel case final leadingLabel?)
            Flexible(
              flex: 3,
              child: Text(
                leadingLabel,
                style: type
                    .copyWith(
                      color: colors.foreground,
                      fontWeight: FontWeight.w500,
                    )
                    .merge(look?.leadingLabelStyle),
              ),
            ),
          if (label case final label?)
            Flexible(
              flex: 2,
              child: Text(
                label,
                textAlign: TextAlign.end,
                style: type
                    .copyWith(
                      color: colors.mutedForeground,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    )
                    .merge(look?.labelStyle),
              ),
            ),
        ],
      ),
    );

    final track = ClipRRect(
      borderRadius: radius,
      child: Container(
        height: height,
        color:
            look?.trackColor ?? colors.mutedForeground.withValues(alpha: 0.2),
        alignment: AlignmentDirectional.centerStart,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: fraction),
          duration: motionOf(
            context,
            look?.duration ?? theme.motionDuration * 2,
          ),
          curve: Curves.easeOut,
          builder: (context, drawn, child) => FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: drawn,
            heightFactor: 1,
            child: child,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(color: fill, borderRadius: radius),
          ),
        ),
      ),
    );

    final percent = '${(fraction * 100).toStringAsFixed(0)}%';
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: semanticLabel ?? leadingLabel ?? 'Mastery progress',
      value: label == null || label == percent ? percent : '$label, $percent',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [if (leadingLabel != null || label != null) header, track],
      ),
    );
  }
}
