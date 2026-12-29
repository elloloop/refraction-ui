import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/semantics.dart' show SemanticsRole;

import '../internal/corrected_style.dart';
import '../internal/spinner_ring.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The sizes of a [RefractionSpinner] that have a name.
enum RefractionSpinnerSize {
  /// 16, as large as the one in a button.
  sm,

  /// 24 (default).
  md,

  /// 40, for a whole page or panel.
  lg,
}

/// The look of a [RefractionSpinner].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionSpinnerStyle
    extends RefractionComponentStyle<RefractionSpinnerStyle> {
  /// The part of the ring that turns.
  final Color? color;

  /// The whole ring behind it. Defaults to [color] at [trackOpacity].
  final Color? trackColor;

  /// How much of [color] the ring behind it shows, 0.25 by default.
  /// A [trackColor] is drawn as it is.
  final double? trackOpacity;

  /// The width and height of a spinner that is given none, 24 unless you set it.
  final double? size;

  /// The look of single named sizes, before the fields that hold for all, such
  /// as a [size] of 56 and a [strokeWidth] of 6 for the largest.
  final Map<RefractionSpinnerSize, RefractionSpinnerStyle> sizes;

  /// The thickness of the ring, in a drawing 24 wide: it grows with the ring,
  /// as 4 (the default) is 4 pixels at 24 and 6.7 at 40.
  final double? strokeWidth;

  /// One turn, a second by default.
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionSpinnerStyle({
    this.color,
    this.trackColor,
    this.trackOpacity,
    this.size,
    this.sizes = const {},
    this.strokeWidth,
    this.duration,
  });

  @override
  RefractionSpinnerStyle merge(RefractionSpinnerStyle? other) {
    if (other == null) return this;
    return RefractionSpinnerStyle(
      color: color ?? other.color,
      trackColor: trackColor ?? other.trackColor,
      trackOpacity: trackOpacity ?? other.trackOpacity,
      size: size ?? other.size,
      sizes: {
        ...other.sizes,
        for (final MapEntry(:key, :value) in sizes.entries)
          key: value.merge(other.sizes[key]),
      },
      strokeWidth: strokeWidth ?? other.strokeWidth,
      duration: duration ?? other.duration,
    );
  }

  /// The style of a spinner of a named [size]: the corrections for that size,
  /// then the fields that hold for every size.
  RefractionSpinnerStyle of(RefractionSpinnerSize? size) =>
      sizes[size]?.merge(this) ?? this;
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
  /// The width and height in pixels. It wins over [sizeName].
  final double? size;

  /// The size by its name: 16, 24 or 40, unless the style says otherwise.
  /// Defaults to [RefractionSpinnerSize.md].
  final RefractionSpinnerSize? sizeName;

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
    this.sizeName,
    this.label = 'Loading',
    this.color,
    this.style,
  }) : assert(size == null || size > 0, 'size must be more than 0');

  /// The width of the drawing a [RefractionSpinnerStyle.strokeWidth] is
  /// measured in, so that the line grows with the ring.
  static const double _drawing = 24;

  /// The size by its name. A number of pixels has none, and so takes no
  /// corrections for one.
  RefractionSpinnerSize? get _name =>
      sizeName ?? (size == null ? RefractionSpinnerSize.md : null);

  double _dimension(BuildContext context) {
    double? named(RefractionSpinnerStyle? from) =>
        from?.sizes[_name]?.size ??
        (_name == RefractionSpinnerSize.md ? from?.size : null);
    return size ??
        named(style) ??
        named(
          context.refractionTheme.componentStyle<RefractionSpinnerStyle>(),
        ) ??
        switch (_name) {
          RefractionSpinnerSize.sm => 16,
          RefractionSpinnerSize.md || null => 24,
          RefractionSpinnerSize.lg => 40,
        };
  }

  @override
  Widget build(BuildContext context) {
    final look = correctedStyle(context, style, (each) => each.of(_name));
    // Without a colour of its own it has the colour of the words around it.
    final color =
        this.color ??
        look?.color ??
        DefaultTextStyle.of(context).style.color ??
        context.refractionColors.foreground;
    final dimension = _dimension(context);
    final ring = SpinnerRing(
      size: dimension,
      color: color,
      trackColor:
          look?.trackColor ??
          color.withValues(alpha: color.a * (look?.trackOpacity ?? 0.25)),
      strokeWidth: switch (look?.strokeWidth) {
        final width? => width * dimension / _drawing,
        null => null,
      },
      duration: look?.duration ?? const Duration(seconds: 1),
    );

    final words = label.trim();
    return words.isEmpty
        ? ring
        : Semantics(
            container: true,
            // A status is live by itself on the web, and refuses to be told so
            // as well; elsewhere the live region is what gets it announced.
            role: kIsWeb ? SemanticsRole.status : null,
            liveRegion: !kIsWeb,
            label: words,
            child: ring,
          );
  }
}
