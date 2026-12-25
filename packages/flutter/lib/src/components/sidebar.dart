import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import '../internal/focus_ring.dart';
import '../internal/label_tooltip.dart';
import '../internal/nav_look.dart';
import '../internal/rail_scope.dart';
import '../internal/within_path.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'nav_item.dart';

/// A single navigation entry inside a [SidebarSection].
///
/// Each item maps a human readable [label] and optional [icon] to a route
/// [href] that the host application is responsible for resolving.
class SidebarItem {
  /// Text displayed for this item.
  final String label;

  /// Application route or URL associated with the item.
  ///
  /// Compared against [RefractionSidebar.currentPath] to determine the
  /// active state, which holds on this path and on every one below it, and
  /// forwarded to [RefractionSidebar.onNavigate] on tap.
  final String href;

  /// Optional leading icon rendered next to (or instead of, when collapsed)
  /// the [label]. Without one a collapsed sidebar shows the first letter.
  final Widget? icon;

  /// Creates an immutable description of a sidebar item.
  const SidebarItem({required this.label, required this.href, this.icon});
}

/// A logical grouping of [SidebarItem]s with an optional heading.
///
/// Sections render their [title] above the items in the theme's kicker text and
/// [RefractionColors.mutedForeground]. When the parent [RefractionSidebar] is
/// collapsed, the title is hidden but the items remain visible.
class SidebarSection {
  /// Optional uppercase title rendered above the section's items.
  final String? title;

  /// Items belonging to this section.
  final List<SidebarItem> items;

  /// Creates a section with the given [title] and [items].
  const SidebarSection({this.title, required this.items});
}

/// The look of a [RefractionSidebar]. What a field leaves out comes from the
/// theme's tokens. Its two widths are given to the widget.
class RefractionSidebarStyle
    extends RefractionComponentStyle<RefractionSidebarStyle> {
  /// The colours, corners and text of the items, which every navigation entry
  /// has.
  final RefractionNavStyle? entry;

  /// The fill of the sidebar.
  final Color? background;

  /// The line between the sidebar and the page.
  final Color? borderColor;

  /// The width of that line. Zero leaves it out.
  final double? borderWidth;

  /// The room around the sections.
  final EdgeInsetsGeometry? padding;

  /// The room between two sections.
  final double? sectionSpacing;

  /// The title of a section, on top of the theme's kicker.
  final TextStyle? titleStyle;

  /// The room between two items.
  final double? itemSpacing;

  /// The least height of an item.
  final double? itemHeight;

  /// The room around the content of an item. The titles start on the same line.
  final EdgeInsetsGeometry? itemPadding;

  /// The room between the icon and the label.
  final double? gap;

  /// Creates a style. Everything is optional.
  const RefractionSidebarStyle({
    this.entry,
    this.background,
    this.borderColor,
    this.borderWidth,
    this.padding,
    this.sectionSpacing,
    this.titleStyle,
    this.itemSpacing,
    this.itemHeight,
    this.itemPadding,
    this.gap,
  });

  @override
  RefractionSidebarStyle merge(RefractionSidebarStyle? other) {
    if (other == null) return this;
    return RefractionSidebarStyle(
      entry: entry?.merge(other.entry) ?? other.entry,
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      padding: padding ?? other.padding,
      sectionSpacing: sectionSpacing ?? other.sectionSpacing,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      itemSpacing: itemSpacing ?? other.itemSpacing,
      itemHeight: itemHeight ?? other.itemHeight,
      itemPadding: itemPadding ?? other.itemPadding,
      gap: gap ?? other.gap,
    );
  }
}

/// A vertical navigation rail for app shells, themed with [RefractionTheme].
///
/// `RefractionSidebar` is the Flutter counterpart of the `RefractionSidebar`
/// component from the React and Astro Refraction UI packages
/// (a shadcn-equivalent pattern). It renders a list of [SidebarSection]s
/// and animates between [width] and [collapsedWidth] when [collapsed] flips.
///
/// It fills the height that it is given and scrolls inside it. Where there is no
/// end to the height, such as in a [RefractionSheet], it is as high as its items
/// and what is around it scrolls.
///
/// ```dart
/// RefractionSidebar(
///   currentPath: '/inbox',
///   onNavigate: (href) => router.go(href),
///   sections: const [
///     SidebarSection(
///       title: 'Mail',
///       items: [
///         SidebarItem(label: 'Inbox', href: '/inbox', icon: Icon(Icons.inbox)),
///         SidebarItem(label: 'Drafts', href: '/drafts', icon: Icon(Icons.drafts)),
///       ],
///     ),
///     SidebarSection(
///       title: 'Settings',
///       items: [
///         SidebarItem(label: 'Account', href: '/settings/account', icon: Icon(Icons.person)),
///       ],
///     ),
///   ],
/// );
/// ```
///
/// See also:
///
///  * [SidebarSection] and [SidebarItem], the data types accepted by
///    [sections].
class RefractionSidebar extends StatelessWidget {
  /// The sections to render, in order.
  final List<SidebarSection> sections;

  /// The path of the active route. The item with this path, or one above it, is
  /// the highlighted one.
  final String? currentPath;

