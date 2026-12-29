import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../internal/focus_ring.dart';
import '../internal/frame_safe_notifier.dart';
import '../internal/label_tooltip.dart';
import '../internal/overlay_surface.dart';
import '../internal/press_look.dart';
import '../internal/theme_measures.dart';
import '../internal/touch_area.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../internal/line_icons.dart';

/// The look of a [RefractionCollapsibleRail]. What a field leaves out comes from
/// the theme's tokens. What is in the rail brings its own look, and its two
/// widths are given to the widget.
class RefractionCollapsibleRailStyle
    extends RefractionComponentStyle<RefractionCollapsibleRailStyle> {
  /// What dims the page beside a rail that lies over it.
  final Color? scrimColor;

  /// The fill of that rail, where what is in it has none.
  final Color? overlayBackground;

  /// The text and icons of that rail, where they have no colour of their own.
  final Color? overlayForeground;

  /// The shadow of that rail.
  final List<BoxShadow>? overlayShadow;

  /// The time a change of width or colour takes.
  final Duration? duration;

  /// The width and height of the round button, half of which hangs over the
  /// page.
  final double? toggleSize;

  /// The corners of the round button.
  final BorderRadius? toggleBorderRadius;

  /// The fill of the round button. Left out, it and the other colours of the
  /// button follow the tone of the rail.
  final Color? toggleBackground;

  /// The fill of the round button under the mouse.
  final Color? toggleHoverBackground;

  /// The fill of the round button while it is held down.
  final Color? togglePressedBackground;

  /// The arrow in the round button.
  final Color? toggleForeground;

  /// The arrow under the mouse.
  final Color? toggleHoverForeground;

  /// The line around the round button.
  final Color? toggleBorderColor;

  /// The width of that line. Zero leaves it out.
  final double? toggleBorderWidth;

  /// The shadow of the round button.
  final List<BoxShadow>? toggleShadow;

  /// The ring around the round button while it has the keyboard focus.
  final Color? focusRingColor;

  /// The width of that ring.
  final double? focusRingWidth;

  /// Creates a style. Everything is optional.
  const RefractionCollapsibleRailStyle({
    this.scrimColor,
    this.overlayBackground,
    this.overlayForeground,
    this.overlayShadow,
    this.duration,
    this.toggleSize,
    this.toggleBorderRadius,
    this.toggleBackground,
    this.toggleHoverBackground,
    this.togglePressedBackground,
    this.toggleForeground,
    this.toggleHoverForeground,
    this.toggleBorderColor,
    this.toggleBorderWidth,
    this.toggleShadow,
    this.focusRingColor,
    this.focusRingWidth,
  });

  @override
  RefractionCollapsibleRailStyle merge(RefractionCollapsibleRailStyle? other) {
    if (other == null) return this;
    return RefractionCollapsibleRailStyle(
      scrimColor: scrimColor ?? other.scrimColor,
      overlayBackground: overlayBackground ?? other.overlayBackground,
      overlayForeground: overlayForeground ?? other.overlayForeground,
      overlayShadow: overlayShadow ?? other.overlayShadow,
      duration: duration ?? other.duration,
      toggleSize: toggleSize ?? other.toggleSize,
      toggleBorderRadius: toggleBorderRadius ?? other.toggleBorderRadius,
      toggleBackground: toggleBackground ?? other.toggleBackground,
      toggleHoverBackground:
          toggleHoverBackground ?? other.toggleHoverBackground,
      togglePressedBackground:
          togglePressedBackground ?? other.togglePressedBackground,
      toggleForeground: toggleForeground ?? other.toggleForeground,
      toggleHoverForeground:
          toggleHoverForeground ?? other.toggleHoverForeground,
      toggleBorderColor: toggleBorderColor ?? other.toggleBorderColor,
      toggleBorderWidth: toggleBorderWidth ?? other.toggleBorderWidth,
      toggleShadow: toggleShadow ?? other.toggleShadow,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      focusRingWidth: focusRingWidth ?? other.focusRingWidth,
    );
  }
}

/// Whether a [RefractionCollapsibleRail] is wide or small, and in a narrow
/// window whether it is open over the page.
class RefractionCollapsibleRailController extends FrameSafeNotifier {
  /// Called when the reader makes the rail of a wide window small or wide, such
  /// as to remember it. What it is in a narrow window is not remembered.
  final ValueChanged<bool>? onCollapsedChanged;

  /// Creates a controller. Give [collapsed] what [onCollapsedChanged] told last.
  RefractionCollapsibleRailController({
    bool collapsed = false,
    this.onCollapsedChanged,
  }) : _collapsed = collapsed,
       _chosen = collapsed;

  bool _overlay = false;
  bool _open = true;
  bool _collapsed;

