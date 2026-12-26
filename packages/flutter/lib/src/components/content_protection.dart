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

  /// The text of the watermark, on top of the theme's body text in semibold.
  /// The room between the words grows with its size.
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
/// overlay, or watermark until unlocked, and keeps it from being copied.
///
/// It is as large as its child, or as the overlay where that is larger.
/// Blurred content is kept from screen readers too. The child keeps its state
/// as it is locked and unlocked.
class RefractionContentProtection extends StatefulWidget {
  /// The child content to protect.
  final Widget child;

  /// Turns the protection on, a lock too. The watermark shows either way.
  final bool enabled;

  /// Whether the text inside cannot be selected with what is around it, and not
  /// be copied or cut with the keyboard.
  ///
  /// The copy button that a text field or a [SelectableText] shows by itself
  /// is that widget's own: leave it out there with its `contextMenuBuilder`.
  final bool disableCopy;

  /// Whether the content is currently locked and obscured.
  final bool isLocked;

  /// Optional widget to display over the locked content (e.g. a paywall prompt).
  final Widget? overlay;

  /// The amount of blur to apply when locked. Set to 0 to disable blurring.
  final double blurSigma;

  /// Whether to absorb all pointer events (taps, scrolls) when locked. The
  /// keyboard cannot reach the content then either.
  final bool absorbPointersWhenLocked;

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
    this.enabled = true,
    bool? disableCopy,
    @Deprecated('Use disableCopy') bool? preventSelection,
    this.isLocked = true,
    this.overlay,
    this.blurSigma = 4.0,
    this.absorbPointersWhenLocked = true,
    this.watermarkText,
    this.watermarkOpacity,
    this.watermarkAngle = -45.0,
    this.style,
  }) : disableCopy = disableCopy ?? preventSelection ?? true;

  /// Whether the text inside cannot be selected.
  @Deprecated('Use disableCopy')
  bool get preventSelection => disableCopy;

  @override
  State<RefractionContentProtection> createState() =>
      _RefractionContentProtectionState();
}

class _RefractionContentProtectionState
    extends State<RefractionContentProtection> {
  /// Moves the child with its state between the open and the locked content.
  final _child = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final isLocked = widget.enabled && widget.isLocked;
    final watermark = widget.watermarkText;

    Widget content = KeyedSubtree(key: _child, child: widget.child);
    if (widget.enabled && widget.disableCopy) {
      content = Actions(
        actions: {CopySelectionTextIntent: DoNothingAction()},
        child: SelectionContainer.disabled(child: content),
      );
    }
    if (!isLocked && watermark == null) return content;

    final theme = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final corners = style?.borderRadius ?? BorderRadius.zero;
    final sigma = widget.blurSigma;

    if (isLocked && sigma > 0) {
      // The blur would run out over whatever is beside the content.
      content = ClipRRect(
        borderRadius: corners,
        child: ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: ExcludeSemantics(child: content),
        ),
      );
    }
    if (isLocked && widget.absorbPointersWhenLocked) {
      content = AbsorbPointer(child: ExcludeFocus(child: content));
    }

    final showsOverlay = isLocked && widget.overlay != null;
    final typography = theme.resolvedTypography;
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
        if (watermark != null)
          Positioned.fill(
            child: IgnorePointer(
              child: ClipRRect(
                borderRadius: corners,
                child: CustomPaint(
                  painter: _WatermarkPainter(
                    text: watermark,
                    angle: widget.watermarkAngle,
                    style: typography.label
                        .copyWith(
                          fontSize: typography.body.fontSize,
                          fontWeight: FontWeight.w600,
                        )
                        .merge(style?.watermarkTextStyle)
                        .copyWith(
                          color: _fade(
                            style?.watermarkColor ?? theme.colors.foreground,
                            widget.watermarkOpacity ??
                                style?.watermarkOpacity ??
                                0.08,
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
          Center(widthFactor: 1, heightFactor: 1, child: widget.overlay),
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

    // Four times the size of the text lies between two words and two rows.
    final gap = 4 * textScaler.scale(style.fontSize!);
    final dx = painter.width + gap;
    final dy = gap;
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
