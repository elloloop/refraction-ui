import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../internal/docked_bar.dart';
import '../internal/focus_ring.dart';
import '../internal/overlay_surface.dart';
import '../internal/press_look.dart';
import '../internal/rail_scope.dart';
import '../internal/shell_look.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../internal/line_icons.dart';

/// The look of a [RefractionAppShell], and of the [RefractionAppShellHeader],
/// [RefractionAppShellContent] and [RefractionAppShellMobileNav] in it. What a
/// field leaves out comes from the theme's tokens. The widths of the sidebars
/// are given to the widget.
class RefractionAppShellStyle
    extends RefractionComponentStyle<RefractionAppShellStyle> {
  /// The fill behind everything.
  final Color? background;

  /// The fill of a sidebar. A widget in it with a fill of its own, such as a
  /// [RefractionSidebar], covers it and the line beside it.
  final Color? sidebarBackground;

  /// The text of a sidebar.
  final Color? sidebarForeground;

  /// The line between a sidebar and the page.
  final Color? sidebarBorderColor;

  /// The fill of a sidebar while it lies over the page. Without one it is
  /// [sidebarBackground].
  final Color? drawerBackground;

  /// The shadow of that sidebar.
  final List<BoxShadow>? drawerShadow;

  /// What dims the page behind it.
  final Color? scrimColor;

  /// The fill of a [RefractionAppShellHeader].
  final Color? headerBackground;

  /// The line below that header.
  final Color? headerBorderColor;

  /// The room around what is in that header.
  final EdgeInsetsGeometry? headerPadding;

  /// The fill of a [RefractionAppShellMobileNav].
  final Color? mobileNavBackground;

  /// The line above that bar.
  final Color? mobileNavBorderColor;

  /// The height of that bar.
  final double? mobileNavHeight;

  /// The width of every line of the shell.
  final double? borderWidth;

  /// The room above and below what is in a [RefractionAppShellContent].
  final double? contentPaddingY;

  /// The room left and right of it, on a phone.
  final double? gutter;

  /// The same where the shell is at least 640 wide.
  final double? gutterSm;

  /// The same where the shell is at least 1024 wide.
  final double? gutterLg;

  /// The icon of the button that opens the sidebar.
  final Color? toggleForeground;

  /// The fill of that button under the pointer.
  final Color? toggleHoverBackground;

  /// The fill of that button while it is held down.
  final Color? togglePressedBackground;

  /// The corners of that button.
  final BorderRadius? toggleBorderRadius;

  /// The focus ring of that button.
  final Color? focusRingColor;

  /// The time a sidebar takes to open, close or change its width.
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionAppShellStyle({
    this.background,
    this.sidebarBackground,
    this.sidebarForeground,
    this.sidebarBorderColor,
    this.drawerBackground,
    this.drawerShadow,
    this.scrimColor,
    this.headerBackground,
    this.headerBorderColor,
    this.headerPadding,
    this.mobileNavBackground,
    this.mobileNavBorderColor,
    this.mobileNavHeight,
    this.borderWidth,
    this.contentPaddingY,
    this.gutter,
    this.gutterSm,
    this.gutterLg,
    this.toggleForeground,
    this.toggleHoverBackground,
    this.togglePressedBackground,
    this.toggleBorderRadius,
    this.focusRingColor,
    this.duration,
  });

  @override
  RefractionAppShellStyle merge(RefractionAppShellStyle? other) {
    if (other == null) return this;
    return RefractionAppShellStyle(
      background: background ?? other.background,
      sidebarBackground: sidebarBackground ?? other.sidebarBackground,
      sidebarForeground: sidebarForeground ?? other.sidebarForeground,
      sidebarBorderColor: sidebarBorderColor ?? other.sidebarBorderColor,
      drawerBackground: drawerBackground ?? other.drawerBackground,
      drawerShadow: drawerShadow ?? other.drawerShadow,
      scrimColor: scrimColor ?? other.scrimColor,
      headerBackground: headerBackground ?? other.headerBackground,
      headerBorderColor: headerBorderColor ?? other.headerBorderColor,
      headerPadding: headerPadding ?? other.headerPadding,
      mobileNavBackground: mobileNavBackground ?? other.mobileNavBackground,
      mobileNavBorderColor: mobileNavBorderColor ?? other.mobileNavBorderColor,
      mobileNavHeight: mobileNavHeight ?? other.mobileNavHeight,
      borderWidth: borderWidth ?? other.borderWidth,
      contentPaddingY: contentPaddingY ?? other.contentPaddingY,
      gutter: gutter ?? other.gutter,
      gutterSm: gutterSm ?? other.gutterSm,
      gutterLg: gutterLg ?? other.gutterLg,
      toggleForeground: toggleForeground ?? other.toggleForeground,
      toggleHoverBackground:
          toggleHoverBackground ?? other.toggleHoverBackground,
      togglePressedBackground:
          togglePressedBackground ?? other.togglePressedBackground,
      toggleBorderRadius: toggleBorderRadius ?? other.toggleBorderRadius,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      duration: duration ?? other.duration,
    );
  }
}

