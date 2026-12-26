import 'package:flutter/material.dart';

import '../theme/refraction_theme.dart';
import 'tooltip_host.dart';
import 'tooltip_look.dart';

/// Shows the name of a control that has no visible text: under a mouse, on a
/// long press, and while the keyboard's focus is on it. Escape hides it.
///
/// For the package's own widgets. A screen reader does not hear it, because the
/// control already has the same name.
class LabelTooltip extends StatelessWidget {
  final String label;

  /// Turns the tooltip off without rebuilding [child], which would lose its
  /// focus.
  final bool enabled;

  /// Opens the tooltip after the end of [child] instead of above it.
  final bool beside;

  /// Stands after the label in the tooltip, such as the keys that do the same.
  final Widget? trailing;

  final Widget child;

  const LabelTooltip({
    super.key,
    required this.label,
    required this.child,
    this.enabled = true,
    this.beside = false,
    this.trailing,
  });

  static const double _gap = 8;

  /// Centred on the control's height, after its end, inside the window.
  Offset _beside(TooltipPositionContext position, TextDirection direction) {
    final half = position.targetSize.width / 2 + _gap;
    final x = direction == TextDirection.ltr
        ? position.target.dx + half
        : position.target.dx - half - position.tooltipSize.width;
    final y = position.target.dy - position.tooltipSize.height / 2;
    final room = position.overlaySize - position.tooltipSize as Offset;
    return Offset(
      x.clamp(0, room.dx < 0 ? 0 : room.dx),
      y.clamp(0, room.dy < 0 ? 0 : room.dy),
    );
  }

  @override
  Widget build(BuildContext context) {
    final look = TooltipLook.of(context);
    final direction = Directionality.of(context);
    return TooltipHost(
      look: look,
      enabled: enabled,
      message: trailing == null ? label : null,
      richMessage: trailing == null
          ? null
          : TextSpan(
              text: label,
              children: [
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: _gap),
                    child: trailing,
                  ),
                ),
              ],
            ),
      textStyle: context.refractionTheme.textStyle.merge(look.textStyle),
      position: beside ? (position) => _beside(position, direction) : null,
      child: child,
    );
  }
}
