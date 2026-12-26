import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../internal/nav_look.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'nav_item.dart';

/// A single item in the [RefractionMobileNav].
class RefractionMobileNavItem<T> {
  /// The label of the navigation item.
  final String label;

  /// The icon of the navigation item.
  final Widget icon;

  /// An optional active icon for the navigation item, used when selected.
  final Widget? activeIcon;

  /// Arbitrary value or identifier for this item (e.g., an enum, index, or route string).
  final T value;

  /// Creates an item.
  const RefractionMobileNavItem({
    required this.label,
    required this.icon,
    this.activeIcon,
    required this.value,
  });
}

/// The look of a [RefractionMobileNav]. What a field leaves out comes from the
/// theme's tokens.
class RefractionMobileNavStyle
    extends RefractionComponentStyle<RefractionMobileNavStyle> {
  /// The colours, corners and text of the items, which every navigation
  /// entry has.
  final RefractionNavStyle? entry;

  /// The fill of the bar.
  final Color? background;

  /// The line between the bar and the page.
  final Color? borderColor;

  /// The width of that line. Zero leaves it out.
  final double? borderWidth;

  /// The shadow of the bar.
  final List<BoxShadow>? shadow;

  /// The room around the items.
  final EdgeInsetsGeometry? padding;

  /// The room between the items.
  final double? spacing;

  /// The least height of an item.
  final double? itemHeight;

  /// Creates a style. Everything is optional.
  const RefractionMobileNavStyle({
    this.entry,
    this.background,
    this.borderColor,
    this.borderWidth,
    this.shadow,
    this.padding,
    this.spacing,
    this.itemHeight,
  });

  @override
  RefractionMobileNavStyle merge(RefractionMobileNavStyle? other) {
    if (other == null) return this;
    return RefractionMobileNavStyle(
      entry: entry?.merge(other.entry) ?? other.entry,
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      spacing: spacing ?? other.spacing,
      itemHeight: itemHeight ?? other.itemHeight,
    );
  }
}

/// A mobile-specific navigation bar (often shown at the bottom or as a specialized header).
/// It accepts navigation items with icons and labels, handles selection state,
/// and triggers callbacks on tap.
class RefractionMobileNav<T> extends StatelessWidget {
  /// The list of items to display in the navigation bar.
  final List<RefractionMobileNavItem<T>> items;

  /// The currently selected value. Determines which item appears active.
  final T? selectedValue;

  /// Callback triggered when an item is tapped.
  final ValueChanged<T>? onSelect;

  /// Whether to show the text labels below the icons. Defaults to true.
  final bool showLabels;

  /// Whether the navigation bar is positioned at the top (e.g., as a header).
  /// If true, the border is drawn at the bottom instead of the top, and safe area is applied at the top.
  final bool isHeader;

  /// The look of this one bar. What it leaves out comes from the
  /// [RefractionMobileNavStyle] of the theme, and then from its tokens.
  final RefractionMobileNavStyle? style;

  /// Creates the bar.
  const RefractionMobileNav({
    super.key,
    required this.items,
    this.selectedValue,
    this.onSelect,
    this.showLabels = true,
    this.isHeader = false,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final look = NavLook.of(context, style?.entry);
    final line = style?.borderWidth ?? math.max(1.0, theme.borderWidth);
    final side = line == 0
        ? BorderSide.none
        : BorderSide(
            color: style?.borderColor ?? theme.colors.border,
            width: line,
          );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: style?.background ?? theme.colors.background,
          border: Border(
            top: isHeader ? BorderSide.none : side,
            bottom: isHeader ? side : BorderSide.none,
          ),
          boxShadow: style?.shadow,
        ),
        child: SafeArea(
          top: isHeader,
          bottom: !isHeader,
          child: Padding(
            padding: style?.padding ?? EdgeInsets.all(theme.spacingXs * 1.5),
            child: Row(
              spacing: style?.spacing ?? theme.spacingXs,
              children: [
                for (final item in items)
                  Expanded(
                    child: NavTabEntry(
                      look: look,
                      label: item.label,
                      showLabel: showLabels,
                      icon: item.value == selectedValue
                          ? item.activeIcon ?? item.icon
                          : item.icon,
                      selected: item.value == selectedValue,
                      minHeight:
                          style?.itemHeight ??
                          (showLabels ? 52 : theme.controlHeightLg),
                      onPressed: () => onSelect?.call(item.value),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
