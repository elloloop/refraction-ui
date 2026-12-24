import 'package:flutter/material.dart';
import '../internal/button_colors.dart';
import '../internal/label_tooltip.dart';
import '../internal/pressable.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';

/// How large a [RefractionIconButton] is drawn.
enum RefractionIconButtonSize {
  /// A 28 pixel square with a 14 pixel icon.
  xs(28, 14),

  /// A 32 pixel square with a 16 pixel icon.
  sm(32, 16),

  /// A 36 pixel square with a 16 pixel icon.
  md(36, 16);

  const RefractionIconButtonSize(this.dimension, this.iconSize);

  /// The width and height of the square.
  final double dimension;

  /// The size of the icon unless the button is given another.
  final double iconSize;
}

/// A button that is only an icon, and always has a name.
///
/// [label] is what a screen reader says and what the tooltip shows, under a
/// mouse, on a long press and while the keyboard's focus is on the button. Give
/// [pressed] to make it a toggle.
///
/// The button takes at least [minTapTarget] in both directions, 44 pixels
/// unless told otherwise, so that a finger can hit it however small it is drawn.
///
/// ```dart
/// RefractionIconButton(
///   icon: const Icon(Icons.format_bold),
///   label: 'Bold',
///   pressed: isBold,
///   onPressed: toggleBold,
/// )
/// ```
///
/// See also:
///
///  * [RefractionButton], a button with text.
class RefractionIconButton extends StatelessWidget {
  /// The icon. An [Icon] takes its size and colour from the button.
  final Widget icon;

  /// The button's name: what a screen reader says, and the tooltip.
  final String label;

  /// What a press does. Without it the button is disabled.
  final VoidCallback? onPressed;

  /// The button's colours.
  final RefractionButtonVariant variant;

  /// How large the button is drawn.
  final RefractionIconButtonSize size;

  /// The icon's size. Defaults to the one of [size].
  final double? iconSize;

  /// The least width and height that answer to a press.
  final double minTapTarget;

  /// Whether a toggle is on. Leave it out for a button that is not a toggle.
  ///
  /// Only [RefractionButtonVariant.ghost] is drawn differently while on. For
  /// another look, change [variant] with the state.
  final bool? pressed;

  /// Whether [label] shows as a tooltip.
  final bool showTooltip;

  /// Creates a button that is only an icon.
  const RefractionIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.variant = RefractionButtonVariant.ghost,
    this.size = RefractionIconButtonSize.md,
    this.iconSize,
    this.minTapTarget = 44,
    this.pressed,
    this.showTooltip = true,
  }) : assert(label != '', 'an icon needs a label to have a name'),
       assert(iconSize == null || iconSize > 0, 'iconSize must be more than 0'),
       assert(minTapTarget >= 0, 'minTapTarget must not be negative');

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final enabled = onPressed != null;
    final filled = pressed == true && variant == RefractionButtonVariant.ghost;

    return LabelTooltip(
      label: label,
      enabled: showTooltip && enabled,
      child: Pressable(
        onPressed: onPressed,
        builder: (context, hovered, focused) {
          final colors = buttonColors(
            variant,
            theme.colors,
            hovered: hovered || filled,
            enabled: enabled,
          );
          final border = focused
              ? Border.all(color: theme.colors.ring, width: 2)
              : filled
              // An outline as well as the fill, so that colour is not the
              // only sign of a toggle that is on.
              ? Border.all(color: theme.colors.mutedForeground)
              : colors.border == null
              ? null
              : Border.all(color: colors.border!);
          return Semantics(
            label: label,
            toggled: pressed,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: minTapTarget,
                minHeight: minTapTarget,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Container(
                  width: size.dimension,
                  height: size.dimension,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.background,
                    borderRadius: BorderRadius.circular(theme.radiusMd),
                    border: border,
                  ),
                  child: ExcludeSemantics(
                    child: IconTheme.merge(
                      data: IconThemeData(
                        size: iconSize ?? size.iconSize,
                        color: colors.foreground,
                      ),
                      child: icon,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
