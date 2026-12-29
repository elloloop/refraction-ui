import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/semantics.dart';

import '../internal/focus_ring.dart';
import '../internal/label_tooltip.dart';
import '../internal/link_address.dart';
import '../internal/nav_look.dart';
import '../internal/pressable.dart';
import '../internal/rail_scope.dart';
import '../internal/theme_measures.dart';
import '../internal/within_path.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'app_shell.dart';
import 'nav_item.dart';
import '../internal/line_icons.dart';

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

  /// The items below this one. One level is drawn, behind a button that shows
  /// and hides it. They show by themselves while the page is one of them. A
  /// collapsed sidebar has no room for them, and the item stands for them.
  final List<SidebarItem> children;

  /// Who sees the item: a person with one of these roles, see
  /// [RefractionSidebar.userRoles]. An item without roles is for everybody.
  final List<String> roles;

  /// Creates an immutable description of a sidebar item.
  const SidebarItem({
    required this.label,
    required this.href,
    this.icon,
    this.children = const [],
    this.roles = const [],
  });
}

/// A logical grouping of [SidebarItem]s with an optional heading.
///
/// Sections render their [title] above the items in capitals. When the parent
/// [RefractionSidebar] is collapsed, the title is hidden but the items remain
/// visible. A section without an item that the person may see is left out.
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

  /// The title of a section, on top of the theme's small text.
  final TextStyle? titleStyle;

  /// The room between two items.
  final double? itemSpacing;

  /// The least height of an item. A finger gets 44 or more.
  final double? itemHeight;

  /// The room around the content of an item. The titles start on the same line.
  final EdgeInsetsGeometry? itemPadding;

  /// The room between the icon and the label.
  final double? gap;

  /// The size of an icon that has none of its own.
  final double? iconSize;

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
    this.iconSize,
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
      iconSize: iconSize ?? other.iconSize,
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
/// In a window narrower than 768 it draws nothing, as there is no room for it
/// beside the page, unless a [RefractionAppShell], a sheet, a dialog or a
/// drawer holds it.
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

  /// The roles of the person, for [SidebarItem.roles].
  final List<String> userRoles;

  /// What a screen reader calls the sidebar.
  final String semanticLabel;

  /// Width in logical pixels when expanded. Defaults to `256`.
  final double width;

  /// Width in logical pixels when [collapsed] is `true`. Defaults to
  /// `64`.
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
    this.userRoles = const [],
    this.semanticLabel = 'Sidebar',
    this.width = 256.0,
    this.collapsedWidth = 64.0,
    this.style,
  });

  /// The narrowest window in which a sidebar stands beside the page.
  static const double _wideFrom = 768;

  static bool _opened(BuildContext context) =>
      RefractionAppShell.layoutOf(context) != null ||
      ModalRoute.of(context) is PopupRoute ||
      context.findAncestorWidgetOfExactType<Drawer>() != null;

  bool _isVisible(SidebarItem item) =>
      item.roles.isEmpty || item.roles.any(userRoles.contains);

  @override
  Widget build(BuildContext context) {
    // A narrow window has no room beside the page. A shell, a sheet, a dialog
    // or a drawer is opened to show the sidebar, so it shows there.
    if (MediaQuery.sizeOf(context).width < _wideFrom && !_opened(context)) {
      return const SizedBox.shrink();
    }
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final byFinger = switch (Theme.of(context).platform) {
      TargetPlatform.android || TargetPlatform.iOS => true,
      _ => false,
    };
    final itemHeight = style?.itemHeight ?? theme.rowHeight;
    final look = _SidebarLook(
      // A sidebar may have a fill of its own, so what lies on it at rest and
      // under the pointer is made of the text colour, and not of the page's
      // muted ones.
      nav: NavLook.of(
        context,
        own: style?.entry,
        iconSize: style?.iconSize,
        surface: RefractionNavStyle(
          foreground: colors.sidebarForeground.withValues(alpha: 0.7),
          hoverForeground: colors.sidebarForeground,
          hoverBackground: colors.sidebarForeground.withValues(alpha: 0.05),
          pressedBackground: colors.sidebarForeground.withValues(alpha: 0.1),
          selectedBackground: colors.sidebarAccent,
          selectedForeground: colors.sidebarAccentForeground,
          focusRingColor: colors.sidebarRing,
        ),
      ),
      style: style,
      inset:
          (style?.itemPadding ??
                  EdgeInsets.symmetric(
                    horizontal: theme.spacingMd,
                    vertical: theme.spacingXs * 1.5,
                  ))
              .resolve(Directionality.of(context)),
      itemHeight: byFinger
          ? math.max(theme.controlHeightLg, itemHeight)
          : itemHeight,
      lineWidth: style?.borderWidth ?? theme.lineWidth,
      lineColor: style?.borderColor ?? colors.sidebarBorder,
      collapsed: collapsed || RailScope.of(context),
    );
    final line = look.lineWidth;
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final shown = [
      for (final section in sections)
        if (section.items.any(_isVisible)) section,
    ];

    return Semantics(
      role: SemanticsRole.navigation,
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final full = constraints.constrainWidth(
            look.collapsed ? collapsedWidth : width,
          );
          final endless = !constraints.hasBoundedHeight;
          return AnimatedContainer(
            duration: motionOf(context),
            curve: theme.motionCurve,
            width: full,
            decoration: BoxDecoration(
              color: style?.background ?? colors.sidebarBackground,
              border: line == 0
                  ? null
                  : BorderDirectional(
                      end: BorderSide(color: look.lineColor, width: line),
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
                    itemCount: shown.length,
                    itemBuilder: (context, index) => Padding(
                      padding: EdgeInsets.only(
                        top: index == 0
                            ? 0
                            : style?.sectionSpacing ?? theme.spacingXl,
                      ),
                      child: _section(context, shown[index], look),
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
    _SidebarLook look,
  ) {
    final theme = context.refractionTheme;
    final caption = theme.resolvedTypography.caption;
    final title = section.title;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null && !look.collapsed)
          Padding(
            padding: EdgeInsets.fromLTRB(
              look.inset.left,
              theme.spacingXs,
              look.inset.right,
              theme.spacingSm,
            ),
            child: Semantics(
              container: true,
              header: true,
              headingLevel: 3,
              child: Text(
                title.toUpperCase(),
                semanticsLabel: title,
                style: caption
                    .copyWith(
                      fontWeight: FontWeight.w600,
                      height: 4 / 3,
                      letterSpacing: (caption.fontSize ?? 12) * 0.05,
                      color: theme.colors.sidebarForeground.withValues(
                        alpha: 0.7,
                      ),
                    )
                    .merge(look.style?.titleStyle),
              ),
            ),
          ),
        _list(
          spacing: look.spacingIn(theme),
          children: [
            for (final (index, item) in section.items.indexed)
              if (_isVisible(item))
                // Two entries may lead to one address.
                _listItem(
                  key: ValueKey((index, item.href)),
                  child: _SidebarEntry(
                    item: item,
                    children: item.children.where(_isVisible).toList(),
                    currentPath: currentPath,
                    onNavigate: onNavigate,
                    look: look,
                  ),
                ),
          ],
        ),
      ],
    );
  }
}

/// Entries one under the other, which a screen reader counts.
Widget _list({required double spacing, required List<Widget> children}) =>
    Semantics(
      role: SemanticsRole.list,
      container: true,
      explicitChildNodes: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing,
        children: children,
      ),
    );

