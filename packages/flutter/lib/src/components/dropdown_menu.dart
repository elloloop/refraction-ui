import 'package:flutter/material.dart';
import '../internal/menu_look.dart';
import '../theme/refraction_component_style.dart';

/// The look of every menu, down to the pixel: [RefractionDropdownMenu],
/// `RefractionContextMenu`, the command palettes, and the lists of a select.
///
/// In a theme's `componentStyles` it changes all of them alike; given to one
/// of them it changes that one. What a field leaves out comes from the theme's
/// tokens.
///
/// ```dart
/// RefractionMenuStyle(
///   borderRadius: BorderRadius.circular(16),
///   padding: const EdgeInsets.all(8),
///   activeBackground: brand.withValues(alpha: 0.1),
///   activeForeground: brand,
/// )
/// ```
class RefractionMenuStyle
    extends RefractionComponentStyle<RefractionMenuStyle> {
  /// The surface.
  final Color? background;

  /// The text of the rows.
  final Color? foreground;

  /// The edge of the surface.
  final Color? borderColor;

  /// The width of the edge.
  final double? borderWidth;

  /// The corners of the surface.
  final BorderRadius? borderRadius;

  /// The shadows under the surface.
  final List<BoxShadow>? shadow;

  /// The room between the edge and the rows.
  final EdgeInsets? padding;

  /// The least height of a row. By default more on a phone, for the finger.
  final double? itemHeight;

  /// The room inside a row.
  final EdgeInsets? itemPadding;

  /// The room between icon, label and shortcut.
  final double? itemGap;

  /// The corners of a row. By default they follow those of the surface.
  final BorderRadius? itemBorderRadius;

  /// The text of a row, on top of the theme's. Its color is [foreground].
  final TextStyle? itemTextStyle;

  /// The fill of the row that the pointer or the keyboard is on.
  final Color? activeBackground;

  /// The text and icon of that row.
  final Color? activeForeground;

  /// The text and icon of an action that cannot be undone.
  final Color? destructiveColor;

  /// The opacity of a row that cannot be chosen.
  final double? disabledOpacity;

  /// The ring inside a row that has the keyboard's focus.
  final Color? focusRingColor;

  /// The icons of the rows.
  final Color? iconColor;

  /// Their size.
  final double? iconSize;

  /// The letters that match a search. By default in the row's own color,
  /// heavier and without a fill.
  final TextStyle? matchStyle;

  /// The heading of a group, on top of the theme's.
  final TextStyle? labelStyle;

  /// The keys at the end of a row, on top of the theme's.
  final TextStyle? shortcutStyle;

  /// The line between groups.
  final Color? separatorColor;

  /// Creates a style. Everything is optional.
  const RefractionMenuStyle({
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.itemHeight,
    this.itemPadding,
    this.itemGap,
    this.itemBorderRadius,
    this.itemTextStyle,
    this.activeBackground,
    this.activeForeground,
    this.destructiveColor,
    this.disabledOpacity,
    this.focusRingColor,
    this.iconColor,
    this.iconSize,
    this.matchStyle,
    this.labelStyle,
    this.shortcutStyle,
    this.separatorColor,
  });

  @override
  RefractionMenuStyle merge(RefractionMenuStyle? other) {
    if (other == null) return this;
    return RefractionMenuStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      itemHeight: itemHeight ?? other.itemHeight,
      itemPadding: itemPadding ?? other.itemPadding,
      itemGap: itemGap ?? other.itemGap,
      itemBorderRadius: itemBorderRadius ?? other.itemBorderRadius,
      itemTextStyle: other.itemTextStyle?.merge(itemTextStyle) ?? itemTextStyle,
      activeBackground: activeBackground ?? other.activeBackground,
      activeForeground: activeForeground ?? other.activeForeground,
      destructiveColor: destructiveColor ?? other.destructiveColor,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      iconColor: iconColor ?? other.iconColor,
      iconSize: iconSize ?? other.iconSize,
      matchStyle: other.matchStyle?.merge(matchStyle) ?? matchStyle,
      labelStyle: other.labelStyle?.merge(labelStyle) ?? labelStyle,
      shortcutStyle: other.shortcutStyle?.merge(shortcutStyle) ?? shortcutStyle,
      separatorColor: separatorColor ?? other.separatorColor,
    );
  }
}

