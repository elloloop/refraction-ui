import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../components/button.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'field_group.dart';
import 'focus_ring.dart' as focus;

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

/// What a size means in a theme, for every component that is a button.
extension ButtonMeasures on RefractionButtonSize {
  /// Whether it is a square for one icon.
  bool get isSquare => switch (this) {
    RefractionButtonSize.icon ||
    RefractionButtonSize.iconSm ||
    RefractionButtonSize.iconXs => true,
    _ => false,
  };

  /// The height, and the width of a square.
  double heightIn(RefractionThemeData theme) => switch (this) {
    RefractionButtonSize.xs ||
    RefractionButtonSize.iconXs => math.max(24, theme.controlHeightSm - 4),
    RefractionButtonSize.sm ||
    RefractionButtonSize.iconSm => theme.controlHeightSm,
    RefractionButtonSize.defaultSize ||
    RefractionButtonSize.icon => theme.controlHeightMd,
    RefractionButtonSize.lg => theme.controlHeightLg,
  };

  /// The room around the content.
  EdgeInsetsGeometry paddingIn(RefractionThemeData theme) => switch (this) {
    RefractionButtonSize.xs => EdgeInsets.symmetric(
      horizontal: theme.spacingSm,
      vertical: theme.spacingXs / 2,
    ),
    RefractionButtonSize.sm => EdgeInsets.symmetric(
      horizontal: theme.spacingMd,
      vertical: theme.spacingXs,
    ),
    RefractionButtonSize.defaultSize => EdgeInsets.symmetric(
      horizontal: theme.spacingLg,
      vertical: theme.spacingXs,
    ),
    RefractionButtonSize.lg => EdgeInsets.symmetric(
      horizontal: theme.spacingLg * 2,
      vertical: theme.spacingSm,
    ),
    _ => EdgeInsets.zero,
  };

  /// The text, without its colour.
  TextStyle textIn(RefractionThemeData theme) {
    final type = theme.resolvedTypography;
    return switch (this) {
      RefractionButtonSize.xs ||
      RefractionButtonSize.sm ||
      RefractionButtonSize.iconXs ||
      RefractionButtonSize.iconSm => type.caption,
      RefractionButtonSize.lg => type.body.apply(fontSizeFactor: 8 / 7),
      _ => type.body,
    }.copyWith(
      fontWeight: type.label.fontWeight,
      decoration: TextDecoration.none,
    );
  }
}

/// The shadow of a button when no style says its own.
extension ButtonShadow on RefractionButtonVariant {
  /// What the theme has for its buttons, and none for one without a box. It
  /// fades with a button that is not [enabled].
  List<BoxShadow>? shadowIn(RefractionThemeData theme, {bool enabled = true}) {
    final shadow = switch (this) {
      RefractionButtonVariant.ghost || RefractionButtonVariant.link => null,
      _ => theme.buttonShadow,
    };
    if (enabled || shadow == null) return shadow;
    return [
      for (final layer in shadow)
        layer.copyWith(
          color: layer.color.withValues(
            alpha: layer.color.a * theme.disabledOpacity,
          ),
        ),
    ];
  }
}

/// The painted box of a button: its [decoration] follows the state within the
/// theme's motion, and [focusRing] stands around it without moving anything.
class ButtonBox extends StatelessWidget {
  final BoxDecoration decoration;

  /// The ring's colour while the keyboard's focus is here, `null` otherwise.
  final Color? focusRing;

  /// A colour for the gap between the box and its ring, where something other
  /// than the page is beside the button.
  final Color? ringGapColor;

  /// How far the ring stands off the box: 0 for on its edge, and less for a
  /// ring inside it.
  final double ringGap;

  final BoxConstraints? constraints;
  final EdgeInsetsGeometry? padding;

  /// How long a change of colour takes, in place of the theme's motion.
  final Duration? duration;
  final Widget child;

  const ButtonBox({
    super.key,
    required this.decoration,
    required this.focusRing,
    required this.child,
    this.ringGapColor,
    this.ringGap = _gap,
    this.constraints,
    this.padding,
    this.duration,
  });

  /// The gap between a button and its ring.
  static const double _gap = 2;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final ring = focusRing;
    final width = theme.focusRingWidth;
    // The parts of a field group are cut off at its edge, so the ring of a
    // button in one lies inside.
    final inside = FieldGroupScope.maybeOf(context) != null;
    // Between the ring and a fill of the same colour, which many themes have,
    // there has to be another one.
    final between = inside ? theme.colors.background : ringGapColor;
    BoxDecoration line(Color? color, double width, double gap) =>
        focus.focusRing(
          shown: ring != null && color != null,
          color: color ?? theme.colors.ring,
          width: width,
          gap: gap,
          shape: decoration.shape,
          borderRadius: decoration.borderRadius?.resolve(
            Directionality.of(context),
          ),
        ) ??
        const BoxDecoration();
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: line(ring, width, inside ? -width : ringGap),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: inside
            ? line(between, width * 1.5, width * -1.5)
            : line(between, math.max(0, ringGap), 0),
        child: _FadingBox(
          duration: focus.motionOf(context, duration),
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
