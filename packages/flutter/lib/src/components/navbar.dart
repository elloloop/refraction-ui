import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../internal/at_most_wide.dart';
import '../internal/link_address.dart';
import '../internal/nav_look.dart';
import '../internal/theme_measures.dart';
import '../internal/window_media.dart';
import '../internal/within_path.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'nav_item.dart';
import '../internal/line_icons.dart';

/// A single entry shown inside a [RefractionNavbar].
///
/// Each link maps a human readable [label] to a route [href] that the host
/// application is responsible for resolving. An optional [icon] can be shown
/// alongside the label for richer presentations.
///
/// ```dart
/// const NavLink(label: 'Docs', href: '/docs', icon: RefractionIcon(RefractionIcons.file));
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
  final Widget? icon;

  /// Creates an immutable description of a navbar link.
  const NavLink({required this.label, required this.href, this.icon});
}

/// How much of what lies behind a [RefractionNavbar] shows through it.
///
/// Only what the bar lies on can show: in a [Scaffold.appBar] that is the page
/// with [Scaffold.extendBodyBehindAppBar], and nothing without it.
enum RefractionNavbarVariant {
  /// Nothing: one colour, with a line below.
  solid,

  /// A fifth, out of focus.
  blur,

  /// Nothing at the top and a fifth at the bottom, out of focus.
  gradient,

  /// All of it: the bar has no fill and no line. Over a picture, give the links
  /// a [RefractionNavStyle.foreground] that can be read on it.
  transparent,
}

/// The look of a [RefractionNavbar]. What a field leaves out comes from the
/// theme's tokens.
class RefractionNavbarStyle
    extends RefractionComponentStyle<RefractionNavbarStyle> {
  /// The colours, corners and text of the links, which every navigation
  /// entry has.
  final RefractionNavStyle? entry;

  /// The fill of the bar, of which [RefractionNavbarVariant.blur] and
  /// [RefractionNavbarVariant.gradient] leave out a fifth.
  final Color? background;

  /// The line between the bar and the page.
  final Color? borderColor;

  /// The width of that line. Zero leaves it out.
  final double? borderWidth;

  /// The shadow of the bar.
  final List<BoxShadow>? shadow;

  /// The room around the content of the bar.
  final EdgeInsetsGeometry? padding;

  /// The least room between the logo, the links and the actions.
  final double? gap;

  /// The room between the links.
  final double? spacing;

  /// The least height of a link.
  final double? linkHeight;

  /// The room around the text of a link.
  final EdgeInsetsGeometry? linkPadding;

  /// The size of a link's icon, before that of every navigation entry.
  final double? iconSize;

  /// The room between a link's icon and its text.
  final double? iconGap;

  /// The height of the bar. In a [Scaffold.appBar] it has to be on the widget: the
  /// scaffold asks the bar for its height before there is a theme.
  final double? height;

  /// The widest that the content of the bar gets, its [padding] included, or
  /// 1280. It stays in the middle, and the bar as wide as its place.
  final double? maxWidth;

  /// The fill of the menu that holds the links in a narrow window. Defaults to
  /// that of the bar.
  final Color? menuBackground;

  /// The room around the links of that menu.
  final EdgeInsetsGeometry? menuPadding;

  /// The least height of a link in that menu, and the size of the button that
  /// opens it.
  final double? menuLinkHeight;

  /// The shadow of that menu.
  final List<BoxShadow>? menuShadow;

  /// Creates a style. Everything is optional.
  const RefractionNavbarStyle({
    this.entry,
    this.background,
    this.borderColor,
    this.borderWidth,
    this.shadow,
    this.padding,
    this.gap,
    this.spacing,
    this.linkHeight,
    this.linkPadding,
    this.iconSize,
    this.iconGap,
    this.height,
    this.maxWidth,
    this.menuBackground,
    this.menuPadding,
    this.menuLinkHeight,
    this.menuShadow,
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
      gap: gap ?? other.gap,
      spacing: spacing ?? other.spacing,
      linkHeight: linkHeight ?? other.linkHeight,
      linkPadding: linkPadding ?? other.linkPadding,
      iconSize: iconSize ?? other.iconSize,
      iconGap: iconGap ?? other.iconGap,
      height: height ?? other.height,
      maxWidth: maxWidth ?? other.maxWidth,
      menuBackground: menuBackground ?? other.menuBackground,
      menuPadding: menuPadding ?? other.menuPadding,
      menuLinkHeight: menuLinkHeight ?? other.menuLinkHeight,
      menuShadow: menuShadow ?? other.menuShadow,
    );
  }
}

