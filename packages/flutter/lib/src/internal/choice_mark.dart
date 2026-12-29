import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../components/checkbox.dart';
import '../components/radio.dart';
import '../theme/refraction_theme.dart';
import 'focus_ring.dart';
import 'theme_measures.dart';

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

  /// The width and height, where the [style] gives none.
  final double dimension;

  final RefractionCheckboxStyle? style;

  const CheckMark({
    super.key,
    required this.checked,
    this.mixed = false,
    this.stateColor,
    required this.hovered,
    this.focused = false,
    this.pressed = false,
    this.dimension = 16,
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
      size: style?.size ?? dimension,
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
      duration: style?.duration,
      child: CustomPaint(
        painter: TickPainter(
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

  /// The outline of a state such as "invalid", over the usual one.
  final Color? stateColor;

  final bool hovered;
  final bool focused;
  final bool pressed;
  final RefractionRadioStyle? style;

  const RadioMark({
    super.key,
    required this.chosen,
    this.stateColor,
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
      stateColor: stateColor,
      hovered: hovered,
      focused: focused,
      pressed: pressed,
      size: style?.size ?? 16,
      borderWidth: style?.borderWidth,
      background: style?.background,
      pressedBackground: style?.pressedBackground,
      borderColor: style?.borderColor,
      hoverBorderColor: style?.hoverBorderColor,
      checkedBackground: style?.checkedBackground,
      hoverCheckedBackground: style?.hoverCheckedBackground,
      focusRingColor: style?.focusRingColor,
      duration: style?.duration,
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

/// Keeps a Space that is held down from pressing the control in it again and
/// again: in a browser it turns once. Put it around what has the focus.
class SpaceOnce extends StatelessWidget {
  final Widget child;

  const SpaceOnce({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onKeyEvent: (_, event) =>
        event is KeyRepeatEvent && event.logicalKey == LogicalKeyboardKey.space
        ? KeyEventResult.handled
        : KeyEventResult.ignored,
    child: child,
  );
}

/// A small box, or a circle without a [borderRadius], that is filled while it
/// is chosen. What is left out comes from the theme.
class _Mark extends StatelessWidget {
  final bool chosen;
  final bool hovered;
  final bool focused;
  final bool pressed;
  final double size;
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
  final Duration? duration;

  /// What it holds while it is chosen.
  final Widget child;

  const _Mark({
    required this.chosen,
    required this.hovered,
    required this.focused,
    required this.pressed,
    required this.child,
    required this.size,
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
    this.duration,
  });

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final shape = borderRadius == null ? BoxShape.circle : BoxShape.rectangle;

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
      duration: motionOf(context, duration),
      curve: data.motionCurve,
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: shape,
        color: chosen ? checkedFill : emptyFill,
        border: Border.all(
          color: stateColor ?? (chosen ? checkedFill : outline),
          // Also in a theme that draws no outlines the box must be there.
          width: borderWidth ?? data.lineWidth,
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

/// The tick of a choice, or the dash of one that is half made.
class TickPainter extends CustomPainter {
  final Color color;
  final bool dash;

  /// The width of its line, where the path is drawn in a square of 24.
  final double width;

  const TickPainter(this.color, {this.dash = false, this.width = 3});

  @override
  void paint(Canvas canvas, Size size) {
    // The paths of the web's checkbox, which are drawn in a square of 24.
    final unit = size.shortestSide / 24;
    final line = dash
        ? (Path()
            ..moveTo(5 * unit, 12 * unit)
            ..lineTo(19 * unit, 12 * unit))
        : (Path()
            ..moveTo(4 * unit, 12 * unit)
            ..lineTo(9 * unit, 17 * unit)
            ..lineTo(20 * unit, 6 * unit));
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width * unit
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(TickPainter old) =>
      old.color != color || old.dash != dash || old.width != width;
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
