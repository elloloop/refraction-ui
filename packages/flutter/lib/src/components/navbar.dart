import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../internal/at_most_wide.dart';
import '../internal/nav_look.dart';
import '../internal/rise_in.dart';
import '../internal/within_path.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';
import 'icon_button.dart';
import 'nav_item.dart';

/// A single entry shown inside a [RefractionNavbar].
///
/// Each link maps a human readable [label] to a route [href] that the host
/// application is responsible for resolving. An optional [icon] can be shown
/// alongside the label for richer presentations.
///
/// ```dart
/// const NavLink(label: 'Docs', href: '/docs', icon: Icons.menu_book);
/// ```
class NavLink {
  /// Text shown inside the navbar for this link.
  final String label;

  /// Application route or URL associated with the link.
  ///
  /// The navbar passes this value to [RefractionNavbar.onNavigate] when the
  /// user taps the link and is also compared against
  /// [RefractionNavbar.currentPath] to derive the active state: the link is
  /// active on this path and on every one below it.
  final String href;

  /// Optional leading icon rendered next to the [label].
  final IconData? icon;

  /// Creates an immutable description of a navbar link.
  const NavLink({required this.label, required this.href, this.icon});
}

/// The look of a [RefractionNavbar]. What a field leaves out comes from the
/// theme's tokens.
class RefractionNavbarStyle
    extends RefractionComponentStyle<RefractionNavbarStyle> {
  /// The colours, corners and text of the links, which every navigation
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

  /// The room around the links.
  final EdgeInsetsGeometry? padding;

  /// The room between the links.
  final double? spacing;

  /// The least height of a link.
  final double? linkHeight;

  /// The room around the text of a link.
  final EdgeInsetsGeometry? linkPadding;

  /// The height of the bar. In a [Scaffold.appBar] it has to be on the widget: the
  /// scaffold asks the bar for its height before there is a theme.
  final double? height;

  /// The widest that the content of the bar gets, its [padding] included. It
  /// stays in the middle, and the bar as wide as its place. Without it the
  /// content is as wide as the bar.
  final double? maxWidth;

  /// The fill of the menu that holds the links in a narrow window. Defaults to
  /// that of the bar.
  final Color? menuBackground;

  /// The room around the links of that menu.
  final EdgeInsetsGeometry? menuPadding;

  /// The least height of a link in that menu.
  final double? menuLinkHeight;

  /// Creates a style. Everything is optional.
  const RefractionNavbarStyle({
    this.entry,
    this.background,
    this.borderColor,
    this.borderWidth,
    this.shadow,
    this.padding,
    this.spacing,
    this.linkHeight,
    this.linkPadding,
    this.height,
    this.maxWidth,
    this.menuBackground,
    this.menuPadding,
    this.menuLinkHeight,
  });

  @override
  RefractionNavbarStyle merge(RefractionNavbarStyle? other) {
    if (other == null) return this;
    return RefractionNavbarStyle(
      entry: entry?.merge(other.entry) ?? other.entry,
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      spacing: spacing ?? other.spacing,
      linkHeight: linkHeight ?? other.linkHeight,
      linkPadding: linkPadding ?? other.linkPadding,
      height: height ?? other.height,
      maxWidth: maxWidth ?? other.maxWidth,
      menuBackground: menuBackground ?? other.menuBackground,
      menuPadding: menuPadding ?? other.menuPadding,
      menuLinkHeight: menuLinkHeight ?? other.menuLinkHeight,
    );
  }
}

