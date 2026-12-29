import 'package:flutter/material.dart';

import '../internal/name_text.dart';
import '../internal/label_tooltip.dart';
import '../internal/link_address.dart';
import '../internal/nav_look.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'badge.dart';

/// The look of every navigation entry: of [RefractionNavItem], the sidebar,
/// the navbar, and the mobile, bottom and adaptive tab nav.
///
/// Given to `RefractionThemeData.componentStyles` it holds for all of them;
/// each also takes one of its own, as `entry` of its style. What a field leaves
/// out comes from the theme's tokens.
class RefractionNavStyle extends RefractionComponentStyle<RefractionNavStyle> {
  /// The text and icon at rest.
  final Color? foreground;

  /// The text and icon under the pointer.
  final Color? hoverForeground;

  /// The text and icon of the current entry.
  final Color? selectedForeground;

  /// The fill under the pointer.
  final Color? hoverBackground;

  /// The fill while it is pressed.
  final Color? pressedBackground;

  /// The fill of the current entry.
  final Color? selectedBackground;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The ring inside the entry that has the keyboard's focus.
  final Color? focusRingColor;

  /// The width of that ring. Zero leaves it out.
  final double? focusRingWidth;

  /// The size of an icon that has none of its own, in every navigation that
  /// sets none.
  final double? iconSize;

  /// How long a change of colour takes.
  final Duration? duration;

  /// The text, on top of the theme's. Its color is one of the foregrounds.
  final TextStyle? textStyle;

  /// What the current entry adds to [textStyle].
  final TextStyle? selectedTextStyle;

  /// Creates a style. Everything is optional.
  const RefractionNavStyle({
    this.foreground,
    this.hoverForeground,
    this.selectedForeground,
    this.hoverBackground,
    this.pressedBackground,
    this.selectedBackground,
    this.borderRadius,
    this.focusRingColor,
    this.focusRingWidth,
    this.iconSize,
    this.duration,
    this.textStyle,
    this.selectedTextStyle,
  });

  @override
  RefractionNavStyle merge(RefractionNavStyle? other) {
    if (other == null) return this;
    return RefractionNavStyle(
      foreground: foreground ?? other.foreground,
      hoverForeground: hoverForeground ?? other.hoverForeground,
      selectedForeground: selectedForeground ?? other.selectedForeground,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      pressedBackground: pressedBackground ?? other.pressedBackground,
      selectedBackground: selectedBackground ?? other.selectedBackground,
      borderRadius: borderRadius ?? other.borderRadius,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      focusRingWidth: focusRingWidth ?? other.focusRingWidth,
      iconSize: iconSize ?? other.iconSize,
      duration: duration ?? other.duration,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      selectedTextStyle:
          other.selectedTextStyle?.merge(selectedTextStyle) ??
          selectedTextStyle,
    );
  }
}

/// The look of a [RefractionNavItem]. What a field leaves out comes from the
/// theme's tokens.
class RefractionNavItemStyle
    extends RefractionComponentStyle<RefractionNavItemStyle> {
  /// The colours, corners and text, which every navigation entry has.
  final RefractionNavStyle? entry;

  /// The least height; also the side of a collapsed item.
  final double? height;

  /// The room around the content.
  final EdgeInsetsGeometry? padding;

  /// The room between the icon, the label and the count.
  final double? gap;

  /// The size of an icon that has none of its own.
  final double? iconSize;

  /// The colour of the bar at the start of the current item.
  final Color? indicatorColor;

  /// The width of that bar. Zero leaves it out.
  final double? indicatorWidth;

  /// The old name of [indicatorColor].
  @Deprecated('Use indicatorColor')
  final Color? barColor;

  /// The old name of [indicatorWidth].
  @Deprecated('Use indicatorWidth')
  final double? barWidth;

  /// The count, on top of the look of every badge.
  final RefractionBadgeStyle? badge;

  /// What a collapsed item lies on: the edge that keeps its count apart from
  /// the icon.
  final Color? surface;

  /// The opacity of an item that cannot be pressed.
  final double? disabledOpacity;

  /// Creates a style. Everything is optional.
  const RefractionNavItemStyle({
    this.entry,
    this.height,
    this.padding,
    this.gap,
    this.iconSize,
    this.indicatorColor,
    this.indicatorWidth,
    @Deprecated('Use indicatorColor') this.barColor,
    @Deprecated('Use indicatorWidth') this.barWidth,
    this.badge,
    this.surface,
    this.disabledOpacity,
  });

  Color? get _indicatorColor => indicatorColor ?? barColor;
  double? get _indicatorWidth => indicatorWidth ?? barWidth;

  @override
  RefractionNavItemStyle merge(RefractionNavItemStyle? other) {
    if (other == null) return this;
    return RefractionNavItemStyle(
      entry: entry?.merge(other.entry) ?? other.entry,
      height: height ?? other.height,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      iconSize: iconSize ?? other.iconSize,
      indicatorColor: _indicatorColor ?? other._indicatorColor,
      indicatorWidth: _indicatorWidth ?? other._indicatorWidth,
      badge: badge?.merge(other.badge) ?? other.badge,
      surface: surface ?? other.surface,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
    );
  }
}

/// Words the count of a [RefractionNavItem] for a screen reader.
///
/// It gets the count and the text of the badge, which is capped ("99+").
typedef RefractionNavCountLabel = String Function(int count, String display);

