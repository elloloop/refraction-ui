import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/docked_bar.dart';
import '../internal/link_address.dart';
import '../internal/nav_look.dart';
import '../internal/theme_measures.dart';
import '../internal/within_path.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'badge.dart';
import 'nav_item.dart';

/// Describes a single tab inside [RefractionBottomNav].
///
/// A [NavTab] is a passive data record; activation state and navigation are
/// driven by [RefractionBottomNav.currentPath] and
/// [RefractionBottomNav.onNavigate].
class NavTab {
  /// Text label displayed beneath the icon.
  final String label;

  /// Identifier reported through [RefractionBottomNav.onNavigate] when the
  /// tab is tapped, and compared against
  /// [RefractionBottomNav.currentPath] to decide whether the tab is active:
  /// on this path and on every one below it.
  ///
  /// Typically a route path such as `'/home'`, but any unique string works.
  final String href;

  /// Icon displayed in the inactive state.
  final Widget? icon;

  /// Optional icon displayed when the tab is the current selection.
  ///
  /// Falls back to [icon] if not provided.
  final Widget? activeIcon;

  /// How many things wait there. Zero or less draws no badge.
  final int count;

  /// Words the count for a screen reader. Defaults to "2 unread".
  final RefractionNavCountLabel countLabel;

  /// Creates a [NavTab].
  const NavTab({
    required this.label,
    required this.href,
    this.icon,
    this.activeIcon,
    this.count = 0,
    this.countLabel = navUnread,
  });
}

/// The look of a [RefractionBottomNav]. What a field leaves out comes from the
/// theme's tokens.
class RefractionBottomNavStyle
    extends RefractionComponentStyle<RefractionBottomNavStyle> {
  /// The colours, corners and text of the tabs, which every navigation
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

  /// The room around the tabs.
  final EdgeInsetsGeometry? padding;

  /// The room between the tabs.
  final double? spacing;

  /// The least height of a tab.
  final double? tabHeight;

  /// The size of an icon that has none of its own.
  final double? iconSize;

  /// The names, on top of the theme's small text. They stand under an icon, so
  /// the size of [entry] in the theme, which is one for a row, is not theirs.
  final TextStyle? textStyle;

  /// The count of a tab, on top of the look of every badge.
  final RefractionBadgeStyle? badge;

  /// Creates a style. Everything is optional.
  const RefractionBottomNavStyle({
    this.entry,
    this.background,
    this.borderColor,
    this.borderWidth,
    this.shadow,
    this.padding,
    this.spacing,
    this.tabHeight,
    this.iconSize,
    this.textStyle,
    this.badge,
  });

  @override
  RefractionBottomNavStyle merge(RefractionBottomNavStyle? other) {
    if (other == null) return this;
    return RefractionBottomNavStyle(
      entry: entry?.merge(other.entry) ?? other.entry,
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      spacing: spacing ?? other.spacing,
      tabHeight: tabHeight ?? other.tabHeight,
      iconSize: iconSize ?? other.iconSize,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      badge: badge?.merge(other.badge) ?? other.badge,
    );
  }
}

/// A bottom navigation bar with up to a handful of [NavTab]s.
///
/// Each tab shows an optional icon and label. The tab whose
/// [NavTab.href] is [currentPath], or above it, is drawn as the current entry
/// of every navigation: see [RefractionNavStyle].
///
/// ```dart
/// RefractionBottomNav(
///   currentPath: '/home',
///   onNavigate: (href) => router.go(href),
///   tabs: const [
///     NavTab(label: 'Home', href: '/home', icon: Icon(Icons.home)),
///     NavTab(label: 'Search', href: '/search', icon: Icon(Icons.search)),
///     NavTab(label: 'Profile', href: '/profile', icon: Icon(Icons.person)),
///   ],
/// )
/// ```
///
/// The bar respects the bottom [SafeArea]. For a top-of-screen nav, see the
/// `RefractionNavbar` widget (in `navbar.dart`).
class RefractionBottomNav extends StatelessWidget {
  /// Tabs displayed left-to-right, one per [NavTab]. Defaults to empty.
  final List<NavTab> tabs;

  /// The currently active route. The tab whose [NavTab.href] is this path or
  /// one above it is rendered in the active style: `/orders/42` marks
  /// `/orders`.
  final String? currentPath;

  /// Called with the tapped tab's [NavTab.href] when the user selects a tab.
  ///
  /// Apps typically wire this to their router. Without it the tabs answer
  /// nothing.
  final ValueChanged<String>? onNavigate;

  /// Whether the names are drawn below the icons. A screen reader says them all
  /// the same, and a tab without an icon keeps its name.
  final bool showLabels;

  /// Whether the bar is a header, at the top of the window: its line is below
  /// it, and it keeps clear of the top of the screen.
  final bool isHeader;

  /// What a screen reader calls the bar.
  final String semanticLabel;

  /// The look of this one bar. What it leaves out comes from the
  /// [RefractionBottomNavStyle] of the theme, and then from its tokens.
  final RefractionBottomNavStyle? style;

  /// Creates a [RefractionBottomNav].
  const RefractionBottomNav({
    super.key,
    this.tabs = const [],
    this.currentPath,
    this.onNavigate,
    this.showLabels = true,
    this.isHeader = false,
    this.semanticLabel = 'Main navigation',
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final look = NavLook.of(
      context,
      own: style?.entry,
      iconSize: style?.iconSize,
      smallTextStyle: style?.textStyle,
    );
    final onNavigate = this.onNavigate;
    final line = style?.borderWidth ?? theme.lineWidth;
    final background = style?.background ?? theme.colors.background;

    Widget entry(NavTab tab) {
      final selected = isWithinPath(currentPath, tab.href);
      return NavTabEntry(
        look: look,
        label: tab.label,
        icon: selected ? tab.activeIcon ?? tab.icon : tab.icon,
        count: tab.count,
        countLabel: tab.countLabel,
        badge: style?.badge,
        surface: background,
        selected: selected,
        minHeight: style?.tabHeight ?? 52,
        showLabel: showLabels || tab.icon == null,
        link: true,
        linkUrl: linkAddress(tab.href),
        onPressed: onNavigate == null ? null : () => onNavigate(tab.href),
      );
    }

    final side = BorderSide(
      color: style?.borderColor ?? theme.colors.border,
      width: line,
    );
    return DockedBar(
      child: Semantics(
        role: SemanticsRole.navigation,
        container: true,
        explicitChildNodes: true,
        label: semanticLabel,
        // A Container keeps room for its line, so the tabs stand below it.
        child: Container(
          decoration: BoxDecoration(
            color: background,
            border: line == 0
                ? null
                : Border(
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
                children: [for (final tab in tabs) Expanded(child: entry(tab))],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