  /// What the reader chose in a wide window.
  bool _chosen;

  /// Whether the window is so narrow that the rail lies over the page.
  bool get isOverlay => _overlay;

  /// Whether the rail is on screen. In a wide window it always is.
  bool get isOpen => _open;

  /// Whether the rail is small, with room for icons only.
  bool get isCollapsed => _collapsed;

  void _set({bool? open, required bool collapsed}) {
    final changed = collapsed != _collapsed;
    if (!changed && (open ?? _open) == _open) return;
    _open = open ?? _open;
    _collapsed = collapsed;
    if (changed && !_overlay) {
      _chosen = collapsed;
      onCollapsedChanged?.call(collapsed);
    }
    notifyListeners();
  }

  void _setOverlay(bool overlay) {
    if (overlay == _overlay) return;
    _overlay = overlay;
    _open = !overlay;
    _collapsed = overlay || _chosen;
    notifyListeners();
  }

  /// Makes the rail wide.
  void expand() => _set(collapsed: false);

  /// Makes the rail small.
  void collapse() => _set(collapsed: true);

  /// Makes a small rail wide and a wide one small. A rail that is closed opens.
  void toggle() => _open ? _set(collapsed: !_collapsed) : open();

  /// Opens the rail over the page of a narrow window.
  void open() {
    if (_overlay && !_open) _set(open: true, collapsed: true);
  }

  /// Closes the rail over the page of a narrow window.
  void close() {
    if (_overlay && _open) _set(open: false, collapsed: true);
  }
}

/// The surface that a [RefractionCollapsibleRail] is drawn on, which the button
/// on its edge matches.
enum RefractionRailTone {
  /// A plain surface.
  normal,

  /// The tertiary surface.
  tertiary,
}

/// A page with a rail at its side that can be made small, with room for icons
/// only.
///
/// In a window narrower than [breakpoint] the rail is hidden, and
/// [RefractionCollapsibleRailController.open] slides it over the page. A press
/// beside it or the Escape key closes it again.
///
/// A press on an empty place of the rail makes it small or wide, as does the
/// round button on its edge. A press on something that is turned off does
/// nothing.
///
/// ```dart
/// RefractionCollapsibleRail(
///   controller: controller,
///   railBuilder: (context) => Navigation(small: controller.isCollapsed),
///   child: page,
/// )
/// ```
class RefractionCollapsibleRail extends StatefulWidget {
  /// The width and height of the round button.
  static const double _toggleSize = 24;

  /// How far beside the round button a press still is one on it.
  static const double _pressReach = 8;

  /// The least a finger needs to press the round button.
  static const double _fingerArea = 44;

  /// Knows how wide the rail is.
  final RefractionCollapsibleRailController controller;

  /// What is in the rail. It is built again when the rail changes, with its new
  /// width.
  final WidgetBuilder railBuilder;

  /// The page beside the rail.
  final Widget child;

  /// The width of the rail.
  final double expandedWidth;

  /// The width of a small rail.
  final double collapsedWidth;

  /// The width of a window below which the rail lies over the page.
  final double breakpoint;

  /// The surface that the rail is drawn on.
  final RefractionRailTone tone;

  /// Whether there is a round button on the edge of the rail.
  final bool showEdgeToggle;

  /// The name of the round button on a small rail.
  final String expandLabel;

  /// The name of the round button on a wide rail.
  final String collapseLabel;

  /// The name of the place beside an open rail, which closes it.
  final String closeLabel;

  /// The look of this one rail. What it leaves out comes from the
  /// [RefractionCollapsibleRailStyle] of the theme, and then from its tokens.
  final RefractionCollapsibleRailStyle? style;

  /// Creates a page with a rail at its side.
  const RefractionCollapsibleRail({
    super.key,
    required this.controller,
    required this.railBuilder,
    required this.child,
    this.expandedWidth = 224,
    this.collapsedWidth = 64,
    this.breakpoint = 768,
    this.tone = RefractionRailTone.normal,
    this.showEdgeToggle = true,
    this.expandLabel = 'Expand navigation',
    this.collapseLabel = 'Collapse navigation',
    this.closeLabel = 'Close navigation',
    this.style,
  });

  @override
  State<RefractionCollapsibleRail> createState() =>
      _RefractionCollapsibleRailState();
}

class _RefractionCollapsibleRailState extends State<RefractionCollapsibleRail> {
  final _railFocus = FocusNode(skipTraversal: true);
  FocusNode? _opener;
  late bool _wasOpen;

  RefractionCollapsibleRailController get _rail => widget.controller;

  bool get _isOverlayOpen => _rail.isOverlay && _rail.isOpen;

