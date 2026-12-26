import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// How [RefractionContentProtection] covers its content. What is left out
/// comes from the tokens of the theme.
class RefractionContentProtectionStyle
    extends RefractionComponentStyle<RefractionContentProtectionStyle> {
  /// The color of the watermark, before [watermarkOpacity].
  final Color? watermarkColor;

  /// How strong the watermark is. Text below it has to stay readable.
  final double? watermarkOpacity;

  /// The text of the watermark, on top of the theme's label. The room between
  /// the words grows with its size.
  final TextStyle? watermarkTextStyle;

  /// What lies between locked content and the overlay, so that the overlay can
  /// be read.
  final Color? scrimColor;

  /// The corners of the content, which nothing is drawn outside of. A wrapper
  /// cannot know them, so they are square without this.
  final BorderRadius? borderRadius;

  const RefractionContentProtectionStyle({
    this.watermarkColor,
    this.watermarkOpacity,
    this.watermarkTextStyle,
    this.scrimColor,
    this.borderRadius,
  });

  @override
  RefractionContentProtectionStyle merge(
    RefractionContentProtectionStyle? other,
  ) {
    if (other == null) return this;
    return RefractionContentProtectionStyle(
      watermarkColor: watermarkColor ?? other.watermarkColor,
      watermarkOpacity: watermarkOpacity ?? other.watermarkOpacity,
      watermarkTextStyle:
          other.watermarkTextStyle?.merge(watermarkTextStyle) ??
          watermarkTextStyle,
      scrimColor: scrimColor ?? other.scrimColor,
      borderRadius: borderRadius ?? other.borderRadius,
    );
  }
}

/// A wrapper component that protects child content by obscuring it with a blur,
/// overlay, or watermark until unlocked, and intercepting certain interactions.
///
/// It is as large as its child, or as the overlay where that is larger.
/// Blurred content is kept from screen readers too.
class RefractionContentProtection extends StatelessWidget {
  /// The child content to protect.
  final Widget child;

  /// Whether the content is currently locked and obscured.
  final bool isLocked;

  /// Optional widget to display over the locked content (e.g. a paywall prompt).
  final Widget? overlay;

  /// The amount of blur to apply when locked. Set to 0 to disable blurring.
  final double blurSigma;

  /// Whether to absorb all pointer events (taps, scrolls) when locked. The
  /// keyboard cannot reach the content then either.
  final bool absorbPointersWhenLocked;

  /// Whether to try preventing selection (wraps in SelectionArea/IgnorePointer if needed,
  /// though Flutter handles this differently than web. This mostly acts as a semantic flag).
  final bool preventSelection;

  /// Optional watermark text to tile over the content.
  final String? watermarkText;

  /// Opacity of the watermark text. Wins over the style's.
  final double? watermarkOpacity;

  /// Angle of the watermark text in degrees.
  final double watermarkAngle;

  /// The look of this one.
  final RefractionContentProtectionStyle? style;

  const RefractionContentProtection({
    super.key,
    required this.child,
    this.isLocked = true,
    this.overlay,
    this.blurSigma = 4.0,
    this.absorbPointersWhenLocked = true,
    this.preventSelection = true,
    this.watermarkText,
    this.watermarkOpacity,
    this.watermarkAngle = -45.0,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    if (!isLocked && watermarkText == null) return child;

    final theme = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final corners = style?.borderRadius ?? BorderRadius.zero;
    final blurred = isLocked && blurSigma > 0;

    var content = child;
    if (blurred) {
      // The blur would run out over whatever is beside the content.
      content = ClipRRect(
        borderRadius: corners,
        child: ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: ExcludeSemantics(child: content),
        ),
      );
    }
    if (isLocked && absorbPointersWhenLocked) {
      content = AbsorbPointer(child: ExcludeFocus(child: content));
    }

    final showsOverlay = isLocked && overlay != null;
    return Stack(
      alignment: Alignment.center,
      fit: StackFit.passthrough,
      children: [
        content,
        if (showsOverlay)
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color:
                      style?.scrimColor ??
                      theme.colors.background.withValues(alpha: 0.6),
                  borderRadius: corners,
                ),
              ),
            ),
          ),
        if (watermarkText case final text?)
          Positioned.fill(
            child: IgnorePointer(
              child: ClipRRect(
                borderRadius: corners,
                child: CustomPaint(
                  painter: _WatermarkPainter(
                    text: text,
                    angle: watermarkAngle,
                    style: theme.resolvedTypography.label
                        .copyWith(fontWeight: FontWeight.w600)
                        .merge(style?.watermarkTextStyle)
                        .copyWith(
                          color: _fade(
                            style?.watermarkColor ?? theme.colors.foreground,
                            watermarkOpacity ?? style?.watermarkOpacity ?? 0.08,
                          ),
                        ),
                    textScaler: MediaQuery.textScalerOf(context),
                    textDirection: Directionality.of(context),
                  ),
                ),
              ),
            ),
          ),
        if (showsOverlay)
          Center(widthFactor: 1, heightFactor: 1, child: overlay),
      ],
    );
  }

  static Color _fade(Color color, double opacity) =>
      color.withValues(alpha: color.a * opacity);
}

/// Repeats a text all over its box, in rows of which every second one is moved
/// by half, so that no line through the content stays free of it.
class _WatermarkPainter extends CustomPainter {
  final String text;
  final double angle;
  final TextStyle style;
  final TextScaler textScaler;
  final TextDirection textDirection;

  _WatermarkPainter({
    required this.text,
    required this.angle,
    required this.style,
    required this.textScaler,
    required this.textDirection,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: textDirection,
      textScaler: textScaler,
      maxLines: 1,
    )..layout();

    final dx = painter.width + 3 * painter.height;
    final dy = 3 * painter.height;
    // Turned around its middle, the box lies within this distance of it.
    final reach =
        math.sqrt(size.width * size.width + size.height * size.height) / 2;
    final columns = (reach / dx).ceil() + 1;
    final rows = (reach / dy).ceil();

    canvas
      ..translate(size.width / 2, size.height / 2)
      ..rotate(angle * math.pi / 180);
    for (var row = -rows; row <= rows; row++) {
      final shift = row.isOdd ? dx / 2 : 0;
      for (var column = -columns; column <= columns; column++) {
        painter.paint(
          canvas,
          Offset(
            column * dx + shift - painter.width / 2,
            row * dy - painter.height / 2,
          ),
        );
      }
    }
    painter.dispose();
  }

  @override
  bool shouldRepaint(_WatermarkPainter old) =>
      text != old.text ||
      angle != old.angle ||
      style != old.style ||
      textScaler != old.textScaler ||
      textDirection != old.textDirection;
}