  /// When `true`, only icons are shown and the rail shrinks to
  /// [collapsedWidth]. In a [RefractionAppShell] whose left sidebar is
  /// collapsed that happens without it.
  final bool collapsed;

  /// Called with [SidebarItem.href] when the user taps any entry. Without it
  /// the entries are inert.
  final ValueChanged<String>? onNavigate;

  /// Width in logical pixels when expanded. Defaults to `280`.
  final double width;

  /// Width in logical pixels when [collapsed] is `true`. Defaults to `72`.
  final double collapsedWidth;

  /// The look of this one sidebar. What it leaves out comes from the
  /// [RefractionSidebarStyle] of the theme, and then from its tokens.
  final RefractionSidebarStyle? style;

  /// Creates a sidebar with the supplied [sections].
  const RefractionSidebar({
    super.key,
    this.sections = const [],
    this.currentPath,
    this.collapsed = false,
    this.onNavigate,
    this.width = 280.0,
    this.collapsedWidth = 72.0,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final look = NavLook.of(context, style?.entry);
    final line = style?.borderWidth ?? math.max(1.0, theme.borderWidth);
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final collapsed = this.collapsed || RailScope.of(context);

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final full = constraints.constrainWidth(
            collapsed ? collapsedWidth : width,
          );
          final endless = !constraints.hasBoundedHeight;
          return AnimatedContainer(
            duration: motionOf(context),
            curve: theme.motionCurve,
            width: full,
            decoration: BoxDecoration(
              color: style?.background ?? theme.colors.card,
              border: line == 0
                  ? null
                  : BorderDirectional(
                      end: BorderSide(
                        color: style?.borderColor ?? theme.colors.border,
                        width: line,
                      ),
                    ),
            ),
            // The items have the room of the final width from the start, so
            // that nothing in them moves or overflows on the way there.
            child: ClipRect(
              child: OverflowBox(
                alignment: AlignmentDirectional.topStart,
                fit: endless ? OverflowBoxFit.deferToChild : OverflowBoxFit.max,
                minWidth: math.max(0, full - line),
                maxWidth: math.max(0, full - line),
                child: SafeArea(
                  left: ltr,
                  right: !ltr,
                  child: ListView.builder(
                    shrinkWrap: endless,
                    primary: endless ? false : null,
                    physics: endless
                        ? const NeverScrollableScrollPhysics()
                        : null,
                    padding: style?.padding ?? EdgeInsets.all(theme.spacingMd),
                    itemCount: sections.length,
                    itemBuilder: (context, index) => Padding(
                      padding: EdgeInsets.only(
                        top: index == 0
                            ? 0
                            : style?.sectionSpacing ?? theme.spacingXl,
                      ),
                      child: _section(
                        context,
                        sections[index],
                        look,
                        style,
                        collapsed: collapsed,
                      ),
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

  Widget _section(
    BuildContext context,
    SidebarSection section,
    NavLook look,
    RefractionSidebarStyle? style, {
    required bool collapsed,
  }) {
    final theme = context.refractionTheme;
    final inset =
        (style?.itemPadding ??
                EdgeInsets.symmetric(
                  horizontal: theme.spacingMd,
                  vertical: theme.spacingSm,
                ))
            .resolve(Directionality.of(context));
    final title = section.title;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: style?.itemSpacing ?? theme.spacingXs / 2,
      children: [
        if (title != null && !collapsed)
          Padding(
            padding: EdgeInsets.fromLTRB(
              inset.left,
              theme.spacingXs,
              inset.right,
              theme.spacingXs,
            ),
            child: Semantics(
              header: true,
              child: Text(
                title.toUpperCase(),
                semanticsLabel: title,
                style: theme.resolvedTypography.kicker
                    .copyWith(color: theme.colors.mutedForeground)
                    .merge(style?.titleStyle),
              ),
            ),
          ),
        for (final item in section.items)
          _item(context, item, look, style, theme, inset, collapsed: collapsed),
      ],
    );
  }

  Widget _item(
    BuildContext context,
    SidebarItem item,
    NavLook look,
    RefractionSidebarStyle? style,
    RefractionThemeData theme,
    EdgeInsets inset, {
    required bool collapsed,
  }) {
    final icon = item.icon;
    return LabelTooltip(
      label: item.label,
      enabled: collapsed,
      beside: true,
      child: NavEntry(
        look: look,
        link: true,
        selected: isWithinPath(currentPath, item.href),
        label: item.label,
        onPressed: onNavigate == null ? null : () => onNavigate!(item.href),
        builder: (context, text) {
          final iconBox = icon == null
              ? null
              : SizedBox.square(
                  dimension: look.iconSize,
                  child: Center(child: icon),
                );
          return ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: style?.itemHeight ?? theme.controlHeightLg,
            ),
            child: collapsed
                ? Center(
                    heightFactor: 1,
                    child:
                        iconBox ??
                        Text(
                          item.label
                              .trim()
                              .characters
                              .take(1)
                              .toUpperCase()
                              .string,
                          style: text,
                        ),
                  )
                : Padding(
                    padding: inset,
                    child: Row(
                      spacing: style?.gap ?? theme.spacingMd,
                      children: [
                        ?iconBox,
                        Expanded(child: Text(item.label, style: text)),
                      ],
                    ),
                  ),
          );
        },
      ),
    );
  }
}