Widget _listItem({Key? key, required Widget child}) => Semantics(
  key: key,
  role: SemanticsRole.listItem,
  container: true,
  explicitChildNodes: true,
  child: child,
);

/// What the entries of one sidebar are drawn with.
class _SidebarLook {
  final NavLook nav;
  final RefractionSidebarStyle? style;

  /// The room around the content of an entry.
  final EdgeInsets inset;

  /// The least height of an entry, for the pointer in use.
  final double itemHeight;

  final double lineWidth;
  final Color lineColor;
  final bool collapsed;

  const _SidebarLook({
    required this.nav,
    required this.style,
    required this.inset,
    required this.itemHeight,
    required this.lineWidth,
    required this.lineColor,
    required this.collapsed,
  });

  double spacingIn(RefractionThemeData theme) =>
      style?.itemSpacing ?? theme.spacingXs / 2;
}

/// One entry, and the entries below it behind a button.
class _SidebarEntry extends StatefulWidget {
  final SidebarItem item;

  /// Those of its children that the person may see.
  final List<SidebarItem> children;
  final String? currentPath;
  final ValueChanged<String>? onNavigate;
  final _SidebarLook look;

  const _SidebarEntry({
    required this.item,
    required this.children,
    required this.currentPath,
    required this.onNavigate,
    required this.look,
  });

  @override
  State<_SidebarEntry> createState() => _SidebarEntryState();
}