/// What a [RefractionAppShell] shows at the moment, see
/// [RefractionAppShell.layoutOf].
@immutable
class RefractionAppShellLayout {
  /// The width of the shell.
  final double width;

  /// Whether the shell is narrower than [RefractionAppShell.mobileBreakpoint],
  /// where the sidebars are drawers.
  final bool isMobile;

  /// Whether the shell is between its two breakpoints.
  final bool isTablet;

  /// Whether the shell has a left sidebar, which a button for it needs.
  final bool hasLeftSidebar;

  /// Whether the drawer of the left sidebar is open.
  final bool leftSidebarOpen;

  /// Whether the left sidebar beside the page has room for icons only.
  final bool leftSidebarCollapsed;

  /// Whether the drawer of the right sidebar is open.
  final bool rightSidebarOpen;

  /// Creates a description of what a shell shows.
  const RefractionAppShellLayout({
    required this.width,
    required this.isMobile,
    required this.isTablet,
    required this.hasLeftSidebar,
    required this.leftSidebarOpen,
    required this.leftSidebarCollapsed,
    required this.rightSidebarOpen,
  });

  /// Whether the shell is at least [RefractionAppShell.tabletBreakpoint] wide.
  bool get isDesktop => !isMobile && !isTablet;

  @override
  bool operator ==(Object other) =>
      other is RefractionAppShellLayout &&
      other.width == width &&
      other.isMobile == isMobile &&
      other.isTablet == isTablet &&
      other.hasLeftSidebar == hasLeftSidebar &&
      other.leftSidebarOpen == leftSidebarOpen &&
      other.leftSidebarCollapsed == leftSidebarCollapsed &&
      other.rightSidebarOpen == rightSidebarOpen;

  @override
  int get hashCode => Object.hash(
    width,
    isMobile,
    isTablet,
    hasLeftSidebar,
    leftSidebarOpen,
    leftSidebarCollapsed,
    rightSidebarOpen,
  );
}

/// A comprehensive layout shell for Refraction UI applications.
///
/// `RefractionAppShell` implements a standard application frame comprising a
/// [header], [footer], [leftSidebar], [rightSidebar], and main [content], and
/// on a phone a [mobileNav].
///
/// On viewports wider than [mobileBreakpoint], the sidebars are displayed
/// persistently alongside the content. On narrower viewports, they collapse
/// into off-canvas drawers that slide in when toggled. A press beside an open
/// drawer or the Escape key closes it, and so does a window that gets wider.
///
/// In a right-to-left app the left sidebar is on the right.
///
/// Example:
/// ```dart
/// RefractionAppShell(
///   header: const RefractionAppShellHeader(child: Text('Orders')),
///   leftSidebar: RefractionSidebar(...),
///   content: const RefractionAppShellContent(
///     maxWidth: 1152,
///     child: Text('Main Content'),
///   ),
/// )
/// ```
///
/// A widget in the shell opens and closes the sidebars with [of], and reads
/// what the shell shows from [layoutOf]:
///
/// ```dart
/// final layout = RefractionAppShell.layoutOf(context)!;
/// if (layout.isMobile) return const SizedBox.shrink();
/// return RefractionButton(
///   onPressed: RefractionAppShell.of(context)!.toggleLeftSidebar,
///   child: Text(layout.leftSidebarCollapsed ? 'Widen' : 'Narrow'),
/// );
/// ```
///
/// See also:
///
///  * [RefractionPageShell], for a page of sections below each other.
///  * [RefractionAuthShell], for a page to sign in.
class RefractionAppShell extends StatefulWidget {
  /// The widget displayed at the top of the application shell.
  final Widget? header;

  /// The widget displayed at the bottom of the application shell.
  final Widget? footer;

  /// The bar at the bottom of a phone, below the [footer]. A wider shell leaves
  /// it out. A [RefractionBottomNav] can stand here, and so can a
  /// [RefractionAppShellMobileNav] around buttons of your own.
  final Widget? mobileNav;

  /// The widget displayed on the left side of the screen.
  final Widget? leftSidebar;

  /// The widget displayed on the right side of the screen.
  final Widget? rightSidebar;

  /// The primary content area of the application.
  final Widget content;

