import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../internal/focus_ring.dart';
import '../internal/overlay_surface.dart';
import '../internal/rail_scope.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionAppShell]. What a field leaves out comes from the
/// theme's tokens. What is in the shell brings its own look, and the widths of
/// the sidebars are given to the widget.
class RefractionAppShellStyle
    extends RefractionComponentStyle<RefractionAppShellStyle> {
  /// The fill behind everything.
  final Color? background;

  /// The fill of a sidebar while it lies over the page.
  final Color? drawerBackground;

  /// The shadow of that sidebar.
  final List<BoxShadow>? drawerShadow;

  /// What dims the page behind it.
  final Color? scrimColor;

  /// Creates a style. Everything is optional.
  const RefractionAppShellStyle({
    this.background,
    this.drawerBackground,
    this.drawerShadow,
    this.scrimColor,
  });

  @override
  RefractionAppShellStyle merge(RefractionAppShellStyle? other) {
    if (other == null) return this;
    return RefractionAppShellStyle(
      background: background ?? other.background,
      drawerBackground: drawerBackground ?? other.drawerBackground,
      drawerShadow: drawerShadow ?? other.drawerShadow,
      scrimColor: scrimColor ?? other.scrimColor,
    );
  }
}

/// A comprehensive layout shell for Refraction UI applications.
///
/// `RefractionAppShell` implements a standard application frame comprising a
/// [header], [footer], [leftSidebar], [rightSidebar], and main [content].
///
/// On viewports wider than [mobileBreakpoint], the sidebars are displayed
/// persistently alongside the content. On narrower viewports, they collapse
/// into off-canvas drawers that slide in when toggled. A press beside an open
/// drawer or the Escape key closes it.
///
/// In a right-to-left app the left sidebar is on the right.
///
/// Example:
/// ```dart
/// RefractionAppShell(
///   header: RefractionNavbar(...),
///   leftSidebar: RefractionSidebar(...),
///   content: const Center(child: Text('Main Content')),
/// )
/// ```
class RefractionAppShell extends StatefulWidget {
  /// The widget displayed at the top of the application shell.
  final Widget? header;

  /// The widget displayed at the bottom of the application shell.
  final Widget? footer;

  /// The widget displayed on the left side of the screen.
  final Widget? leftSidebar;

  /// The widget displayed on the right side of the screen.
  final Widget? rightSidebar;

  /// The primary content area of the application.
  final Widget content;

  /// The viewport width at which sidebars collapse into drawers.
  final double mobileBreakpoint;

  /// Whether the left sidebar drawer is open on mobile viewports.
  final bool isLeftSidebarOpen;

  /// Callback invoked when the left sidebar drawer's open state changes.
  final ValueChanged<bool>? onLeftSidebarOpenChanged;

  /// Whether the right sidebar drawer is open on mobile viewports.
  final bool isRightSidebarOpen;

  /// Callback invoked when the right sidebar drawer's open state changes.
  final ValueChanged<bool>? onRightSidebarOpenChanged;

  /// Whether the left sidebar reaches the top of the shell, with the [header]
  /// beside it and not above it. In a narrow window, where the sidebar is a
  /// drawer, the header is as wide as the shell either way.
  final bool headerBesideSidebar;

  /// Whether the left sidebar is only [leftSidebarCollapsedWidth] wide, with
  /// room for its icons. A [RefractionSidebar] in it then leaves out its names by
  /// itself. The drawer of a narrow window keeps the full width and the names.
  final bool leftSidebarCollapsed;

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
    this.leftSidebar,
    this.rightSidebar,
    required this.content,
    this.mobileBreakpoint = 768.0,
    this.isLeftSidebarOpen = false,
    this.onLeftSidebarOpenChanged,
    this.isRightSidebarOpen = false,
    this.onRightSidebarOpenChanged,
    this.headerBesideSidebar = false,
    this.leftSidebarCollapsed = false,
    this.leftSidebarCollapsedWidth = 72.0,
    this.leftSidebarWidth = 280.0,
    this.rightSidebarWidth = 280.0,
    this.style,
  });

  /// Retrieves the nearest [RefractionAppShellState] from the given [context].
  static RefractionAppShellState? of(BuildContext context) {
    return context.findAncestorStateOfType<RefractionAppShellState>();
  }

  @override
  State<RefractionAppShell> createState() => RefractionAppShellState();
}

class RefractionAppShellState extends State<RefractionAppShell> {
  late bool _internalLeftOpen;
  late bool _internalRightOpen;