class _SidebarEntryState extends State<_SidebarEntry>
    with AutomaticKeepAliveClientMixin {
  static const double _labelLineHeight = 20;

  late bool _open = _isWithin(widget);

  /// A list forgets what is far out of sight, and with it what is open.
  @override
  bool get wantKeepAlive => widget.children.isNotEmpty;

  /// The child that the page is, or lies under: the closest, if there are more.
  static SidebarItem? _currentChild(_SidebarEntry widget) {
    SidebarItem? closest;
    for (final child in widget.children) {
      if (isWithinPath(widget.currentPath, child.href) &&
          (closest == null || child.href.length > closest.href.length)) {
        closest = child;
      }
    }
    return closest;
  }

  static bool _isWithin(_SidebarEntry widget) =>
      isWithinPath(widget.currentPath, widget.item.href) ||
      _currentChild(widget) != null;

  @override
  void didUpdateWidget(_SidebarEntry oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The children show while the page is among them, until the reader hides
    // them.
    if (_isWithin(widget) && !_isWithin(oldWidget)) _open = true;
    updateKeepAlive();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = context.refractionTheme;
    final look = widget.look;
    final nav = look.nav;
    final within = _isWithin(widget);

    // Icons only: the entry stands for its children too.
    if (look.collapsed || widget.children.isEmpty) {
      return _link(context, widget.item, selected: within);
    }

    final currentChild = _currentChild(widget);
    final selected = within && currentChild == null;
    final spacing = look.spacingIn(theme);
    final ltr = Directionality.of(context) == TextDirection.ltr;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing,
      children: [
        Stack(
          fit: StackFit.passthrough,
          children: [
            _link(
              context,
              widget.item,
              selected: selected,
              within: currentChild != null,
              // The words end before the button.
              inset: look.inset.copyWith(
                left: ltr ? null : look.itemHeight,
                right: ltr ? look.itemHeight : null,
              ),
            ),
            PositionedDirectional(
              top: 0,
              bottom: 0,
              end: 0,
              width: look.itemHeight,
              child: _toggle(context, selected: selected),
            ),
          ],
        ),
        if (_open)
          // Along a line from the middle of the icon. The words of the children
          // start where those of the entry do.
          Container(
            margin: EdgeInsetsDirectional.only(
              start:
                  (ltr ? look.inset.left : look.inset.right) + nav.iconSize / 2,
            ),
            padding: EdgeInsetsDirectional.only(
              start: math.max(0, nav.iconSize / 2 - look.lineWidth),
            ),
            decoration: BoxDecoration(
              border: look.lineWidth == 0
                  ? null
                  : BorderDirectional(
                      start: BorderSide(
                        color: look.lineColor,
                        width: look.lineWidth,
                      ),
                    ),
            ),
            child: _list(
              spacing: spacing,
              children: [
                for (final child in widget.children)
                  _listItem(
                    child: _link(
                      context,
                      child,
                      selected: identical(child, currentChild),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  /// The button that shows and hides the children, on the end of the entry's
  /// fill. On the fill of the current entry it has the colour of the words
  /// there.
  Widget _toggle(BuildContext context, {required bool selected}) {
    final nav = widget.look.nav;
    return Pressable(
      onPressed: () => setState(() => _open = !_open),
      builder: (context, hovered, focused) => Semantics(
        label: widget.item.label,
        expanded: _open,
        child: AnimatedContainer(
          duration: nav.durationIn(context),
          curve: nav.theme.motionCurve,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: hovered && !selected
                ? nav.hoverBackground
                : nav.hoverBackground.withValues(alpha: 0),
            borderRadius: nav.borderRadius,
          ),
          foregroundDecoration: focusRing(
            shown: focused,
            color: nav.ringColor,
            width: nav.ringWidth,
            borderRadius: nav.borderRadius,
            gap: -nav.ringWidth,
          ),
          child: AnimatedRotation(
            turns: _open ? 0.5 : 0,
            duration: nav.durationIn(context),
            curve: nav.theme.motionCurve,
            child: RefractionIcon(
              RefractionIcons.chevronDown,
              size: 16,
              color: selected
                  ? nav.selectedForeground
                  : hovered
                  ? nav.hoverForeground
                  : nav.foreground,
            ),
          ),
        ),
      ),
    );
  }

  Widget _link(
    BuildContext context,
    SidebarItem item, {
    required bool selected,
    bool within = false,
    EdgeInsets? inset,
  }) {
    final theme = context.refractionTheme;
    final look = widget.look;
    final icon = item.icon;
    final onNavigate = widget.onNavigate;
    return LabelTooltip(
      label: item.label,
      enabled: look.collapsed,
      beside: true,
      child: NavEntry(
        look: look.nav,
        link: true,
        linkUrl: linkAddress(item.href),
        selected: selected,
        within: within,
        label: item.label,
        onPressed: onNavigate == null ? null : () => onNavigate(item.href),
        builder: (context, entryText, _) {
          // A label that wraps keeps its lines this far apart.
          final text = look.nav.style?.textStyle?.height != null
              ? entryText
              : entryText.copyWith(
                  height:
                      _labelLineHeight /
                      (entryText.fontSize ?? kDefaultFontSize),
                );
          final iconBox = icon == null
              ? null
              : SizedBox.square(
                  dimension: look.nav.iconSize,
                  child: Center(child: icon),
                );
          return ConstrainedBox(
            constraints: BoxConstraints(minHeight: look.itemHeight),
            child: look.collapsed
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
                    padding: inset ?? look.inset,
                    child: Row(
                      spacing: look.style?.gap ?? theme.spacingMd,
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