  /// The viewport width at which sidebars collapse into drawers.
  final double mobileBreakpoint;

  /// Below this width the shell is a tablet's. The layout is that of a
  /// computer, with the left sidebar collapsed if
  /// [leftSidebarCollapsedOnTablet] says so.
  final double tabletBreakpoint;

  /// Whether the left sidebar drawer is open on mobile viewports. Give it to
  /// keep track of it yourself, with [onLeftSidebarOpenChanged]. Without that
  /// callback it is where the drawer starts, and the shell keeps track.
  final bool? isLeftSidebarOpen;

  /// Callback invoked when the left sidebar drawer's open state changes.
  final ValueChanged<bool>? onLeftSidebarOpenChanged;

  /// Whether the right sidebar drawer is open on mobile viewports. Give it to
  /// keep track of it yourself, with [onRightSidebarOpenChanged]. Without that
  /// callback it is where the drawer starts, and the shell keeps track.
  final bool? isRightSidebarOpen;

  /// Callback invoked when the right sidebar drawer's open state changes.
  final ValueChanged<bool>? onRightSidebarOpenChanged;

  /// Whether the left sidebar reaches the top of the shell, with the [header]
  /// beside it and not above it. In a narrow window, where the sidebar is a
  /// drawer, the header is as wide as the shell either way.
  final bool headerBesideSidebar;

  /// Whether the [footer] stands below the page only, with the left sidebar
  /// reaching the bottom of the shell beside it. In a narrow window the footer
  /// is as wide as the shell either way.
  final bool footerBesideSidebar;

  /// Whether the left sidebar is only [leftSidebarCollapsedWidth] wide, with
  /// room for its icons. A [RefractionSidebar] in it then leaves out its names by
  /// itself. The drawer of a narrow window keeps the full width and the names.
  final bool? leftSidebarCollapsed;

  /// Called when [RefractionAppShellState.toggleLeftSidebar] is to collapse or
  /// widen the left sidebar. With it the app keeps the state in
  /// [leftSidebarCollapsed]; without that the shell does, and tells it here.
  final ValueChanged<bool>? onLeftSidebarCollapsedChanged;

  /// Whether [RefractionAppShellState.toggleLeftSidebar] collapses the left
  /// sidebar beside the page.
  final bool leftSidebarCollapsible;

  /// Whether the left sidebar is collapsed by itself between the two
  /// breakpoints. It can still be widened there, which
  /// [onLeftSidebarCollapsedChanged] is not told, and a wider window gets back
  /// what it had.
  final bool leftSidebarCollapsedOnTablet;

  /// The width of a collapsed left sidebar.
  final double leftSidebarCollapsedWidth;

  /// The width of the left sidebar.
  final double leftSidebarWidth;

  /// The width of the right sidebar.
  final double rightSidebarWidth;

  /// The look of this one shell. What it leaves out comes from the
  /// [RefractionAppShellStyle] of the theme, and then from its tokens.
  final RefractionAppShellStyle? style;

  /// Creates a responsive application shell.
  const RefractionAppShell({
    super.key,
    this.header,
    this.footer,
    this.mobileNav,
    this.leftSidebar,
    this.rightSidebar,
    required this.content,
    this.mobileBreakpoint = 768.0,
    this.tabletBreakpoint = 1024.0,
    this.isLeftSidebarOpen,
    this.onLeftSidebarOpenChanged,
    this.isRightSidebarOpen,
    this.onRightSidebarOpenChanged,
    this.headerBesideSidebar = false,
    this.footerBesideSidebar = false,
    this.leftSidebarCollapsed,
    this.onLeftSidebarCollapsedChanged,
    this.leftSidebarCollapsible = true,
    this.leftSidebarCollapsedOnTablet = false,
    this.leftSidebarCollapsedWidth = 64.0,
    this.leftSidebarWidth = 256.0,
    this.rightSidebarWidth = 256.0,
    this.style,
  });

  /// Retrieves the nearest [RefractionAppShellState] from the given [context].
  static RefractionAppShellState? of(BuildContext context) {
    return context.findAncestorStateOfType<RefractionAppShellState>();
  }

  /// What the nearest shell around [context] shows. The widget that asks is
  /// built again when it changes.
  static RefractionAppShellLayout? layoutOf(BuildContext context) =>
      _ShellScope.of(context)?.layout;

  @override
  State<RefractionAppShell> createState() => RefractionAppShellState();
}

/// How wide a shell is, by its two breakpoints.
enum _Breakpoint { mobile, tablet, desktop }