/// A horizontal site-wide navigation bar styled with [RefractionTheme].
///
/// `RefractionNavbar` mirrors the `RefractionNavbar` component shipped with
/// the React and Astro flavours of Refraction UI (a shadcn-inspired
/// pattern). It hosts an optional [logo], a list of [links] in the centre and
/// trailing [actions] such as a sign-in button or theme toggle.
///
/// On viewports narrower than 768 logical pixels (or whenever
/// [forceMobileLayout] is `true`) the links move into a menu below the bar,
/// which a button at its end opens. An app that shows them in a place of its
/// own, such as a [RefractionBottomNav], leaves the button out with [hideMenu].
///
/// The bar grows with the text size of the reader, except in a
/// [Scaffold.appBar], which has the height of [preferredSize].
///
/// Because it implements [PreferredSizeWidget] it can be supplied directly to
/// [Scaffold.appBar].
///
/// ```dart
/// Scaffold(
///   appBar: RefractionNavbar(
///     logo: const Text('Acme'),
///     currentPath: '/pricing',
///     links: const [
///       NavLink(label: 'Home', href: '/'),
///       NavLink(label: 'Pricing', href: '/pricing'),
///       NavLink(label: 'Docs', href: '/docs'),
///     ],
///     actions: TextButton(onPressed: () {}, child: const Text('Sign in')),
///     onNavigate: (href) => Navigator.of(context).pushNamed(href),
///   ),
///   body: const Center(child: Text('Hello world')),
/// );
/// ```
///
/// See also:
///
///  * [NavLink], the data type accepted by [links].
///  * [RefractionColors.background] and [RefractionColors.border], the theme
///    tokens used to paint the bar.
class RefractionNavbar extends StatelessWidget implements PreferredSizeWidget {
  /// The links rendered in the centre of the navbar on wide viewports.
  ///
  /// Defaults to an empty list, in which case only the [logo] and [actions]
  /// slots are visible.
  final List<NavLink> links;

  /// The href of the currently active route.
  ///
  /// The entry of [links] with this path, or one above it, is drawn as the
  /// current entry of every navigation: see [RefractionNavStyle].
  final String? currentPath;

  /// Optional brand or logo widget shown at the leading edge of the navbar.
  final Widget? logo;

  /// Optional widget shown at the trailing edge — typically a [Row] of
  /// actions such as buttons, search fields or avatars.
  final Widget? actions;

  /// Callback invoked with [NavLink.href] when the user taps any link.
  ///
  /// `null` makes the links visually present but inert — useful when the
  /// navbar is only for display.
  final ValueChanged<String>? onNavigate;

  /// When `true`, always uses the compact mobile layout regardless of
  /// viewport width.
  ///
  /// Useful for embedding the navbar inside a constrained area such as a
  /// preview pane or test harness.
  final bool forceMobileLayout;

  /// Leaves out the menu that holds the [links] in the compact mobile layout,
  /// for an app that shows them in a place of its own.
  final bool hideMenu;

  /// The name of the button that opens that menu, for a screen reader and its
  /// tooltip.
  final String menuLabel;

  /// The look of this one bar. What it leaves out comes from the
  /// [RefractionNavbarStyle] of the theme, and then from its tokens.
  final RefractionNavbarStyle? style;

  /// Creates a navbar with the supplied content.
  const RefractionNavbar({
    super.key,
    this.links = const [],
    this.currentPath,
    this.logo,
    this.actions,
    this.onNavigate,
    this.forceMobileLayout = false,
    this.hideMenu = false,
    this.menuLabel = 'Menu',
    this.style,
  });

  static const double _height = 56;

  /// The height of the bar: 56 logical pixels, or that of [style].
  @override
  Size get preferredSize => Size.fromHeight(style?.height ?? _height);

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final look = NavLook.of(context, style?.entry);
    final line = style?.borderWidth ?? math.max(1.0, theme.borderWidth);
    final isMobile =
        forceMobileLayout || MediaQuery.sizeOf(context).width < 768;

    // A line of text that is larger than usual makes the bar higher by as much.
    final text = look.textStyle(selected: false);
    final fontSize = text.fontSize ?? 14;
    final grown =
        (MediaQuery.textScalerOf(context).scale(fontSize) - fontSize) *
        (text.height ?? 1.4);

