import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../internal/corrected_style.dart';
import '../internal/focus_ring.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';

/// The look of a [RefractionRadialGauge]. What a field leaves out comes from
/// the theme's tokens; a text style is laid over the one they give.
class RefractionRadialGaugeStyle
    extends RefractionComponentStyle<RefractionRadialGaugeStyle> {
  /// The arc outside any zone. Defaults to [RefractionColors.foreground].
  final Color? color;

  /// The arc in a success zone. Defaults to [RefractionColors.success].
  final Color? successColor;

  /// The arc in a warning zone. Defaults to [RefractionColors.warning].
  final Color? warningColor;

  /// The arc in a danger zone. Defaults to [RefractionColors.destructiveText].
  final Color? dangerColor;

  /// The ring behind the arc.
  final Color? trackColor;

  /// The thickness of the ring. Defaults to 8.
  final double? thickness;

  /// The width and height of a gauge of [RefractionRadialGaugeSize.md], 120
  /// unless you set it. The ring and its text grow and shrink with it.
  final double? size;

  /// The look of single sizes, before the fields that hold for all, such as a
  /// [size] of 240 and a [labelStyle] with larger letters for the largest.
  final Map<RefractionRadialGaugeSize, RefractionRadialGaugeStyle> sizes;

  /// How long the arc takes to a new value. Defaults to twice
  /// [RefractionThemeData.motionDuration], and to nothing under reduced motion.
  final Duration? duration;

  /// The value or the label.
  final TextStyle? labelStyle;

  /// The second label.
  final TextStyle? sublabelStyle;

  /// Creates a style. Everything is optional.
  const RefractionRadialGaugeStyle({
    this.color,
    this.successColor,
    this.warningColor,
    this.dangerColor,
    this.trackColor,
    this.thickness,
    this.size,
    this.sizes = const {},
    this.duration,
    this.labelStyle,
    this.sublabelStyle,
  });

  @override
  RefractionRadialGaugeStyle merge(RefractionRadialGaugeStyle? other) {
    if (other == null) return this;
    return RefractionRadialGaugeStyle(
      color: color ?? other.color,
      successColor: successColor ?? other.successColor,
      warningColor: warningColor ?? other.warningColor,
      dangerColor: dangerColor ?? other.dangerColor,
      trackColor: trackColor ?? other.trackColor,
      thickness: thickness ?? other.thickness,
      size: size ?? other.size,
      sizes: {
        ...other.sizes,
        for (final MapEntry(:key, :value) in sizes.entries)
          key: value.merge(other.sizes[key]),
      },
      duration: duration ?? other.duration,
      labelStyle: other.labelStyle?.merge(labelStyle) ?? labelStyle,
      sublabelStyle: other.sublabelStyle?.merge(sublabelStyle) ?? sublabelStyle,
    );
  }

  /// The style of a gauge of [size]: the corrections for that size, then the
  /// fields that hold for every size.
  RefractionRadialGaugeStyle of(RefractionRadialGaugeSize size) =>
      sizes[size]?.merge(this) ?? this;
}

/// Visual size of a [RefractionRadialGauge].
enum RefractionRadialGaugeSize {
  /// 80px diameter
  sm,

  /// 120px diameter
  md,

  /// 160px diameter
  lg,
}

/// Tone mapped to a zone range.
enum RefractionGaugeTone {
  /// Default color (foreground)
  defaultTone,

  /// Success color
  success,

  /// Warning color
  warning,

  /// Danger color
  danger,
}

/// A threshold zone that applies a semantic tone when the gauge value falls at or below [upTo].
class RefractionGaugeZone {
  /// Value up to (and including) which this zone applies.
  final double upTo;

  /// Semantic tone for the arc while the value is in this zone.
  final RefractionGaugeTone tone;

  /// Creates a [RefractionGaugeZone].
  const RefractionGaugeZone({required this.upTo, required this.tone});
}

