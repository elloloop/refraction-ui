import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../components/button.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';

/// The look of a button inside another component: what the first of [styles]
/// says, then the next one, then the theme's own button style.
///
/// Each style settles its own variants and sizes before the next one is asked,
/// so that a correction in the theme never beats what one widget was given.
RefractionButtonStyle? buttonLook(
  RefractionThemeData theme,
  List<RefractionButtonStyle?> styles,
  RefractionButtonVariant variant,
  RefractionButtonSize size,
) {
  RefractionButtonStyle? look;
  for (final style in [
    ...styles,
    theme.componentStyle<RefractionButtonStyle>(),
  ]) {
    final next = style?.of(variant, size);
    look = look?.merge(next) ?? next;
  }
  return look;
}

/// The painted box of a button: its [decoration] follows the state within the
/// theme's motion, and [focusRing] lies over it without moving the content.
class ButtonBox extends StatelessWidget {
  final BoxDecoration decoration;

  /// The ring's colour while the keyboard's focus is here, `null` otherwise.
  final Color? focusRing;

  final BoxConstraints? constraints;
  final EdgeInsetsGeometry? padding;
  final Widget child;

  const ButtonBox({
    super.key,
    required this.decoration,
    required this.focusRing,
    required this.child,
    this.constraints,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final ring = focusRing;
    BoxDecoration line(Color color, double width) => BoxDecoration(
      borderRadius: decoration.borderRadius,
      border: Border.all(color: color, width: width),
    );
    // A line of the page's colour inside the ring: in most themes the ring has
    // the colour of the primary fill and would vanish into it.
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: ring == null
          ? const BoxDecoration()
          : line(ring, theme.focusRingWidth),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: ring == null
            ? const BoxDecoration()
            : line(theme.colors.background, theme.focusRingWidth * 1.5),
        child: _FadingBox(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : theme.motionDuration,
          curve: theme.motionCurve,
          decoration: decoration,
          constraints: constraints,
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}

/// An [AnimatedContainer] whose fill keeps its colour while it fades in from
/// nothing. [Colors.transparent] is black, so on the way from it to a light
/// fill an [AnimatedContainer] flashes grey.
class _FadingBox extends ImplicitlyAnimatedWidget {
  final BoxDecoration decoration;
  final BoxConstraints? constraints;
  final EdgeInsetsGeometry? padding;
  final Widget child;

  const _FadingBox({
    required super.duration,
    required super.curve,
    required this.decoration,
    required this.constraints,
    required this.padding,
    required this.child,
  });

  @override
  AnimatedWidgetBaseState<_FadingBox> createState() => _FadingBoxState();
}

class _FadingBoxState extends AnimatedWidgetBaseState<_FadingBox> {
  _FadingDecorationTween? _decoration;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _decoration =
        visitor(
              _decoration,
              widget.decoration,
              (value) => _FadingDecorationTween(begin: value as BoxDecoration),
            )
            as _FadingDecorationTween?;
  }

  @override
  Widget build(BuildContext context) {
    final box = _decoration!.evaluate(animation);
    final shadows = box.boxShadow ?? const [];
    final seeThrough = box.gradient == null && (box.color?.a ?? 0) < 1;
    return CustomPaint(
      painter: seeThrough && shadows.isNotEmpty
          ? _ShadowAround(box, Directionality.of(context))
          : null,
      child: Container(
        constraints: widget.constraints,
        padding: widget.padding,
        decoration: seeThrough ? box.copyWith(boxShadow: const []) : box,
        child: widget.child,
      ),
    );
  }
}

/// The shadow of [box] around it, not under it, where a fill one can see
/// through would turn grey.
class _ShadowAround extends CustomPainter {
  final BoxDecoration box;
  final TextDirection direction;

  const _ShadowAround(this.box, this.direction);

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    final reach = box.boxShadow!.fold(
      0.0,
      (far, shadow) => math.max(
        far,
        shadow.offset.distance + shadow.spreadRadius + shadow.blurRadius * 2,
      ),
    );
    canvas.save();
    canvas.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(area.inflate(reach + 1))
        ..addPath(box.getClipPath(area, direction), Offset.zero),
    );
    BoxDecoration(
      borderRadius: box.borderRadius,
      boxShadow: box.boxShadow,
    ).createBoxPainter().paint(
      canvas,
      Offset.zero,
      ImageConfiguration(size: size, textDirection: direction),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShadowAround oldDelegate) =>
      oldDelegate.box != box || oldDelegate.direction != direction;
}

class _FadingDecorationTween extends Tween<BoxDecoration> {
  _FadingDecorationTween({super.begin});

  @override
  BoxDecoration lerp(double t) => BoxDecoration.lerp(
    _invisibleAs(begin!, end!),
    _invisibleAs(end!, begin!),
    t,
  )!;

  /// [box], with a fill nobody sees in the colour [other] has.
  static BoxDecoration _invisibleAs(BoxDecoration box, BoxDecoration other) {
    final color = other.color;
    return color != null && (box.color?.a ?? 0) == 0
        ? box.copyWith(color: color.withValues(alpha: 0))
        : box;
  }
}
