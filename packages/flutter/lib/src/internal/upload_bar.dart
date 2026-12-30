import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../theme/refraction_theme.dart';
import 'breathing.dart';

/// How much of a file is uploaded.
///
/// The bar glides to a new [share]. Without one it is a soft light across the
/// whole track, which no one takes for a share of it. Both stand still for a
/// person who asked for less motion.
class UploadBar extends StatelessWidget {
  /// From 0 to 1, or null when it is not known.
  final double? share;

  /// What a screen reader calls the bar.
  final String label;

  /// The filled part.
  final Color? color;

  /// The track.
  final Color? background;

  /// The height, 4 unless told otherwise.
  final double? height;

  const UploadBar({
    super.key,
    required this.share,
    required this.label,
    this.color,
    this.background,
    this.height,
  });

  /// [progress] as the share of a bar: null for one that is no number.
  static double? shareOf(double? progress) =>
      progress == null || progress.isNaN ? null : progress.clamp(0.0, 1.0);

  /// [share] in words, such as `45%`.
  static String? percentOf(double? share) =>
      share == null ? null : '${(share * 100).round()}%';

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final fill = color ?? theme.colors.primary;
    final track =
        background ?? theme.colors.mutedForeground.withValues(alpha: 0.2);
    final high = height ?? 4;
    final radius = BorderRadius.circular(theme.radiusPill);
    final share = this.share;

    if (share == null) {
      // A progress bar must have a value, so one without is a spinner to the
      // framework, as its own indicator is.
      return Semantics(
        container: true,
        role: SemanticsRole.loadingSpinner,
        label: label,
        child: Container(
          height: high,
          width: double.infinity,
          decoration: BoxDecoration(color: track, borderRadius: radius),
          child: Breathing(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                gradient: LinearGradient(
                  colors: [
                    fill.withValues(alpha: 0),
                    fill,
                    fill.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(end: share),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : RefractionTheme.of(context).data.motionDuration * 2,
      curve: Curves.easeOut,
      builder: (context, drawn, _) => LinearProgressIndicator(
        value: drawn,
        minHeight: high,
        borderRadius: radius,
        color: fill,
        backgroundColor: track,
        semanticsLabel: label,
        semanticsValue: percentOf(share),
      ),
    );
  }
}