/// A circular progress / gauge component.
///
/// Mirrors the React/Astro `RadialGauge` component. Renders a background track ring
/// and a value arc whose length is proportional to the current value fraction.
/// Supports semantic zone coloring (success / warning / danger) so the arc color
/// communicates health at a glance.
///
/// ```dart
/// RefractionRadialGauge(
///   value: 75.0,
///   min: 0.0,
///   max: 100.0,
///   size: RefractionRadialGaugeSize.md,
///   zones: const [
///     RefractionGaugeZone(upTo: 30.0, tone: RefractionGaugeTone.danger),
///     RefractionGaugeZone(upTo: 70.0, tone: RefractionGaugeTone.warning),
///     RefractionGaugeZone(upTo: 100.0, tone: RefractionGaugeTone.success),
///   ],
/// )
/// ```
class RefractionRadialGauge extends StatelessWidget {
  /// Current value.
  final double value;

  /// Minimum value. Defaults to 0.0.
  final double min;

  /// Maximum value. Defaults to 100.0.
  final double max;

  /// Visual size of the gauge. Defaults to [RefractionRadialGaugeSize.md].
  final RefractionRadialGaugeSize size;

  /// Stroke thickness in logical pixels. Defaults to that of [style], and then
  /// to 8.
  final double? thickness;

  /// Primary center label. When omitted and [showValue] is true, the numeric
  /// value is shown. It shrinks where the ring leaves it no room.
  final Widget? label;

  /// Secondary label shown below the primary label.
  final Widget? sublabel;

  /// What a screen reader calls the gauge.
  final String semanticLabel;

  /// The look of this gauge. What it leaves out comes from the
  /// [RefractionRadialGaugeStyle] of the theme, and then from its tokens.
  final RefractionRadialGaugeStyle? style;

  /// Threshold zones that color the arc based on the current value.
  final List<RefractionGaugeZone>? zones;

  /// Show the numeric value in the center when no explicit label is given. Defaults to true.
  final bool showValue;

  /// Creates a [RefractionRadialGauge].
  const RefractionRadialGauge({
    super.key,
    required this.value,
    this.min = 0.0,
    this.max = 100.0,
    this.size = RefractionRadialGaugeSize.md,
    this.thickness,
    this.label,
    this.sublabel,
    this.zones,
    this.showValue = true,
    this.semanticLabel = 'Radial Gauge',
    this.style,
  }) : assert(thickness == null || thickness > 0, 'thickness must be positive');

  double get _diameter => switch (size) {
    RefractionRadialGaugeSize.sm => 80,
    RefractionRadialGaugeSize.md => 120,
    RefractionRadialGaugeSize.lg => 160,
  };

  /// What a style says the width and height is.
  double? _ownSize(BuildContext context) {
    double? of(RefractionRadialGaugeStyle? from) =>
        from?.sizes[size]?.size ??
        (size == RefractionRadialGaugeSize.md ? from?.size : null);
    return of(style) ??
        of(
          context.refractionTheme.componentStyle<RefractionRadialGaugeStyle>(),
        );
  }

  RefractionGaugeTone _tone(double value) {
    final sorted = [...?zones]..sort((a, b) => a.upTo.compareTo(b.upTo));
    if (sorted.isEmpty) return RefractionGaugeTone.defaultTone;
    return sorted
        .firstWhere((zone) => value <= zone.upTo, orElse: () => sorted.last)
        .tone;
  }

