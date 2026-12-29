import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/refraction_theme.dart';
import 'field_frame.dart';
import 'line_icons.dart';
import 'pressable.dart';
import 'touch_area.dart';

/// A small button at the end of a field, such as the one that shows a password
/// or empties a search.
class FieldAction extends StatelessWidget {
  final RefractionIconShape icon;

  /// What it does, for a screen reader.
  final String label;

  /// Without it the button is off.
  final VoidCallback? onPressed;

  /// The icon. It has the color of the icons in the field by default.
  final Color? color;

  /// Whether it is drawn as off, for one that is off in a field that is not.
  final bool dimmed;

  /// The icon under the pointer.
  final Color? hoverColor;
  final Color? focusRingColor;

  /// The corners of the focus ring. They fit into those of a field by default.
  final BorderRadius? borderRadius;

  /// How wide and high the focus ring is, in the middle of the icon.
  final double ringSize;

  /// Whether the pointer on it is off the field, so that the field's outline
  /// does not answer it. A search bar's clear button is part of the bar.
  final bool besideText;

  const FieldAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color,
    this.dimmed = false,
    this.hoverColor,
    this.focusRingColor,
    this.borderRadius,
    this.ringSize = _height,
    this.besideText = true,
  });

  static const double _iconSize = 16;
  static const double _dimmedOpacity = 0.5;

  /// The icon takes no more room in the line than it is wide, so that the text
  /// ends where it does on the web. A press beside it still counts.
  static const double _height = 24;

  /// The least a mouse can hit, and a finger.
  static const double _mouseTarget = 24;
  static const double _fingerTarget = 44;

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final button = Pressable(
      onPressed: onPressed,
      builder: (context, hovered, focused) => SizedBox(
        width: _iconSize,
        height: _height,
        child: Stack(
          // The ring is wider than the icon, which keeps in line with the
          // field's padding.
          clipBehavior: Clip.none,
          children: [
            if (focused)
              PositionedDirectional(
                top: (_height - ringSize) / 2,
                end: (_iconSize - ringSize) / 2,
                width: ringSize,
                height: ringSize,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius:
                        borderRadius ??
                        BorderRadius.circular(math.max(0, data.radiusSm - 2)),
                    border: Border.all(
                      color: focusRingColor ?? data.colors.ring,
                      width: data.focusRingWidth,
                    ),
                  ),
                ),
              ),
            Center(
              child: Opacity(
                opacity: dimmed ? _dimmedOpacity : 1,
                child: RefractionIcon(
                  icon,
                  size: _iconSize,
                  color: hovered ? hoverColor ?? data.colors.foreground : color,
                  semanticLabel: label,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return TouchArea(
      least: TouchArea.byFinger(context) ? _fingerTarget : _mouseTarget,
      mouse: true,
      child: besideText ? BesideFieldText(child: button) : button,
    );
  }
}