    Widget bar(Widget? menuButton) {
      Widget content = Padding(
        padding:
            style?.padding ??
            EdgeInsetsDirectional.only(
              start: theme.spacingLg,
              // The button has room of its own around its icon.
              end: menuButton == null ? theme.spacingLg : theme.spacingXs,
            ),
        child: Row(
          children: [
            // Next to a button and actions a large logo gets what is left.
            if (isMobile && logo != null)
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AtMostWide(child: logo!),
                ),
              )
            else
              ?logo,
            if (!isMobile && links.isNotEmpty)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: theme.spacingLg),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: style?.spacing ?? theme.spacingXs,
                    children: [
                      for (final link in links)
                        Flexible(child: _link(context, link, look, style)),
                    ],
                  ),
                ),
              )
            else if (!isMobile || logo == null)
              const Spacer(),
            ?actions,
            ?menuButton,
          ],
        ),
      );
      if (style?.maxWidth case final maxWidth?) {
        content = Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: content,
          ),
        );
      }
      return Container(
        // Below a notch the bar keeps its height and grows by the notch.
        height:
            (style?.height ?? _height) +
            math.max(0, grown) +
            MediaQuery.paddingOf(context).top,
        decoration: BoxDecoration(
          color: style?.background ?? theme.colors.background,
          border: line == 0
              ? null
              : Border(
                  bottom: BorderSide(
                    color: style?.borderColor ?? theme.colors.border,
                    width: line,
                  ),
                ),
          boxShadow: style?.shadow,
        ),
        child: SafeArea(bottom: false, child: content),
      );
    }

    return _Menu(
      enabled: isMobile && links.isNotEmpty && !hideMenu,
      label: menuLabel,
      look: look,
      style: style,
      bar: bar,
      links: (close) => [
        for (final link in links)
          _link(context, link, look, style, closeMenu: close),
      ],
    );
  }

  /// A link in the bar, or in the menu that [closeMenu] closes.
  Widget _link(
    BuildContext context,
    NavLink link,
    NavLook look,
    RefractionNavbarStyle? style, {
    VoidCallback? closeMenu,
  }) {
    final theme = context.refractionTheme;
    final inMenu = closeMenu != null;
    return NavEntry(
      look: look,
      link: true,
      selected: isWithinPath(currentPath, link.href),
      label: link.label,
      onPressed: onNavigate == null
          ? null
          : () {
              closeMenu?.call();
              onNavigate!(link.href);
            },
      builder: (context, text) => ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: inMenu
              ? style?.menuLinkHeight ?? theme.controlHeightLg
              : style?.linkHeight ?? theme.controlHeightMd,
        ),
        child: Padding(
          padding:
              style?.linkPadding ??
              EdgeInsets.symmetric(
                horizontal: theme.spacingMd,
                vertical: inMenu ? theme.spacingSm : 0,
              ),
          child: Row(
            mainAxisSize: inMenu ? MainAxisSize.max : MainAxisSize.min,
            spacing: theme.spacingSm,
            children: [
              if (link.icon != null) Icon(link.icon),
              if (inMenu)
                Expanded(child: Text(link.label, style: text))
              else
                Flexible(
                  child: NavLabel(look: look, label: link.label, style: text),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The bar, and under it the links that have no room in it while they are open.
///
/// It is there in a wide window too, so that what is in the bar keeps its state
/// when the window becomes narrow.
class _Menu extends StatefulWidget {
  /// Whether the links are in the menu, and not in the bar.
  final bool enabled;

  /// The name of the button.
  final String label;
  final NavLook look;
  final RefractionNavbarStyle? style;

  /// Draws the bar with the button that opens the menu, or without one.
  final Widget Function(Widget? button) bar;

  /// The links of the menu, which close it when they are chosen.
  final List<Widget> Function(VoidCallback close) links;

  const _Menu({
    required this.enabled,
    required this.label,
    required this.look,
    required this.style,
    required this.bar,
    required this.links,
  });

  @override
  State<_Menu> createState() => _MenuState();
}

class _MenuState extends State<_Menu> {
  final _portal = OverlayPortalController();
  final _button = FocusNode(canRequestFocus: false, skipTraversal: true);
  final _panel = FocusNode(canRequestFocus: false, skipTraversal: true);
  bool _open = false;

  @override
  void didUpdateWidget(_Menu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled || !_open) return;
    _open = false;
    // The overlay cannot change in the middle of a build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_open) _portal.hide();
    });
  }

  @override
  void dispose() {
    _button.dispose();
    _panel.dispose();
    super.dispose();
  }

  void _show() {
    setState(() => _open = true);
    _portal.show();
  }

  /// Closes the menu. The focus goes back to the button when it was in there,
  /// or with [refocus].
  void _close({bool refocus = false}) {
    if (!_open) return;
    if (refocus || _panel.hasFocus) {
      _button.traversalDescendants.firstOrNull?.requestFocus();
    }
    setState(() => _open = false);
    _portal.hide();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!_open ||
        event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    _close(refocus: true);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final look = widget.look;
    // The links come right after the button for the keyboard, before the page.
    return FocusTraversalGroup(
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onKeyEvent: _onKey,
        child: TapRegion(
          groupId: this,
          onTapOutside: _open ? (_) => _close() : null,
          child: OverlayPortal.overlayChildLayoutBuilder(
            controller: _portal,
            overlayChildBuilder: _links,
            child: widget.bar(
              !widget.enabled
                  ? null
                  : Focus(
                      focusNode: _button,
                      includeSemantics: false,
                      child: MergeSemantics(
                        child: Semantics(
                          expanded: _open,
                          child: RefractionIconButton(
                            icon: Icon(_open ? Icons.close : Icons.menu),
                            label: widget.label,
                            iconSize: look.iconSize,
                            onPressed: _open ? _close : _show,
                            style: RefractionIconButtonStyle(
                              button: RefractionButtonStyle(
                                foreground: look.foreground,
                                hoverForeground: look.hoverForeground,
                                hoverBackground: look.hoverBackground,
                                focusRingColor: look.ringColor,
                                borderRadius: look.borderRadius,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _links(BuildContext context, OverlayChildLayoutInfo info) {
    if (!_open) return const SizedBox.shrink();
    final theme = context.refractionTheme;
    final style = widget.style;
    final line = style?.borderWidth ?? math.max(1.0, theme.borderWidth);
    final media = MediaQuery.of(context);
    final bar = MatrixUtils.transformRect(
      info.childPaintTransform,
      Offset.zero & info.childSize,
    );
    final room =
        info.overlaySize.height -
        bar.bottom -
        math.max(media.padding.bottom, media.viewInsets.bottom);
    return Stack(
      children: [
        Positioned(
          left: bar.left,
          width: bar.width,
          top: bar.bottom,
          child: TapRegion(
            groupId: this,
            child: Focus(
              focusNode: _panel,
              includeSemantics: false,
              child: RiseIn(
                from: 0,
                child: Container(
                  constraints: BoxConstraints(maxHeight: math.max(0, room)),
                  decoration: BoxDecoration(
                    color:
                        style?.menuBackground ??
                        style?.background ??
                        theme.colors.background,
                    border: line == 0
                        ? null
                        : Border(
                            bottom: BorderSide(
                              color: style?.borderColor ?? theme.colors.border,
                              width: line,
                            ),
                          ),
                    boxShadow: theme.elevationMd,
                  ),
                  child: SafeArea(
                    top: false,
                    bottom: false,
                    child: SingleChildScrollView(
                      primary: false,
                      padding:
                          style?.menuPadding ?? EdgeInsets.all(theme.spacingSm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: style?.spacing ?? theme.spacingXs,
                        children: widget.links(_close),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
