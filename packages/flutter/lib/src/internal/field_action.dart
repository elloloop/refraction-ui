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

  /// The icon under the pointer. Otherwise it has the colour of the icons in the
  /// field.
  final Color? hoverColor;
  final Color? focusRingColor;

  const FieldAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.hoverColor,
    this.focusRingColor,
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
      builder: (context, hovered, focused) => SizedBox(
        width: _width,
        height: _height,
        child: Stack(
          // The ring is as wide on the side of the frame's edge, where the icon
          // keeps in line with the field's padding.
          clipBehavior: Clip.none,
          children: [
            if (focused)
              PositionedDirectional(
                end: (_iconSize - _height) / 2,
                width: _height,
                height: _height,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(data.radiusSm),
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
                color: hovered ? hoverColor ?? data.colors.foreground : null,
                semanticLabel: label,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