  @override
  void initState() {
    super.initState();
    _wasOpen = _isOverlayOpen;
    _rail.addListener(_onChange);
    // Escape closes the open rail wherever the focus is, unless what has it
    // uses the key itself.
    FocusManager.instance.addLateKeyEventHandler(_onKey);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _measure();
  }

  @override
  void didUpdateWidget(RefractionCollapsibleRail old) {
    super.didUpdateWidget(old);
    if (old.controller != _rail) {
      old.controller.removeListener(_onChange);
      _rail.addListener(_onChange);
      _wasOpen = _isOverlayOpen;
    }
    _measure();
  }

  @override
  void dispose() {
    FocusManager.instance.removeLateKeyEventHandler(_onKey);
    _rail.removeListener(_onChange);
    _railFocus.dispose();
    super.dispose();
  }

  void _measure() =>
      _rail._setOverlay(MediaQuery.sizeOf(context).width < widget.breakpoint);

  void _onChange() {
    final open = _isOverlayOpen;
    if (open != _wasOpen) {
      _wasOpen = open;
      if (open) _opener = FocusManager.instance.primaryFocus;
      final opener = _opener;
      // What gets the focus can only take it once it is no longer excluded.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || open != _isOverlayOpen) return;
        if (open) {
          (_railFocus.traversalDescendants.firstOrNull ?? _railFocus)
              .requestFocus();
        } else if (opener?.context?.mounted ?? false) {
          opener!.requestFocus();
        }
      });
      if (!open) _opener = null;
    }
    setState(() {});
  }

  KeyEventResult _onKey(KeyEvent event) {
    if (!_isOverlayOpen ||
        // What lies over this page has the key.
        !(ModalRoute.isCurrentOf(context) ?? true) ||
        event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    _rail.close();
    return KeyEventResult.handled;
  }

  /// A press on an empty place of the rail. What is turned off is not empty.
  void _onRailPress(BuildContext rail, TapUpDetails details) {
    final box = rail.findRenderObject()! as RenderBox;
    final hit = BoxHitTestResult();
    box.hitTest(hit, position: details.localPosition);
    final turnedOff = hit.path.any(
      (entry) => switch (entry.target) {
        RenderSemanticsAnnotations(:final properties) =>
          properties.enabled == false,
        _ => false,
      },
    );
    if (!turnedOff) _rail.toggle();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final overlay = _rail.isOverlay;
    final overlayOpen = _isOverlayOpen;
    final hidden = overlay && !_rail.isOpen;
    final duration = motionOf(context, style?.duration);
    final half =
        (style?.toggleSize ?? RefractionCollapsibleRail._toggleSize) / 2;
    final byFinger = TouchArea.byFinger(context);
    // How far the button's press area goes past the edge of the rail.
    final reach = byFinger
        ? math.max(
            RefractionCollapsibleRail._pressReach,
            RefractionCollapsibleRail._fingerArea / 2 - half,
          )
        : RefractionCollapsibleRail._pressReach;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wanted = _rail.isCollapsed
            ? widget.collapsedWidth
            : widget.expandedWidth;
        // Beside an open rail there is always a place to press to close it.
        final width = overlay
            ? math.min(wanted, constraints.maxWidth * 0.8)
            : wanted;

        return Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            AnimatedPositionedDirectional(
              duration: duration,
              curve: theme.motionCurve,
              start: overlay ? 0 : width,
              end: 0,
              top: 0,
              bottom: 0,
              child: ExcludeFocus(excluding: overlayOpen, child: widget.child),
            ),
            if (overlayOpen)
              _Shade(
                color: style?.scrimColor ?? overlayScrim(theme),
                label: widget.closeLabel,
                duration: duration,
                onPressed: _rail.close,
              ),
            AnimatedPositionedDirectional(
              key: const ValueKey('rail'),
              duration: duration,
              curve: theme.motionCurve,
              // The button hangs over the edge, and only a press inside the
              // box of its parent reaches it. A closed rail moves by its own
              // width, so the button goes at once.
              start: hidden ? -width : 0,
              width: width + half + reach,
              top: 0,
              bottom: 0,
              child: ExcludeFocus(
                excluding: hidden,
                child: ExcludeSemantics(
                  excluding: hidden,
                  child: Semantics(
                    container: true,
                    explicitChildNodes: true,
                    role: SemanticsRole.complementary,
                    child: Focus(
                      focusNode: _railFocus,
                      canRequestFocus: overlayOpen,
                      includeSemantics: false,
                      // Inside the rail the key is the rail's before it is
                      // the app's.
                      onKeyEvent: (_, event) => _onKey(event),
                      child: Stack(
                        children: [
                          PositionedDirectional(
                            start: 0,
                            end: half + reach,
                            top: 0,
                            bottom: 0,
                            child: MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: Builder(
                                builder: (rail) => GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  excludeFromSemantics: true,
                                  onTapUp: (details) =>
                                      _onRailPress(rail, details),
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: overlay
                                          ? style?.overlayBackground ??
                                                theme.colors.card
                                          : null,
                                      boxShadow: overlayOpen
                                          ? style?.overlayShadow ??
                                                theme.elevationLg
                                          : null,
                                    ),
                                    child: _overlayText(
                                      overlay
                                          ? style?.overlayForeground ??
                                                theme.colors.cardForeground
                                          : null,
                                      child: Builder(
                                        builder: widget.railBuilder,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (widget.showEdgeToggle && !hidden)
                            PositionedDirectional(
                              end: reach,
                              top: 12,
                              child: TouchArea(
                                least: byFinger
                                    ? RefractionCollapsibleRail._fingerArea
                                    : 0,
                                reach: RefractionCollapsibleRail._pressReach,
                                mouse: true,
                                child: _toggle(style),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// The text and icons in the rail. The widgets around them are always there,
  /// so that what is in the rail keeps its state when the window changes.
  Widget _overlayText(Color? color, {required Widget child}) =>
      DefaultTextStyle.merge(
        style: TextStyle(color: color),
        child: IconTheme.merge(
          data: IconThemeData(color: color),
          child: child,
        ),
      );

  Widget _toggle(RefractionCollapsibleRailStyle? style) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final collapsed = _rail.isCollapsed;
    final label = collapsed ? widget.expandLabel : widget.collapseLabel;
    final (
      fill,
      hoverFill,
      pressedFill,
      arrow,
      hoverArrow,
      edge,
    ) = switch (widget.tone) {
      RefractionRailTone.normal => (
        colors.card,
        colors.muted,
        PressLook.fill(colors.muted, colors.foreground),
        colors.mutedForeground,
        colors.foreground,
        colors.border,
      ),
      RefractionRailTone.tertiary => (
        colors.tertiary,
        colors.primary,
        Color.lerp(colors.primary, colors.primaryForeground, 0.12)!,
        colors.tertiaryForeground,
        colors.primaryForeground,
        colors.borderSubtle,
      ),
    };
    final line = style?.toggleBorderWidth ?? theme.lineWidth;
    final size = style?.toggleSize ?? RefractionCollapsibleRail._toggleSize;
    final corners =
        style?.toggleBorderRadius ?? BorderRadius.circular(theme.radiusPill);
    return LabelTooltip(
      label: label,
      child: PressLook(
        onPressed: _rail.toggle,
        builder: (context, hovered, focused, pressed) => Semantics(
          label: label,
          expanded: !collapsed,
          child: AnimatedContainer(
            duration: motionOf(context, style?.duration),
            curve: theme.motionCurve,
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: pressed
                  ? style?.togglePressedBackground ?? pressedFill
                  : hovered
                  ? style?.toggleHoverBackground ?? hoverFill
                  : style?.toggleBackground ?? fill,
              borderRadius: corners,
              border: line == 0
                  ? null
                  : Border.all(
                      color: style?.toggleBorderColor ?? edge,
                      width: line,
                    ),
              boxShadow: style?.toggleShadow ?? theme.elevationSm,
            ),
            foregroundDecoration: focusRing(
              shown: focused,
              color: style?.focusRingColor ?? colors.ring,
              width: style?.focusRingWidth ?? theme.focusRingWidth,
              borderRadius: corners,
            ),
            // The arrow points the other way when read from right to left.
            child: RefractionIcon(
              collapsed
                  ? RefractionIcons.railForward
                  : RefractionIcons.railBack,
              mirrorsInRtl: true,
              size: 12,
              color: hovered || pressed
                  ? style?.toggleHoverForeground ?? hoverArrow
                  : style?.toggleForeground ?? arrow,
            ),
          ),
        ),
      ),
    );
  }
}

/// The shade over the page beside an open rail. A press on it closes the rail.
class _Shade extends StatelessWidget {
  final Color color;
  final String label;
  final Duration duration;
  final VoidCallback onPressed;

  const _Shade({
    required this.color,
    required this.label,
    required this.duration,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    // What is under the shade is not read, and the shade is a button to a
    // screen reader on every system.
    return BlockSemantics(
      child: Semantics(
        container: true,
        button: true,
        label: label,
        onTap: onPressed,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: onPressed,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: duration,
              curve: Curves.easeOut,
              builder: (context, opacity, child) =>
                  Opacity(opacity: opacity, child: child),
              child: ColoredBox(color: color, child: const SizedBox.expand()),
            ),
          ),
        ),
      ),
    );
  }
}