  final _left = _Drawer();
  final _right = _Drawer();

  /// What had the focus when a drawer was opened.
  FocusNode? _opener;
  bool _overlayShown = false;

  @override
  void initState() {
    super.initState();
    _internalLeftOpen = widget.isLeftSidebarOpen;
    _internalRightOpen = widget.isRightSidebarOpen;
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
    if (widget.isLeftSidebarOpen != oldWidget.isLeftSidebarOpen) {
      _internalLeftOpen = widget.isLeftSidebarOpen;
    }
    if (widget.isRightSidebarOpen != oldWidget.isRightSidebarOpen) {
      _internalRightOpen = widget.isRightSidebarOpen;
    }
  }

  /// Toggles the left sidebar drawer on mobile viewports.
  void toggleLeftSidebar() {
    final newState = !_internalLeftOpen;
    if (widget.onLeftSidebarOpenChanged != null) {
      widget.onLeftSidebarOpenChanged!(newState);
    } else {
      setState(() => _internalLeftOpen = newState);
    }
  }

  /// Toggles the right sidebar drawer on mobile viewports.
  void toggleRightSidebar() {
    final newState = !_internalRightOpen;
    if (widget.onRightSidebarOpenChanged != null) {
      widget.onRightSidebarOpenChanged!(newState);
    } else {
      setState(() => _internalRightOpen = newState);
    }
  }

  /// Closes both sidebars.
  void closeSidebars() {
    if (widget.onLeftSidebarOpenChanged != null && _internalLeftOpen) {
      widget.onLeftSidebarOpenChanged!(false);
    } else {
      setState(() => _internalLeftOpen = false);
    }

    if (widget.onRightSidebarOpenChanged != null && _internalRightOpen) {
      widget.onRightSidebarOpenChanged!(false);
    } else {
      setState(() => _internalRightOpen = false);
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
        final isMobile = constraints.maxWidth < widget.mobileBreakpoint;
        final showOverlay =
            isMobile &&
            (leftSidebar != null && _internalLeftOpen ||
                rightSidebar != null && _internalRightOpen);
        _moveFocus(overlayShown: showOverlay);

        // Beside an open drawer there is always a place to press to close it.
        double drawerWidth(double width) =>
            math.min(width, constraints.maxWidth * 0.85);

        return Focus(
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
                      if (!widget.headerBesideSidebar) ?widget.header,
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (!isMobile && leftSidebar != null)
                              _besidePage(leftSidebar),
                            Expanded(
                              key: const ValueKey('page'),
                              child: Column(
                                children: [
                                  if (widget.headerBesideSidebar)
                                    ?widget.header,
                                  Expanded(
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Expanded(child: widget.content),
                                        if (!isMobile && rightSidebar != null)
                                          SizedBox(
                                            width: widget.rightSidebarWidth,
                                            child: KeyedSubtree(
                                              key: _right.content,
                                              child: rightSidebar,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      ?widget.footer,
                    ],
                  ),
                ),

                // Mobile Overlay
                if (isMobile)
                  Positioned.fill(
                    child: IgnorePointer(
                      ignoring: !showOverlay,
                      child: AnimatedOpacity(
                        duration: motionOf(context),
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
                    duration: motionOf(context),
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
                    duration: motionOf(context),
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
      },
    );
  }

  /// The left sidebar beside the page. Its width follows
  /// [RefractionAppShell.leftSidebarCollapsed] within the theme's motion, and
  /// another width that the app gives it at once.
  Widget _besidePage(Widget sidebar) {
    final collapsed = widget.leftSidebarCollapsed;
    final width = collapsed
        ? widget.leftSidebarCollapsedWidth
        : widget.leftSidebarWidth;
    return TweenAnimationBuilder<double>(
      duration: motionOf(context),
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
        child: KeyedSubtree(key: _left.content, child: sidebar),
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
    final theme = context.refractionTheme;
    return ExcludeFocus(
      excluding: !open,
      child: ExcludeSemantics(
        excluding: !open,
        child: Focus(
          focusNode: drawer.focus,
          includeSemantics: false,
          child: DecoratedBox(
            decoration: BoxDecoration(
              boxShadow: open ? style?.drawerShadow ?? theme.elevationLg : null,
            ),
            child: Material(
              color: style?.drawerBackground ?? theme.colors.background,
              textStyle: theme.resolvedTypography.body.copyWith(
                color: theme.colors.foreground,
              ),
              child: KeyedSubtree(key: drawer.content, child: sidebar),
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
