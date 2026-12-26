import 'package:flutter/material.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionSpinner].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionSpinnerStyle
    extends RefractionComponentStyle<RefractionSpinnerStyle> {
  /// The part of the ring that turns.
  final Color? color;

  /// The whole ring behind it. Defaults to a quarter of [color].
  final Color? trackColor;

  /// The spinner's width and height.
  final double? size;

  /// How thick the ring is. Defaults to an eighth of [size].
  final double? strokeWidth;

  /// Creates a style. Everything is optional.
  const RefractionSpinnerStyle({
    this.color,
    this.trackColor,
    this.size,
    this.strokeWidth,
  });

  @override
  RefractionSpinnerStyle merge(RefractionSpinnerStyle? other) {
    if (other == null) return this;
    return RefractionSpinnerStyle(
      color: color ?? other.color,
      trackColor: trackColor ?? other.trackColor,
      size: size ?? other.size,
      strokeWidth: strokeWidth ?? other.strokeWidth,
    );
  }
}

/// A ring that turns while something loads and nobody knows for how long.
///
/// A screen reader says its [label] when it appears. Where the platform asks
/// for reduced motion the ring stands still.
///
/// ```dart
/// const RefractionSpinner(label: 'Loading your messages')
/// ```
///
/// See also:
///
///  * `RefractionSkeleton`, for content whose shape is known.
///  * `RefractionProgressDisplay`, for progress that can be measured.
///  * `RefractionButton.isLoading`, a button that waits.
class RefractionSpinner extends StatelessWidget {
  /// The width and height, 24 by default.
  final double? size;

  /// What a screen reader says. Make it empty when words beside the spinner
  /// already say what is going on.
  final String label;

  /// The part of the ring that turns. Defaults to
  /// [RefractionColors.foreground]; give it the colour of the words on a fill.
  final Color? color;

  /// The look of this one spinner. What it leaves out comes from the
  /// [RefractionSpinnerStyle] of the theme, and then from its tokens.
  final RefractionSpinnerStyle? style;

  /// Creates a spinner.
  const RefractionSpinner({
    super.key,
    this.size,
    this.label = 'Loading',
    this.color,
    this.style,
  }) : assert(size == null || size > 0, 'size must be more than 0');

  @override
  Widget build(BuildContext context) {
    final look = RefractionComponentStyle.resolve(context, style);
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final color =
        this.color ?? look?.color ?? context.refractionColors.foreground;
    final size = this.size ?? look?.size ?? 24;
    final ring = ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CircularProgressIndicator(
          value: reduceMotion ? 0.75 : null,
          color: color,
          backgroundColor: look?.trackColor ?? color.withValues(alpha: 0.25),
          strokeWidth: look?.strokeWidth ?? size / 8,
          strokeAlign: CircularProgressIndicator.strokeAlignInside,
        ),
      ),
    );

    final words = label.trim();
    return words.isEmpty
        ? ring
        : Semantics(
            container: true,
            liveRegion: true,
            label: words,
            child: ring,
          );
  }
}
