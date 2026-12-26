import 'package:flutter/material.dart';

import '../internal/docked_bar.dart';
import '../internal/nav_look.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'badge.dart';
import 'nav_item.dart';

/// One section of an app in a [RefractionAdaptiveTabNav].
@immutable
class RefractionAdaptiveTabItem<T> {
  /// What tells this section from the others.
  final T value;

  /// The name of the section.
  final String label;

  /// Drawn before the name, or above it at the bottom of the screen.
  final Widget? icon;

  /// How many things wait there. Zero or less draws no badge.
  final int count;

  /// Words the count for a screen reader. Defaults to "2 unread".
  final RefractionNavCountLabel countLabel;

  /// Creates a section.
  const RefractionAdaptiveTabItem({
    required this.value,
    required this.label,
    this.icon,
    this.count = 0,
    this.countLabel = navUnread,
  });
}

/// The look of a [RefractionAdaptiveTabNav]. What a field leaves out comes from the
/// theme's tokens.
class RefractionAdaptiveTabNavStyle
    extends RefractionComponentStyle<RefractionAdaptiveTabNavStyle> {
  /// The colours, corners and text of the tabs, which every navigation
  /// entry has.
  final RefractionNavStyle? entry;

  /// The fill of the bar at the bottom of the screen; at the top there is none.
  final Color? background;

  /// The line between the bar and the page.
  final Color? borderColor;

  /// The width of that line. Zero leaves it out.
  final double? borderWidth;

  /// The shadow of the bar.
  final List<BoxShadow>? shadow;

  /// The room around the tabs of the bar at the bottom.
  final EdgeInsetsGeometry? padding;

  /// The room between the tabs.
  final double? spacing;

  /// The least height of a tab.
  final double? tabHeight;

  /// The corners of a tab in a bar at the top. At the bottom of the screen it
  /// has those of [entry].
  final BorderRadius? pillBorderRadius;

  /// The room around the content of a tab in a bar at the top.
  final EdgeInsetsGeometry? pillPadding;

  /// The size of an icon that has none of its own.
  final double? iconSize;

  /// The names in the bar at the bottom, on top of the theme's small text. They
  /// stand under an icon, so the size of [entry] in the theme, which is one for
  /// a row, is not theirs.
  final TextStyle? dockedTextStyle;

  /// The count of a tab, on top of the look of every badge.
  final RefractionBadgeStyle? badge;

  /// Creates a style. Everything is optional.
  const RefractionAdaptiveTabNavStyle({
    this.entry,
    this.background,
    this.borderColor,
    this.borderWidth,
    this.shadow,
    this.padding,
    this.spacing,
    this.tabHeight,
    this.pillBorderRadius,
    this.pillPadding,
    this.iconSize,
    this.dockedTextStyle,
    this.badge,
  });

  @override
  RefractionAdaptiveTabNavStyle merge(RefractionAdaptiveTabNavStyle? other) {
    if (other == null) return this;
    return RefractionAdaptiveTabNavStyle(
      entry: entry?.merge(other.entry) ?? other.entry,
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      spacing: spacing ?? other.spacing,
      tabHeight: tabHeight ?? other.tabHeight,
      pillBorderRadius: pillBorderRadius ?? other.pillBorderRadius,
      pillPadding: pillPadding ?? other.pillPadding,
      iconSize: iconSize ?? other.iconSize,
      dockedTextStyle:
          other.dockedTextStyle?.merge(dockedTextStyle) ?? dockedTextStyle,
      badge: badge?.merge(other.badge) ?? other.badge,
    );
  }
}

/// The navigation between the few main sections of an app: a row of pills in
/// the bar at the top of a wide window, and a tab bar at the bottom of a narrow
/// one.
///
/// It draws itself for the place; the app puts it there with [isDocked]:
///
/// ```dart
/// final docked = RefractionAdaptiveTabNav.isDocked(context);
/// final nav = RefractionAdaptiveTabNav(
///   items: const [
///     RefractionAdaptiveTabItem(value: 'home', label: 'Home'),
///     RefractionAdaptiveTabItem(value: 'search', label: 'Search'),
///   ],
///   active: section,
///   onSelected: open,
/// );
/// return Scaffold(
///   appBar: docked ? null : AppBar(title: nav),
///   bottomNavigationBar: docked ? nav : null,
///   body: ...,
/// );
/// ```
///
/// See also:
///
///  * [RefractionBottomNav], a bar that is always at the bottom.
class RefractionAdaptiveTabNav<T> extends StatelessWidget {
  /// The width of a window from which the navigation is in the bar at the top.
  static const double breakpoint = 768;