/// A horizontal site-wide navigation bar styled with [RefractionTheme].
///
/// `RefractionNavbar` mirrors the `RefractionNavbar` component shipped with
/// the React and Astro flavours of Refraction UI (a shadcn-inspired
/// pattern). It hosts an optional [logo], a list of [links] and trailing
/// [actions] such as a sign-in button or theme toggle. The links stand between
/// the two; without a logo they start the bar, and without actions they end it.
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
  /// The links in the bar on wide viewports, and in its menu on others.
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

  /// How much of what lies behind the bar shows through it.
  final RefractionNavbarVariant variant;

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

  /// The name of the whole bar for a screen reader.
  final String semanticLabel;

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
    this.variant = RefractionNavbarVariant.blur,
    this.forceMobileLayout = false,
    this.hideMenu = false,
    this.menuLabel = 'Menu',
    this.semanticLabel = 'Main navigation',
    this.style,
  });

  static const double _height = 56;
  static const double _maxWidth = 1280;

  /// The height of the bar: 56 logical pixels, or that of [style], and the line
  /// below it.
  @override
  Size get preferredSize =>
      Size.fromHeight((style?.height ?? _height) + (style?.borderWidth ?? 1));

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final look = NavLook.of(
      context,
      own: style?.entry,
      iconSize: style?.iconSize,
    );
    final isMobile =
        forceMobileLayout || MediaQuery.sizeOf(context).width < 768;

    // A line of text that is larger than usual makes the bar higher by as much.
    final text = look.textStyle(selected: false);
    final fontSize = text.fontSize ?? 14;
    final grown =
        (MediaQuery.textScalerOf(context).scale(fontSize) - fontSize) *
        (text.height ?? 1.4);

    final inBar = !isMobile && links.isNotEmpty;

    Widget bar(Widget? menuButton) => _surface(
      context,
      style,
      // Below a notch the bar keeps its height and grows by the notch.
      height:
          (style?.height ?? _height) +
          (style?.borderWidth ?? theme.lineWidth) +
          math.max(0, grown) +
          MediaQuery.paddingOf(context).top,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: style?.maxWidth ?? _maxWidth),
            child: Padding(
              padding: _padding(
                context,
                style,
                inBar: inBar,
                menuButton: menuButton != null,
              ),
              child: Row(
                mainAxisAlignment: isMobile || logo == null
                    ? MainAxisAlignment.end
                    : MainAxisAlignment.spaceBetween,
                spacing: style?.gap ?? theme.spacingLg,
                children: [
                  // Next to a button and actions a large logo gets what is left.
                  if (isMobile && logo != null)
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: AtMostWide(child: _oneLine(logo!)),
                      ),
                    )
                  else if (logo != null)
                    _oneLine(logo!),
                  if (inBar)
                    Expanded(
                      child: Semantics(
                        role: SemanticsRole.list,
                        container: true,
                        explicitChildNodes: true,
                        child: Row(
                          mainAxisAlignment: logo == null
                              ? MainAxisAlignment.start
                              : actions == null
                              ? MainAxisAlignment.end
                              : MainAxisAlignment.center,
                          spacing: style?.spacing ?? theme.spacingXs,
                          children: [
                            for (final link in links)
                              Flexible(
                                child: _listItem(
                                  _link(context, link, look, style),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ?actions,
                  ?menuButton,
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return Semantics(
      role: SemanticsRole.navigation,
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: _Menu(
        enabled: isMobile && links.isNotEmpty && !hideMenu,
        label: menuLabel,
        look: look,
        style: style,
        bar: bar,
        links: (close) => [
          for (final link in links)
            _listItem(_link(context, link, look, style, closeMenu: close)),
        ],
      ),
    );
  }

  /// A logo of words keeps to one line, cut at its end.
  static Widget _oneLine(Widget logo) => DefaultTextStyle.merge(
    maxLines: 1,
    softWrap: false,
    overflow: TextOverflow.ellipsis,
    child: logo,
  );

  static Widget _listItem(Widget child) => Semantics(
    role: SemanticsRole.listItem,
    container: true,
    explicitChildNodes: true,
    child: child,
  );

  /// The fill of the bar, its line and its shadow, around [child].
  Widget _surface(
    BuildContext context,
    RefractionNavbarStyle? style, {
    required double height,
    required Widget child,
  }) {
    final theme = context.refractionTheme;
    final line = style?.borderWidth ?? theme.lineWidth;
    final fill = style?.background ?? theme.colors.background;
    final faint = fill.withValues(alpha: fill.a * 0.8);
    final solid = variant == RefractionNavbarVariant.solid;
    final transparent = variant == RefractionNavbarVariant.transparent;
    final surface = Container(
      height: height,
      decoration: BoxDecoration(
        color: switch (variant) {
          RefractionNavbarVariant.solid => fill,
          RefractionNavbarVariant.blur => faint,
          _ => null,
        },
        gradient: variant != RefractionNavbarVariant.gradient
            ? null
            : LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [fill, faint],
              ),
        border: line == 0
            ? null
            : Border(
                bottom: BorderSide(
                  color: transparent
                      ? Colors.transparent
                      : style?.borderColor ?? theme.colors.border,
                  width: line,
                ),
              ),
        boxShadow: solid ? style?.shadow : null,
      ),
      child: child,
    );
    if (solid) return surface;

    final blur = switch (variant) {
      RefractionNavbarVariant.blur => 12.0,
      RefractionNavbarVariant.gradient => 8.0,
      _ => 0.0,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        // Around the bar only: below it, the shadow would show through.
        boxShadow: [
          for (final shadow in style?.shadow ?? const <BoxShadow>[])
            shadow.copyWith(blurStyle: BlurStyle.outer),
        ],
      ),
      child: blur == 0
          ? surface
          : ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                child: surface,
              ),
            ),
    );
  }

  /// The room around the content of the bar. Links at an edge of it, and the
  /// button of the menu, reach out by the room they have of their own, so that
  /// words and icon line up with the edge and not their boxes.
  EdgeInsets _padding(
    BuildContext context,
    RefractionNavbarStyle? style, {
    required bool inBar,
    required bool menuButton,
  }) {
    final theme = context.refractionTheme;
    final direction = Directionality.of(context);
    final around =
        (style?.padding ?? EdgeInsets.symmetric(horizontal: theme.spacingLg))
            .resolve(direction);
    final inLink = (style?.linkPadding ?? _linkPadding(theme)).resolve(
      direction,
    );
    final atStart = inBar && logo == null;
    final atEnd = inBar && logo != null && actions == null;
    final rtl = direction == TextDirection.rtl;
    final buttonRoom = !menuButton
        ? 0.0
        : ((style?.menuLinkHeight ?? theme.controlHeightLg) - _menuIconSize) /
              2;
    return EdgeInsets.fromLTRB(
      math.max(
        0,
        around.left -
            ((rtl ? atEnd : atStart) ? inLink.left : 0) -
            (rtl ? buttonRoom : 0),
      ),
      around.top,
      math.max(
        0,
        around.right -
            ((rtl ? atStart : atEnd) ? inLink.right : 0) -
            (rtl ? 0 : buttonRoom),
      ),
      around.bottom,
    );
  }

  static EdgeInsets _linkPadding(RefractionThemeData theme, {double y = 0}) =>
      EdgeInsets.symmetric(horizontal: theme.spacingMd, vertical: y);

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
      linkUrl: linkAddress(link.href),
      selected: isWithinPath(currentPath, link.href),
      label: link.label,
      onPressed: onNavigate == null
          ? null
          : () {
              closeMenu?.call();
              onNavigate!(link.href);
            },
      builder: (context, text, _) => ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: inMenu
              ? style?.menuLinkHeight ?? theme.controlHeightLg
              : style?.linkHeight ?? theme.rowHeight,
        ),
        child: Padding(
          padding:
              style?.linkPadding ??
              _linkPadding(theme, y: inMenu ? theme.spacingSm : 0),
          child: Row(
            mainAxisSize: inMenu ? MainAxisSize.max : MainAxisSize.min,
            spacing: style?.iconGap ?? theme.spacingSm,
            children: [
              ?link.icon,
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

/// The size of the icon that opens and closes the menu.
const double _menuIconSize = 24;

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
                          child: NavEntry(
                            look: look,
                            selected: false,
                            marksSelection: false,
                            label: widget.label,
                            onPressed: _open ? _close : _show,
                            builder: (context, _, _) => SizedBox.square(
                              dimension:
                                  widget.style?.menuLinkHeight ??
                                  look.theme.controlHeightLg,
                              child: Center(
                                child: IconTheme.merge(
                                  data: const IconThemeData(
                                    size: _menuIconSize,
                                  ),
                                  child: RefractionIcon(
                                    _open
                                        ? RefractionIcons.close
                                        : RefractionIcons.menu,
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
        ),
      ),
    );
  }

  Widget _links(BuildContext context, OverlayChildLayoutInfo info) {
    if (!_open) return const SizedBox.shrink();
    final theme = context.refractionTheme;
    final style = widget.style;
    final line = style?.borderWidth ?? theme.lineWidth;
    final media = windowMediaOf(context);
    final bar = MatrixUtils.transformRect(
      info.childPaintTransform,
      Offset.zero & info.childSize,
    );
    final room =
        info.overlaySize.height -
        (bar.bottom - line) -
        math.max(media.padding.bottom, media.viewInsets.bottom);
    return Stack(
      children: [
        Positioned(
          left: bar.left,
          width: bar.width,
          // Its own line lies on the bar's, which a transparent bar has not.
          top: bar.bottom - line,
          child: TapRegion(
            groupId: this,
            child: Focus(
              focusNode: _panel,
              includeSemantics: false,
              child: Container(
                constraints: BoxConstraints(maxHeight: math.max(0, room)),
                decoration: BoxDecoration(
                  color:
                      style?.menuBackground ??
                      style?.background ??
                      theme.colors.background,
                  border: line == 0
                      ? null
                      : Border.symmetric(
                          horizontal: BorderSide(
                            color: style?.borderColor ?? theme.colors.border,
                            width: line,
                          ),
                        ),
                  boxShadow: style?.menuShadow ?? theme.elevationMd,
                ),
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: SingleChildScrollView(
                    primary: false,
                    padding:
                        style?.menuPadding ?? EdgeInsets.all(theme.spacingSm),
                    child: Semantics(
                      role: SemanticsRole.list,
                      container: true,
                      explicitChildNodes: true,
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