abstract class RefractionDropdownEntry {
  const RefractionDropdownEntry();

  List<Widget> build(BuildContext context);
}

class RefractionDropdownItem extends RefractionDropdownEntry {
  final Widget? icon;
  final String label;
  final String? shortcut;
  final bool disabled;

  /// Marks an action that cannot be undone.
  final bool destructive;
  final VoidCallback? onSelected;

  const RefractionDropdownItem({
    this.icon,
    required this.label,
    this.shortcut,
    this.disabled = false,
    this.destructive = false,
    this.onSelected,
  });

  @override
  List<Widget> build(BuildContext context) => [
    MenuButtonRow(
      label: label,
      icon: icon,
      shortcut: shortcut,
      destructive: destructive,
      onPressed: disabled ? null : onSelected,
    ),
  ];
}

class RefractionDropdownDivider extends RefractionDropdownEntry {
  const RefractionDropdownDivider();

  @override
  List<Widget> build(BuildContext context) => const [MenuSeparator()];
}

class RefractionDropdownGroup extends RefractionDropdownEntry {
  final String label;
  final List<RefractionDropdownEntry> children;

  const RefractionDropdownGroup({required this.label, required this.children});

  @override
  List<Widget> build(BuildContext context) => [
    Builder(
      builder: (context) =>
          MenuHeading(label, inset: MenuLook.of(context).rowInset),
    ),
    ...children.expand((e) => e.build(context)),
  ];
}

class RefractionDropdownSubmenu extends RefractionDropdownEntry {
  final Widget? icon;
  final String label;
  final bool disabled;
  final List<RefractionDropdownEntry> children;

  const RefractionDropdownSubmenu({
    this.icon,
    required this.label,
    this.disabled = false,
    required this.children,
  });

  @override
  List<Widget> build(BuildContext context) => [
    MenuButtonRow(
      label: label,
      icon: icon,
      submenu: disabled
          ? const []
          : children.expand((e) => e.build(context)).toList(),
    ),
  ];
}

class RefractionDropdownMenu extends StatelessWidget {
  final Widget? trigger;

  /// Builds an interactive trigger using the menu's own open/close action.
  /// Supply this instead of [trigger] when the trigger handles its own taps.
  final Widget Function(BuildContext context, VoidCallback toggle)?
  triggerBuilder;
  final List<RefractionDropdownEntry> items;

  /// The least width of the menu.
  final double width;

  /// Where the menu opens, from the bottom start of the trigger. By default a
  /// little below it.
  final AlignmentOffset? alignmentOffset;
  final bool closeOnTriggerTap;

  /// The look of this one menu, before the theme's own menu style.
  final RefractionMenuStyle? style;

  const RefractionDropdownMenu({
    super.key,
    this.trigger,
    this.triggerBuilder,
    required this.items,
    this.width = 220,
    this.alignmentOffset,
    this.closeOnTriggerTap = true,
    this.style,
  }) : assert(
         (trigger == null) != (triggerBuilder == null),
         'Provide exactly one of trigger or triggerBuilder.',
       );

  @override
  Widget build(BuildContext context) {
    final look = MenuLook.of(context, style);

    return MenuStyleScope(
      style: style,
      child: MenuAnchor(
        style: look.menuStyle(width),
        // The surface draws its own shadow, outside of its box.
        clipBehavior: Clip.none,
        // Without this a menu ignores its width.
        crossAxisUnconstrained: false,
        alignmentOffset:
            alignmentOffset?.offset ?? Offset(0, look.theme.spacingXs),
        menuChildren: items.expand((e) => e.build(context)).toList(),
        builder: (context, controller, child) {
          void toggle() {
            if (controller.isOpen) {
              if (closeOnTriggerTap) controller.close();
            } else {
              controller.open();
            }
          }

          return triggerBuilder?.call(context, toggle) ??
              GestureDetector(onTap: toggle, child: trigger);
        },
      ),
    );
  }
}

class AlignmentOffset {
  final Offset offset;
  const AlignmentOffset(this.offset);
}