/// Opens, closes and collapses the sidebars of a [RefractionAppShell], see
/// [RefractionAppShell.of].
class RefractionAppShellState extends State<RefractionAppShell> {
  late bool _internalLeftOpen;
  late bool _internalRightOpen;
  late bool _internalLeftCollapsed;

  /// Whether the left sidebar is collapsed on a tablet that collapses it by
  /// itself.
  bool _tabletCollapsed = true;

  var _breakpoint = _Breakpoint.desktop;

  final _left = _Drawer();
  final _right = _Drawer();

  /// What had the focus when a drawer was opened.
  FocusNode? _opener;
  bool _overlayShown = false;

  @override
  void initState() {
    super.initState();
    _internalLeftOpen = widget.isLeftSidebarOpen ?? false;
    _internalRightOpen = widget.isRightSidebarOpen ?? false;
    _internalLeftCollapsed = widget.leftSidebarCollapsed ?? false;
  }

  @override
  void dispose() {
    _left.focus.dispose();
    _right.focus.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(RefractionAppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only a new value counts, so that what the shell keeps is not undone at
    // every build.
    if (widget.isLeftSidebarOpen != oldWidget.isLeftSidebarOpen) {
      _internalLeftOpen = widget.isLeftSidebarOpen ?? _internalLeftOpen;
    }
    if (widget.isRightSidebarOpen != oldWidget.isRightSidebarOpen) {
      _internalRightOpen = widget.isRightSidebarOpen ?? _internalRightOpen;
    }
    if (widget.leftSidebarCollapsed != oldWidget.leftSidebarCollapsed) {
      _internalLeftCollapsed =
          widget.leftSidebarCollapsed ?? _internalLeftCollapsed;
    }
  }

  /// Whether the shell and not the app collapses the left sidebar.
  bool get _tabletDecides =>
      widget.leftSidebarCollapsedOnTablet && _breakpoint == _Breakpoint.tablet;

  bool get _leftCollapsed =>
      _tabletDecides ? _tabletCollapsed : _internalLeftCollapsed;

  /// On a phone, opens or closes the drawer of the left sidebar. Beside the page
  /// the sidebar is collapsed to its icons or widened again, unless
  /// [RefractionAppShell.leftSidebarCollapsible] forbids it.
  void toggleLeftSidebar() {
    if (_breakpoint == _Breakpoint.mobile) {
      _setLeftOpen(!_internalLeftOpen);
    } else if (widget.leftSidebarCollapsible) {
      _setLeftCollapsed(!_leftCollapsed);
    }
  }

  /// Toggles the right sidebar drawer on mobile viewports.
  void toggleRightSidebar() => _setRightOpen(!_internalRightOpen);

  /// Opens the drawer of the left sidebar, which a phone shows.
  void openLeftSidebar() => _setLeftOpen(true);

  /// Opens the drawer of the right sidebar, which a phone shows.
  void openRightSidebar() => _setRightOpen(true);

  /// Closes both sidebars.
  void closeSidebars() {
    _setLeftOpen(false);
    _setRightOpen(false);
  }

  /// Leaves the left sidebar beside the page only the room of its icons.
  void collapseLeftSidebar() => _setLeftCollapsed(true);

  /// Gives the left sidebar beside the page its full width again.
  void expandLeftSidebar() => _setLeftCollapsed(false);

  void _setLeftOpen(bool open) {
    if (open == _internalLeftOpen) return;
    if (widget.isLeftSidebarOpen == null ||
        widget.onLeftSidebarOpenChanged == null) {
      setState(() => _internalLeftOpen = open);
    }
    widget.onLeftSidebarOpenChanged?.call(open);
  }

  void _setRightOpen(bool open) {
    if (open == _internalRightOpen) return;
    if (widget.isRightSidebarOpen == null ||
        widget.onRightSidebarOpenChanged == null) {
      setState(() => _internalRightOpen = open);
    }
    widget.onRightSidebarOpenChanged?.call(open);
  }

  void _setLeftCollapsed(bool collapsed) {
    if (collapsed == _leftCollapsed) return;
    if (_tabletDecides) return setState(() => _tabletCollapsed = collapsed);
    if (widget.leftSidebarCollapsed == null ||
        widget.onLeftSidebarCollapsedChanged == null) {
      setState(() => _internalLeftCollapsed = collapsed);
    }
    widget.onLeftSidebarCollapsedChanged?.call(collapsed);
  }

  /// Takes over the width of the shell. Called while it is laid out.
  void _measure(double width) {
    final breakpoint = width < widget.mobileBreakpoint
        ? _Breakpoint.mobile
        : width < widget.tabletBreakpoint
        ? _Breakpoint.tablet
        : _Breakpoint.desktop;
    if (breakpoint == _breakpoint) return;
    final wasMobile = _breakpoint == _Breakpoint.mobile;
    _breakpoint = breakpoint;
    if (breakpoint == _Breakpoint.tablet) _tabletCollapsed = true;
    // A drawer that has become a column is not open when it is a drawer again.
    if (wasMobile && (_internalLeftOpen || _internalRightOpen)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _breakpoint != _Breakpoint.mobile) closeSidebars();
      });
    }
  }

  /// Moves the focus into a drawer that opens over the page, and back when it
  /// closes. Called before the parts that lose it are built.
  void _moveFocus({required bool overlayShown}) {
    if (overlayShown == _overlayShown) return;
    _overlayShown = overlayShown;
    final FocusNode? target;
    if (overlayShown) {
      _opener = FocusManager.instance.primaryFocus;
      target = _internalLeftOpen && widget.leftSidebar != null
          ? _left.focus
          : _right.focus;
    } else {
      // The focus stays with what a person has moved on to.
      target = _left.focus.hasFocus || _right.focus.hasFocus ? _opener : null;
      _opener = null;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || overlayShown != _overlayShown) return;
      if (target?.context?.mounted ?? false) target!.requestFocus();
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!_overlayShown ||
        event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    closeSidebars();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final leftSidebar = widget.leftSidebar;
    final rightSidebar = widget.rightSidebar;

    return LayoutBuilder(
      builder: (context, constraints) {
        _measure(constraints.maxWidth);
        final isMobile = _breakpoint == _Breakpoint.mobile;
        final mobileNav = isMobile ? widget.mobileNav : null;
        final showOverlay =
            isMobile &&
            (leftSidebar != null && _internalLeftOpen ||
                rightSidebar != null && _internalRightOpen);
        _moveFocus(overlayShown: showOverlay);

        // Beside an open drawer there is always a place to press to close it.
        double drawerWidth(double width) =>
            math.min(width, constraints.maxWidth * 0.85);

        final footerBeside = widget.footerBesideSidebar && !isMobile;
        final main = Column(
          children: [
            if (!widget.headerBesideSidebar) ?widget.header,
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!isMobile && leftSidebar != null)
                    _besidePage(leftSidebar, style),
                  Expanded(
                    key: const ValueKey('page'),
                    child: Column(
                      children: [
                        if (widget.headerBesideSidebar) ?widget.header,
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(child: widget.content),
                              if (!isMobile && rightSidebar != null)
                                SizedBox(
                                  width: widget.rightSidebarWidth,
                                  child: _surface(
                                    _right,
                                    rightSidebar,
                                    style: style,
                                    fill: style?.sidebarBackground,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (footerBeside) ?widget.footer,
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (!footerBeside) ?widget.footer,
          ],
        );

        final shell = Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onKeyEvent: _onKey,
          child: ColoredBox(
            color: style?.background ?? theme.colors.background,
            child: Stack(
              children: [
                // Main Layout
                ExcludeFocus(
                  excluding: showOverlay,
                  child: Column(
                    children: [
                      Expanded(
                        // The bar at the bottom keeps clear of the edge of the
                        // screen for everything above it.
                        child: MediaQuery.removePadding(
                          context: context,
                          removeBottom: mobileNav != null,
                          child: main,
                        ),
                      ),
                      ?mobileNav,
                    ],
                  ),
                ),

                // Mobile Overlay
                if (isMobile)
                  Positioned.fill(
                    child: IgnorePointer(
                      ignoring: !showOverlay,
                      child: AnimatedOpacity(
                        duration: motionOf(context, style?.duration),
                        curve: theme.motionCurve,
                        opacity: showOverlay ? 1.0 : 0.0,
                        child: ModalBarrier(
                          color: style?.scrimColor ?? overlayScrim(theme),
                          semanticsLabel:
                              Localizations.of<MaterialLocalizations>(
                                context,
                                MaterialLocalizations,
                              )?.modalBarrierDismissLabel ??
                              'Dismiss',
                          onDismiss: closeSidebars,
                        ),
                      ),
                    ),
                  ),

                // Mobile Left Sidebar Drawer
                if (isMobile && leftSidebar != null)
                  AnimatedPositionedDirectional(
                    duration: motionOf(context, style?.duration),
                    curve: theme.motionCurve,
                    top: 0,
                    bottom: 0,
                    start: _internalLeftOpen
                        ? 0
                        : -drawerWidth(widget.leftSidebarWidth),
                    width: drawerWidth(widget.leftSidebarWidth),
                    child: _drawer(
                      _left,
                      leftSidebar,
                      open: _internalLeftOpen,
                      style: style,
                    ),
                  ),

                // Mobile Right Sidebar Drawer
                if (isMobile && rightSidebar != null)
                  AnimatedPositionedDirectional(
                    duration: motionOf(context, style?.duration),
                    curve: theme.motionCurve,
                    top: 0,
                    bottom: 0,
                    end: _internalRightOpen
                        ? 0
                        : -drawerWidth(widget.rightSidebarWidth),
                    width: drawerWidth(widget.rightSidebarWidth),
                    child: _drawer(
                      _right,
                      rightSidebar,
                      open: _internalRightOpen,
                      style: style,
                    ),
                  ),
              ],
            ),
          ),
        );

        return _ShellScope(
          layout: RefractionAppShellLayout(
            width: constraints.maxWidth,
            isMobile: isMobile,
            isTablet: _breakpoint == _Breakpoint.tablet,
            hasLeftSidebar: leftSidebar != null,
            leftSidebarOpen: isMobile && _internalLeftOpen,
            leftSidebarCollapsed: !isMobile && _leftCollapsed,
            rightSidebarOpen: isMobile && _internalRightOpen,
          ),
          style: style,
          text: shellText(this.context, theme, theme.colors.foreground),
          child: shell,
        );
      },
    );
  }

  /// The left sidebar beside the page. Its width follows
  /// [RefractionAppShell.leftSidebarCollapsed] within the theme's motion, and
  /// another width that the app gives it at once.
  Widget _besidePage(Widget sidebar, RefractionAppShellStyle? style) {
    final collapsed = _leftCollapsed;
    final width = collapsed
        ? widget.leftSidebarCollapsedWidth
        : widget.leftSidebarWidth;
    return TweenAnimationBuilder<double>(
      duration: motionOf(context, style?.duration),
      curve: context.refractionTheme.motionCurve,
      tween: Tween(end: collapsed ? 1 : 0),
      builder: (context, share, child) {
        final shown = lerpDouble(
          widget.leftSidebarWidth,
          widget.leftSidebarCollapsedWidth,
          share,
        )!;
        return SizedBox(
          width: math.max(0, shown),
          child: ClipRect(
            clipBehavior: shown == width ? Clip.none : Clip.hardEdge,
            // On the way there is already room for the final width, so that
            // nothing in the sidebar moves or overflows.
            child: OverflowBox(
              alignment: AlignmentDirectional.topStart,
              minWidth: width,
              maxWidth: math.max(width, shown),
              child: child,
            ),
          ),
        );
      },
      child: RailScope(
        collapsed: collapsed,
        child: _surface(
          _left,
          sidebar,
          style: style,
          fill: style?.sidebarBackground,
        ),
      ),
    );
  }

  /// The fill, the text and the line of a sidebar, beside the page or over it.
  /// The line lies behind what is in the sidebar, so that a sidebar with a line
  /// of its own does not show two.
  Widget _surface(
    _Drawer drawer,
    Widget sidebar, {
    required RefractionAppShellStyle? style,
    required Color? fill,
  }) {
    final theme = context.refractionTheme;
    final line = shellLine(
      theme,
      color: style?.sidebarBorderColor ?? theme.colors.sidebarBorder,
      width: style?.borderWidth,
    );
    return Material(
      color: fill ?? theme.colors.sidebarBackground,
      textStyle: shellText(
        context,
        theme,
        style?.sidebarForeground ?? theme.colors.sidebarForeground,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: drawer == _left
              ? BorderDirectional(end: line)
              : BorderDirectional(start: line),
        ),
        // The landmark moves with what is in it, from beside the page into the
        // drawer and back.
        child: KeyedSubtree(
          key: drawer.content,
          child: Semantics(
            role: drawer == _left
                ? SemanticsRole.navigation
                : SemanticsRole.complementary,
            label: drawer == _left ? 'Sidebar' : 'Secondary',
            container: true,
            explicitChildNodes: true,
            child: sidebar,
          ),
        ),
      ),
    );
  }

  /// A sidebar over the page. A closed one is still there, beyond the edge, and
  /// neither the keyboard nor a screen reader gets to it.
  Widget _drawer(
    _Drawer drawer,
    Widget sidebar, {
    required bool open,
    required RefractionAppShellStyle? style,
  }) {
    return ExcludeFocus(
      excluding: !open,
      child: ExcludeSemantics(
        excluding: !open,
        child: Focus(
          focusNode: drawer.focus,
          includeSemantics: false,
          child: DecoratedBox(
            decoration: BoxDecoration(
              boxShadow: open
                  ? style?.drawerShadow ?? context.refractionTheme.elevationLg
                  : null,
            ),
            child: _surface(
              drawer,
              sidebar,
              style: style,
              fill: style?.drawerBackground ?? style?.sidebarBackground,
            ),
          ),
        ),
      ),
    );
  }
}

/// What a shell remembers of one sidebar.
class _Drawer {
  /// Keeps what is in the sidebar when it becomes a drawer, and back.
  final content = GlobalKey();

  /// Holds the focus while the drawer is open and nothing in it does.
  final focus = FocusNode(skipTraversal: true);
}

/// Tells the parts of a shell what it shows and how it looks.
class _ShellScope extends InheritedWidget {
  final RefractionAppShellLayout layout;
  final RefractionAppShellStyle? style;

  /// The text of the page, as it is around the shell.
  final TextStyle text;

  const _ShellScope({
    required this.layout,
    required this.style,
    required this.text,
    required super.child,
  });

  static _ShellScope? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ShellScope>();

  /// The style of the shell around [context], or the theme's outside of one.
  static RefractionAppShellStyle? styleOf(BuildContext context) {
    final scope = of(context);
    return scope == null
        ? RefractionComponentStyle.resolve<RefractionAppShellStyle>(
            context,
            null,
          )
        : scope.style;
  }

  /// The text of a part of the shell around [context].
  static TextStyle textOf(BuildContext context) {
    final theme = context.refractionTheme;
    final color = theme.colors.foreground;
    return of(context)?.text ?? shellText(context, theme, color);
  }

  @override
  bool updateShouldNotify(_ShellScope oldWidget) =>
      text != oldWidget.text ||
      layout != oldWidget.layout ||
      style != oldWidget.style;
}

/// The bar at the top of a [RefractionAppShell]. On a phone it starts with a
/// button that opens the left sidebar, if the shell has one.
///
/// ```dart
/// RefractionAppShellHeader(
///   child: Row(
///     mainAxisAlignment: MainAxisAlignment.spaceBetween,
///     children: [
///       const Text('Orders'),
///       RefractionButton(onPressed: add, child: const Text('New order')),
///     ],
///   ),
/// )
/// ```
///
/// See also:
///
///  * [RefractionNavbar], a bar with a logo, links and actions.
class RefractionAppShellHeader extends StatelessWidget {
  /// What stands in the bar, after the button.
  final Widget? child;

  /// Leaves out the button that opens the left sidebar on a phone, for an app
  /// whose places are all in its [RefractionAppShell.mobileNav].
  final bool hideToggle;

  /// The name of that button.
  final String toggleLabel;

  /// The height of the bar. Text that is larger than usual makes it higher.
  final double height;

  /// Creates the bar at the top of a shell.
  const RefractionAppShellHeader({
    super.key,
    this.child,
    this.hideToggle = false,
    this.toggleLabel = 'Toggle sidebar',
    this.height = 56,
  });

  /// A finger gets 44 pixels. The bar begins earlier by the room around the
  /// icon, so that the icon and not its box lines up with the content below.
  static const double _toggleSize = 44;
  static const double _toggleIconSize = 20;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = _ShellScope.styleOf(context);
    final layout = RefractionAppShell.layoutOf(context);
    final showToggle =
        !hideToggle &&
        layout != null &&
        layout.isMobile &&
        layout.hasLeftSidebar;

    final padding =
        (style?.headerPadding ??
                EdgeInsets.symmetric(horizontal: theme.spacingLg))
            .resolve(Directionality.of(context));
    const reach = (_toggleSize - _toggleIconSize) / 2;
    final line = shellLine(
      theme,
      color: style?.headerBorderColor,
      width: style?.borderWidth,
    );
    final ltr = Directionality.of(context) == TextDirection.ltr;

    return Material(
      color: style?.headerBackground ?? theme.colors.background,
      child: Container(
        decoration: BoxDecoration(border: Border(bottom: line)),
        child: SafeArea(
          bottom: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              // The line below is part of the height.
              minHeight: math.max(0, height - line.width),
            ),
            child: Padding(
              padding: showToggle
                  ? padding.copyWith(
                      left: ltr ? math.max(0, padding.left - reach) : null,
                      right: ltr ? null : math.max(0, padding.right - reach),
                    )
                  : padding,
              child: Row(
                spacing: theme.spacingXs,
                children: [
                  if (showToggle)
                    _SidebarToggle(
                      label: toggleLabel,
                      size: _toggleSize,
                      iconSize: _toggleIconSize,
                      open: layout.leftSidebarOpen,
                      onPressed: RefractionAppShell.of(
                        context,
                      )!.toggleLeftSidebar,
                      style: style,
                    ),
                  if (child case final child?)
                    Expanded(
                      child: DefaultTextStyle.merge(
                        style: _ShellScope.textOf(context),
                        child: child,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The button in the header of a phone, three lines without a fill.
class _SidebarToggle extends StatelessWidget {
  final String label;
  final double size;
  final double iconSize;
  final bool open;
  final VoidCallback onPressed;
  final RefractionAppShellStyle? style;

  const _SidebarToggle({
    required this.label,
    required this.size,
    required this.iconSize,
    required this.open,
    required this.onPressed,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final foreground = style?.toggleForeground ?? theme.colors.foreground;
    final hoverFill = style?.toggleHoverBackground ?? theme.colors.muted;
    final radius =
        style?.toggleBorderRadius ?? BorderRadius.circular(theme.buttonRadius);
    final ringWidth = theme.focusRingWidth;
    return PressLook(
      onPressed: onPressed,
      builder: (context, hovered, focused, pressed) => Semantics(
        label: label,
        expanded: open,
        excludeSemantics: true,
        child: Container(
          width: size,
          height: size,
          foregroundDecoration: focusRing(
            shown: focused,
            color: style?.focusRingColor ?? theme.colors.ring,
            width: ringWidth,
            borderRadius: radius,
            gap: -ringWidth,
          ),
          child: AnimatedContainer(
            duration: motionOf(context, style?.duration),
            curve: theme.motionCurve,
            decoration: BoxDecoration(
              color: pressed
                  ? style?.togglePressedBackground ??
                        PressLook.fill(hoverFill, foreground)
                  : hovered
                  ? hoverFill
                  : hoverFill.withValues(alpha: 0),
              borderRadius: radius,
            ),
            child: RefractionIcon(
              RefractionIcons.menuWide,
              size: iconSize,
              color: foreground,
            ),
          ),
        ),
      ),
    );
  }
}

/// The page in a [RefractionAppShell]: it scrolls, and has the same room around
/// it on every page. The room at the sides grows with the shell.
///
/// Give a list that scrolls by itself to [RefractionAppShell.content] as it is.
class RefractionAppShellContent extends StatelessWidget {
  /// The page.
  final Widget child;

  /// The greatest width of the page with the room around it, which keeps long
  /// lines readable. The scrollbar stays at the edge.
  final double? maxWidth;

  /// Scrolls the page.
  final ScrollController? controller;

  /// What a screen reader calls the page. Two shells in one window need a name
  /// for each.
  final String? semanticLabel;

  /// Creates the page in a shell.
  const RefractionAppShellContent({
    super.key,
    required this.child,
    this.maxWidth,
    this.controller,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = _ShellScope.styleOf(context);
    final width =
        RefractionAppShell.layoutOf(context)?.width ??
        MediaQuery.sizeOf(context).width;
    final gutter = shellGutter(
      width,
      theme,
      gutter: style?.gutter,
      gutterSm: style?.gutterSm,
      gutterLg: style?.gutterLg,
    );
    return Semantics(
      role: SemanticsRole.main,
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          controller: controller,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: math.min(
                  constraints.maxWidth,
                  maxWidth ?? double.infinity,
                ),
                maxWidth: maxWidth ?? double.infinity,
                minHeight: constraints.maxHeight.isFinite
                    ? constraints.maxHeight
                    : 0,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: gutter,
                  vertical: style?.contentPaddingY ?? theme.spacingXl,
                ),
                child: DefaultTextStyle.merge(
                  style: _ShellScope.textOf(context),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A bar for the places people go to most, at the bottom of a phone. It goes in
/// the [RefractionAppShell.mobileNav] of a shell.
///
/// See also:
///
///  * [RefractionBottomNav], which has the tabs and their look too.
class RefractionAppShellMobileNav extends StatelessWidget {
  /// The places, with the same room between them.
  final List<Widget> children;

  /// What a screen reader calls the bar.
  final String semanticLabel;

  /// Creates a bar for the bottom of a phone.
  const RefractionAppShellMobileNav({
    super.key,
    required this.children,
    this.semanticLabel = 'Mobile navigation',
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = _ShellScope.styleOf(context);
    final line = shellLine(
      theme,
      color: style?.mobileNavBorderColor,
      width: style?.borderWidth,
    );
    return DockedBar(
      child: Semantics(
        role: SemanticsRole.navigation,
        container: true,
        explicitChildNodes: true,
        label: semanticLabel,
        child: Material(
          color: style?.mobileNavBackground ?? theme.colors.background,
          textStyle: _ShellScope.textOf(context),
          child: DecoratedBox(
            decoration: BoxDecoration(border: Border(top: line)),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.only(top: line.width),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: math.max(
                      0,
                      (style?.mobileNavHeight ?? 56) - line.width,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: children,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
