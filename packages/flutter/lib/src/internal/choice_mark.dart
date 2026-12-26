import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../components/checkbox.dart';
import '../components/radio.dart';
import '../theme/refraction_theme.dart';
import 'focus_ring.dart';

/// The box of a checkbox. It only draws; its owner takes the input.
class CheckMark extends StatelessWidget {
  final bool checked;

  /// Whether it stands for some that are checked and some that are not.
  final bool mixed;

  /// The outline of a state such as "invalid", over the usual one.
  final Color? stateColor;

  final bool hovered;
  final bool focused;
  final bool pressed;
  final RefractionCheckboxStyle? style;

  const CheckMark({
    super.key,
    required this.checked,
    this.mixed = false,
    this.stateColor,
    required this.hovered,
    this.focused = false,
    this.pressed = false,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    return _Mark(
      chosen: checked || mixed,
      stateColor: stateColor,
      hovered: hovered,
      focused: focused,
      pressed: pressed,
      size: style?.size,
      borderRadius:
          style?.borderRadius ??
          // A theme with round corners would make a small box a circle, which
          // is what a radio button looks like.
          BorderRadius.circular(math.min(data.radiusSm, 4)),
      borderWidth: style?.borderWidth,
      background: style?.background,
      pressedBackground: style?.pressedBackground,
      borderColor: style?.borderColor,
      hoverBorderColor: style?.hoverBorderColor,
      checkedBackground: style?.checkedBackground,
      hoverCheckedBackground: style?.hoverCheckedBackground,
      focusRingColor: style?.focusRingColor,
      shadow: style?.shadow,
      child: CustomPaint(
        painter: _TickPainter(
          style?.foreground ?? data.colors.primaryForeground,
          dash: mixed,
        ),
      ),
    );
  }
}

/// The circle of a radio button. It only draws; its owner takes the input.
class RadioMark extends StatelessWidget {
  final bool chosen;
  final bool hovered;
  final bool focused;
  final bool pressed;
  final RefractionRadioStyle? style;

  const RadioMark({
    super.key,
    required this.chosen,
    required this.hovered,
    required this.focused,
    this.pressed = false,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final colors = RefractionTheme.of(context).colors;
    return _Mark(
      chosen: chosen,
      hovered: hovered,
      focused: focused,
      pressed: pressed,
      size: style?.size,
      borderWidth: style?.borderWidth,
      background: style?.background,
      pressedBackground: style?.pressedBackground,
      borderColor: style?.borderColor,
      hoverBorderColor: style?.hoverBorderColor,
      checkedBackground: style?.checkedBackground,
      hoverCheckedBackground: style?.hoverCheckedBackground,
      focusRingColor: style?.focusRingColor,
      child: Center(
        child: SizedBox.square(
          dimension: style?.dotSize ?? 6,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: style?.dotColor ?? colors.primaryForeground,
            ),
          ),
        ),
      ),
    );
  }
}

/// A small box, or a circle without a [borderRadius], that is filled while it
/// is chosen. What is left out comes from the theme.
class _Mark extends StatelessWidget {
  final bool chosen;
  final bool hovered;
  final bool focused;
  final bool pressed;
  final double? size;
  final BorderRadius? borderRadius;
  final double? borderWidth;
  final Color? background;
  final Color? pressedBackground;
  final Color? borderColor;
  final Color? hoverBorderColor;
  final Color? stateColor;
  final Color? checkedBackground;
  final Color? hoverCheckedBackground;
  final Color? focusRingColor;
  final List<BoxShadow>? shadow;

  /// What it holds while it is chosen.
  final Widget child;

  const _Mark({
    required this.chosen,
    required this.hovered,
    required this.focused,
    required this.pressed,
    required this.child,
    this.size,
    this.borderRadius,
    this.borderWidth,
    this.background,
    this.pressedBackground,
    this.borderColor,
    this.hoverBorderColor,
    this.stateColor,
    this.checkedBackground,
    this.hoverCheckedBackground,
    this.focusRingColor,
    this.shadow,
  });

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final shape = borderRadius == null ? BoxShape.circle : BoxShape.rectangle;
    final dimension = size ?? 16;

    final checkedFill = hovered
        ? hoverCheckedBackground ??
              checkedBackground ??
              Color.alphaBlend(
                colors.primary.withValues(alpha: 0.9),
                colors.background,
              )
        : checkedBackground ?? colors.primary;
    final emptyFill = pressed
        ? pressedBackground ?? colors.accent
        : background ?? colors.background;
    // The outline is all there is to an empty box, so it is drawn stronger
    // than the outline of a field: 3:1 against the page in every theme.
    final outline = hovered
        ? hoverBorderColor ?? borderColor ?? colors.primary
        : borderColor ?? colors.mutedForeground.withValues(alpha: 0.8);

    return AnimatedContainer(
      duration: motionOf(context),
      curve: data.motionCurve,
      width: dimension,
      height: dimension,
      decoration: BoxDecoration(
        shape: shape,
        color: chosen ? checkedFill : emptyFill,
        border: Border.all(
          color: stateColor ?? (chosen ? checkedFill : outline),
          // Also in a theme that draws no outlines the box must be there.
          width: borderWidth ?? math.max(1, data.borderWidth),
        ),
        borderRadius: borderRadius,
        boxShadow: shadow,
      ),
      foregroundDecoration: focusRing(
        shown: focused,
        color: focusRingColor ?? colors.ring,
        width: data.focusRingWidth,
        borderRadius: borderRadius,
        shape: shape,
      ),
      child: chosen ? child : null,
    );
  }
}

/// A tick, or a [dash], with a line as strong as the box around it.
class _TickPainter extends CustomPainter {
  final Color color;
  final bool dash;

  const _TickPainter(this.color, {required this.dash});

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.shortestSide / 14;
    final line = dash
        ? (Path()
            ..moveTo(3.5 * unit, 7 * unit)
            ..lineTo(10.5 * unit, 7 * unit))
        : (Path()
            ..moveTo(3 * unit, 7.25 * unit)
            ..lineTo(5.9 * unit, 10.1 * unit)
            ..lineTo(11 * unit, 4.25 * unit));
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.75 * unit
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_TickPainter old) =>
      old.color != color || old.dash != dash;
}

/// Centers a mark on the first line of the text beside it, whatever the size
/// of that text and however far a person has scaled it.
class OnFirstLine extends StatelessWidget {
  /// The style of the text beside the mark.
  final TextStyle style;

  /// The mark.
  final Widget child;

  const OnFirstLine({super.key, required this.style, required this.child});

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      // A line without a width: only its height counts.
      ExcludeSemantics(
        child: SelectionContainer.disabled(child: Text('\u200B', style: style)),
      ),
      child,
    ],
  );
}
