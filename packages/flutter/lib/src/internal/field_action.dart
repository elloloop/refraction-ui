import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/refraction_theme.dart';
import 'pressable.dart';

/// A small button at the end of a field, such as the one that shows a password
/// or empties a search.
class FieldAction extends StatelessWidget {
  final IconData icon;

  /// What it does, for a screen reader.
  final String label;

  /// Without it the button is off.
  final VoidCallback? onPressed;

  /// Whether what it turns on is on, for a screen reader. Null for a button that
  /// only does something.
  final bool? toggled;

  /// The icon. It has the color of the icons in the field by default.
  final Color? color;

  /// The icon under the pointer.
  final Color? hoverColor;
  final Color? focusRingColor;

  /// The corners of the focus ring. They fit into those of a field by default.
  final BorderRadius? borderRadius;

  /// How wide and high the focus ring is, in the middle of the icon.
  final double ringSize;

  const FieldAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.toggled,
    this.color,
    this.hoverColor,
    this.focusRingColor,
    this.borderRadius,
    this.ringSize = _height,
  });

  static const double _iconSize = 16;

  /// The area that takes a press is larger than the icon.
  static const double _width = 20;
  static const double _height = 24;

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    return Pressable(
      onPressed: onPressed,
      builder: (context, hovered, focused) => Semantics(
        toggled: toggled,
        child: SizedBox(
          width: _width,
          height: _height,
          child: Stack(
            // The ring is as wide on the side of the frame's edge, where the icon
            // keeps in line with the field's padding.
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
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Icon(
                  icon,
                  size: _iconSize,
                  color: hovered ? hoverColor ?? data.colors.foreground : color,
                  semanticLabel: label,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