  /// The sections, in order. Each has its own value.
  final List<RefractionAdaptiveTabItem<T>> items;

  /// The section on screen, or null when it is none of them.
  final T? active;

  /// Called with the section that the reader chooses.
  final ValueChanged<T> onSelected;

  /// Whether it is drawn for the bottom of the screen. Defaults to [isDocked].
  final bool? docked;

  /// The name of the navigation for a screen reader.
  final String? semanticLabel;

  /// The look of this one navigation. What it leaves out comes from the
  /// [RefractionAdaptiveTabNavStyle] of the theme, and then from its tokens.
  final RefractionAdaptiveTabNavStyle? style;

  /// Creates the navigation between the sections of an app.
  RefractionAdaptiveTabNav({
    super.key,
    required this.items,
    required this.active,
    required this.onSelected,
    this.docked,
    this.semanticLabel = 'Main navigation',
    this.style,
  }) : assert(
         {for (final item in items) item.value}.length == items.length,
         'two items have the same value',
       );

  /// Whether the window is so narrow that the navigation goes to the bottom.
  static bool isDocked(BuildContext context) =>
      MediaQuery.sizeOf(context).width < breakpoint;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final look = NavLook.of(
      context,
      own: style?.entry,
      iconSize: style?.iconSize,
      smallTextStyle: style?.dockedTextStyle,
    );
    final docked = this.docked ?? isDocked(context);
    final line = style?.borderWidth ?? theme.lineWidth;
    final background = style?.background ?? theme.colors.card;
    final tabs = Row(
      mainAxisSize: docked ? MainAxisSize.max : MainAxisSize.min,
      spacing: style?.spacing ?? theme.spacingXs,
      children: [
        for (final item in items)
          docked
              ? Expanded(
                  child: NavTabEntry(
                    look: look,
                    label: item.label,
                    icon: item.icon,
                    count: item.count,
                    countLabel: item.countLabel,
                    badge: style?.badge,
                    surface: background,
                    selected: item.value == active,
                    minHeight: style?.tabHeight ?? theme.controlHeightLg,
                    verticalPadding: theme.spacingXs * 1.5,
                    onPressed: () => onSelected(item.value),
                  ),
                )
              : Flexible(child: _pill(context, item, look, style)),
      ],
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: !docked
          ? tabs
          : DockedBar(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: background,
                  border: line == 0
                      ? null
                      : Border(
                          top: BorderSide(
                            color: style?.borderColor ?? theme.colors.border,
                            width: line,
                          ),
                        ),
                  boxShadow: style?.shadow,
                ),
                child: SafeArea(
                  top: false,
                  minimum: EdgeInsets.only(bottom: theme.spacingMd),
                  child: Padding(
                    padding:
                        style?.padding ??
                        EdgeInsets.fromLTRB(
                          theme.spacingSm,
                          theme.spacingXs * 1.5,
                          theme.spacingSm,
                          0,
                        ),
                    child: tabs,
                  ),
                ),
              ),
            ),
    );
  }

  Widget _pill(
    BuildContext context,
    RefractionAdaptiveTabItem<T> item,
    NavLook look,
    RefractionAdaptiveTabNavStyle? style,
  ) {
    final theme = context.refractionTheme;
    return NavEntry(
      look: look,
      selected: item.value == active,
      onPressed: () => onSelected(item.value),
      label: navCountName(item.label, item.count, item.countLabel),
      borderRadius:
          style?.pillBorderRadius ?? BorderRadius.circular(theme.radiusPill),
      builder: (context, text, _) => ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: style?.tabHeight ?? theme.controlHeightLg,
        ),
        child: Padding(
          padding:
              style?.pillPadding ??
              EdgeInsets.symmetric(horizontal: theme.spacingLg),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: theme.spacingSm,
            children: [
              ?item.icon,
              Flexible(
                child: NavLabel(look: look, label: item.label, style: text),
              ),
              if (item.count > 0)
                NavCount(
                  navCountText(item.count),
                  onIcon: false,
                  style: style?.badge,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