  /// The type of the two labels, which grows with the ring.
  (TextStyle, TextStyle) _type(RefractionThemeData theme) {
    final type = theme.resolvedTypography;
    final (label, sublabel) = switch (size) {
      RefractionRadialGaugeSize.sm => (
        type.body.copyWith(height: 1.3),
        type.caption.apply(fontSizeFactor: 11 / 12),
      ),
      RefractionRadialGaugeSize.md => (type.title, type.caption),
      RefractionRadialGaugeSize.lg => (
        type.title.apply(fontSizeFactor: 1.3),
        type.body,
      ),
    };
    const figures = [FontFeature.tabularFigures()];
    return (
      label.copyWith(
        color: theme.colors.foreground,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        fontFeatures: figures,
      ),
      sublabel.copyWith(
        color: theme.colors.mutedForeground,
        fontFeatures: figures,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final look = correctedStyle(context, style, (each) => each.of(size));
    final stroke = thickness ?? look?.thickness ?? 8;
    final (labelStyle, sublabelStyle) = _type(theme);

    final clamped = value.clamp(min, max).toDouble();
    final fraction = max == min
        ? 0.0
        : ((clamped - min) / (max - min)).clamp(0.0, 1.0);
    final arcColor = switch (_tone(clamped)) {
      RefractionGaugeTone.success => look?.successColor ?? colors.success,
      RefractionGaugeTone.warning => look?.warningColor ?? colors.warning,
      RefractionGaugeTone.danger => look?.dangerColor ?? colors.destructiveText,
      RefractionGaugeTone.defaultTone => look?.color ?? colors.foreground,
    };
    final trackColor =
        look?.trackColor ?? colors.mutedForeground.withValues(alpha: 0.2);
    final rounded = (clamped * 10).round() / 10;
    final valueText = rounded % 1 == 0 ? '${rounded.toInt()}' : '$rounded';

    // The value is said by the gauge itself, so its text is not said again.
    final center =
        label ?? (showValue ? ExcludeSemantics(child: Text(valueText)) : null);

    final gauge = SizedBox.square(
      dimension: _diameter,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: fraction),
        duration: motionOf(context, look?.duration ?? theme.motionDuration * 2),
        curve: Curves.easeOut,
        builder: (context, drawn, child) => CustomPaint(
          painter: _RadialGaugePainter(
            fraction: drawn,
            thickness: stroke,
            trackColor: trackColor,
            arcColor: arcColor,
          ),
          child: child,
        ),
        child: Padding(
          padding: EdgeInsets.all(stroke + theme.spacingXs),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (center != null)
                _fitted(center, labelStyle.merge(look?.labelStyle)),
              if (sublabel case final sublabel?)
                _fitted(sublabel, sublabelStyle.merge(look?.sublabelStyle)),
            ],
          ),
        ),
      ),
    );

    return Semantics(
      container: true,
      label: semanticLabel,
      value: valueText,
      child: switch (_ownSize(context)) {
        final own? => SizedBox.square(
          dimension: own,
          child: FittedBox(child: gauge),
        ),
        null => gauge,
      },
    );
  }

  /// [child] on one line in [style], smaller where the ring leaves no room.
  Widget _fitted(Widget child, TextStyle style) => Flexible(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: DefaultTextStyle(
        style: style,
        textAlign: TextAlign.center,
        child: child,
      ),
    ),
  );
}

class _RadialGaugePainter extends CustomPainter {
  final double fraction;
  final double thickness;
  final Color trackColor;
  final Color arcColor;

  _RadialGaugePainter({
    required this.fraction,
    required this.thickness,
    required this.trackColor,
    required this.arcColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.width - thickness) / 2;
    final paint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness;
    canvas.drawCircle(center, radius, paint);
    if (fraction <= 0) return;

    paint.color = arcColor;
    if (fraction >= 1) {
      canvas.drawCircle(center, radius, paint);
      return;
    }
    // The round ends reach over half the thickness each. Without room for them
    // 98% would look like a full ring.
    final open = math.max(
      2 * math.pi * (1 - fraction),
      thickness * 1.25 / radius,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.max(0.001, 2 * math.pi - open),
      false,
      paint..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _RadialGaugePainter oldDelegate) {
    return oldDelegate.fraction != fraction ||
        oldDelegate.thickness != thickness ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.arcColor != arcColor;
  }
}