/// One destination of a sidebar or a rail, with an optional count of what
/// waits there.
///
/// A screen reader hears one name with the count in it: "Chats, 2 unread".
/// When [collapsed], only the icon is drawn: the count moves to its corner and
/// the label into a tooltip.
///
/// ```dart
/// RefractionNavItem(
///   label: 'Chats',
///   icon: const Icon(Icons.chat_bubble_outline),
///   activeIcon: const Icon(Icons.chat_bubble),
///   count: unread,
///   selected: page == Page.chats,
///   onTap: openChats,
/// )
/// ```
class RefractionNavItem extends StatelessWidget {
  /// The destination's name; the tooltip when [collapsed].
  final String label;

  /// The icon before the label, or alone when [collapsed].
  final Widget? icon;

  /// The icon while [selected]. Defaults to [icon].
  final Widget? activeIcon;

  /// How many things wait there. Zero or less draws no badge.
  final int count;

  /// The largest count that is written out; above it the badge reads "99+".
  /// Less than 1 is taken as 99.
  final int maxCount;

  /// Whether this is where the person is now.
  final bool selected;

  /// Draws only the icon, for a narrow rail.
  final bool collapsed;

  /// What a press does. Without it, and without an [href] that a browser can
  /// follow, the item is disabled.
  final VoidCallback? onTap;

  /// The address of the page the item leads to: a screen reader then says
  /// "link", and in a browser it can be opened in a new tab.
  final String? href;

  /// Replaces the whole name that a screen reader says.
  final String? semanticLabel;

  /// Words the count for a screen reader. Defaults to "2 unread".
  final RefractionNavCountLabel countLabel;

  /// A mark that something is live there, such as a [RefractionLiveDot].
  /// Say what it means in [semanticLabel]: a screen reader does not reach it.
  final Widget? liveDot;

  /// The look of this one item. What it leaves out comes from the
  /// [RefractionNavItemStyle] of the theme, and then from its tokens.
  final RefractionNavItemStyle? style;

  /// Creates one destination.
  const RefractionNavItem({
    super.key,
    required this.label,
    required this.onTap,
    this.href,
    this.icon,
    this.activeIcon,
    this.count = 0,
    this.maxCount = 99,
    this.selected = false,
    this.collapsed = false,
    this.semanticLabel,
    this.countLabel = navUnread,
    this.liveDot,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final look = NavLook.of(
      context,
      own: style?.entry,
      iconSize: style?.iconSize,
    );
    final height = style?.height ?? theme.controlHeightLg;
    final indicatorWidth = style?._indicatorWidth ?? theme.spacingXs;
    final most = maxCount < 1 ? 99 : maxCount;
    final address = linkAddress(href);
    final enabled = onTap != null || (address != null && linkBrowser != null);
    final name =
        semanticLabel ?? navCountName(label, count, countLabel, max: most);
    final shownIcon = selected ? activeIcon ?? icon : icon;

    final badge = count <= 0
        ? null
        : NavCount(
            navCountText(count, max: most),
            onIcon: collapsed,
            style: style?.badge,
          );

    final round = BorderRadius.circular(theme.radiusPill);

    Widget content(TextStyle text, Color? fill) {
      Widget edged(Widget child, BorderRadius borderRadius) => NavMarkEdge(
        look: look,
        color: fill ?? style?.surface ?? colors.background,
        borderRadius: borderRadius,
        child: child,
      );
      final iconBox = shownIcon == null && !collapsed
          ? null
          : SizedBox.square(
              dimension: look.iconSize,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  if (shownIcon != null) Center(child: shownIcon),
                  if (collapsed && badge != null)
                    PositionedDirectional(
                      top: -theme.spacingSm,
                      start: look.iconSize / 2,
                      child: edged(
                        badge,
                        NavCount.cornersOf(theme, style?.badge),
                      ),
                    ),
                  if (collapsed && liveDot != null)
                    PositionedDirectional(
                      bottom: -theme.spacingXs,
                      end: -theme.spacingXs,
                      child: edged(liveDot!, round),
                    ),
                ],
              ),
            );
      if (collapsed) {
        return SizedBox.square(
          dimension: height,
          child: Center(child: iconBox),
        );
      }
      return ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: Padding(
          padding:
              style?.padding ??
              EdgeInsets.symmetric(
                horizontal: theme.spacingMd,
                vertical: theme.spacingSm,
              ),
          child: Row(
            spacing: style?.gap ?? theme.spacingMd,
            children: [
              ?iconBox,
              Expanded(child: NameText(label, style: text)),
              if (badge != null || liveDot != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: theme.spacingSm,
                  children: [?badge, ?liveDot],
                ),
            ],
          ),
        ),
      );
    }

    return LabelTooltip(
      label: label,
      enabled: collapsed,
      beside: true,
      child: Opacity(
        opacity: enabled ? 1 : style?.disabledOpacity ?? theme.disabledOpacity,
        child: NavEntry(
          look: look,
          selected: selected,
          onPressed: onTap,
          link: href != null,
          linkUrl: address,
          label: name,
          builder: (context, text, fill) => Stack(
            children: [
              content(text, fill),
              if (selected && indicatorWidth > 0)
                PositionedDirectional(
                  start: 0,
                  top: theme.spacingSm,
                  bottom: theme.spacingSm,
                  width: indicatorWidth,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: style?._indicatorColor ?? colors.primary,
                      borderRadius: round,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
