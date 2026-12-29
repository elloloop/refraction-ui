import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/link_address.dart';
import '../internal/nav_look.dart';
import '../internal/theme_measures.dart';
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

  /// The address of the page the item leads to: a screen reader then says
  /// "link", and in a browser it can be opened in a new tab.
  final String? href;

  /// How many things wait there, in a badge on the icon. Zero or less draws no
  /// badge; above 99 it reads "99+".
  final int count;

  /// Words the count for a screen reader. Defaults to "3 unread".
  final RefractionNavCountLabel countLabel;

  /// Creates an item.
  const RefractionMobileNavItem({
    required this.label,
    required this.icon,
    this.activeIcon,
    required this.value,
    this.href,
    this.count = 0,
    this.countLabel = navUnread,
  });
}

/// The look of a [RefractionMobileNavMenu], and of a [RefractionMobileNav].
/// What a field leaves out comes from the theme's tokens.
class RefractionMobileNavStyle
    extends RefractionComponentStyle<RefractionMobileNavStyle> {
  /// The colours, corners and text of the links and items, which every
  /// navigation entry has.
  final RefractionNavStyle? entry;

  /// The fill of the panel or the bar.
  final Color? background;

  /// The button that opens a menu, and what is not a link in its panel.
  final Color? foreground;

  /// The line between the panel or the bar and the page.
  final Color? borderColor;

  /// The width of that line. Zero leaves it out.
  final double? borderWidth;

  /// The shadow of the bar. A panel has none.
  final List<BoxShadow>? shadow;

  /// The room around the links or items.
  final EdgeInsetsGeometry? padding;

  /// The room between the items of a bar.
  final double? spacing;

  /// The least height of an item of a bar.
  final double? itemHeight;

  /// How long a panel takes to open and to close.
  final Duration? duration;

  /// The least height of a link in a panel.
  final double? linkHeight;

  /// The room around the icon and the text of a link in a panel.
  final EdgeInsetsGeometry? linkPadding;

  /// The room between the icon and the text of a link in a panel.
  final double? linkGap;

  /// The least width and height of the button that opens a menu.
  final double? triggerSize;

  /// The corners of that button.
  final BorderRadius? triggerBorderRadius;

  /// The fill of that button under the pointer.
  final Color? triggerHoverBackground;

  /// Its icon under the pointer.
  final Color? triggerHoverForeground;

  /// Creates a style. Everything is optional.
  const RefractionMobileNavStyle({
    this.entry,
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.shadow,
    this.padding,
    this.spacing,
    this.itemHeight,
    this.duration,
    this.linkHeight,
    this.linkPadding,
    this.linkGap,
    this.triggerSize,
    this.triggerBorderRadius,
    this.triggerHoverBackground,
    this.triggerHoverForeground,
  });

  @override
  RefractionMobileNavStyle merge(RefractionMobileNavStyle? other) {
    if (other == null) return this;
    return RefractionMobileNavStyle(
      entry: entry?.merge(other.entry) ?? other.entry,
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      spacing: spacing ?? other.spacing,
      itemHeight: itemHeight ?? other.itemHeight,
      duration: duration ?? other.duration,
      linkHeight: linkHeight ?? other.linkHeight,
      linkPadding: linkPadding ?? other.linkPadding,
      linkGap: linkGap ?? other.linkGap,
      triggerSize: triggerSize ?? other.triggerSize,
      triggerBorderRadius: triggerBorderRadius ?? other.triggerBorderRadius,
      triggerHoverBackground:
          triggerHoverBackground ?? other.triggerHoverBackground,
      triggerHoverForeground:
          triggerHoverForeground ?? other.triggerHoverForeground,
    );
  }
}

/// A mobile-specific navigation bar (often shown at the bottom or as a specialized header).
/// It accepts navigation items with icons and labels, handles selection state,
/// and triggers callbacks on tap.
///
/// See also:
///
///  * [RefractionBottomNav], such a bar for the bottom of the window whose
///    entries are paths and can have a count. It is the one on the web as well.
///  * [RefractionMobileNavMenu], a button and the panel of links it opens, which
///    is what the web calls a mobile nav.
class RefractionMobileNav<T> extends StatelessWidget {
  /// The list of items to display in the navigation bar.
  final List<RefractionMobileNavItem<T>> items;

  /// The currently selected value. Determines which item appears active.
  final T? selectedValue;

  /// Callback triggered when an item is tapped. Without it the items answer
  /// nothing.
  final ValueChanged<T>? onSelect;

  /// Whether to show the text labels below the icons. Defaults to true.
  final bool showLabels;

  /// Whether the navigation bar is positioned at the top (e.g., as a header).
  /// If true, the border is drawn at the bottom instead of the top, and safe area is applied at the top.
  final bool isHeader;

  /// The name of the bar for a screen reader.
  final String semanticLabel;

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
    this.semanticLabel = 'Main navigation',
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final look = NavLook.of(context, own: style?.entry);
    final line = style?.borderWidth ?? theme.lineWidth;
    final side = line == 0
        ? BorderSide.none
        : BorderSide(
            color: style?.borderColor ?? theme.colors.border,
            width: line,
          );
    final background = style?.background ?? theme.colors.background;
    return Semantics(
      role: SemanticsRole.navigation,
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      // A Container keeps room for its line, so the items stand clear of it.
      child: Container(
        decoration: BoxDecoration(
          color: background,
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
                      minHeight: style?.itemHeight ?? 52,
                      count: item.count,
                      countLabel: item.countLabel,
                      surface: background,
                      link: item.href != null,
                      linkUrl: linkAddress(item.href),
                      onPressed: onSelect == null
                          ? null
                          : () => onSelect!(item.value),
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
