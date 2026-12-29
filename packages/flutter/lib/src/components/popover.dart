import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../internal/focus_ring.dart';
import '../internal/frame_safe_notifier.dart';
import '../internal/place_beside.dart';
import '../internal/press_trigger.dart';
import '../internal/theme_measures.dart';
import '../internal/window_media.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'placement.dart';

/// The look of a [RefractionPopover], down to the pixel. What a field leaves
/// out comes from the theme's tokens.
class RefractionPopoverStyle
    extends RefractionComponentStyle<RefractionPopoverStyle> {
  /// The surface.
  final Color? background;

  /// The text and the icons.
  final Color? foreground;

  /// The edge of the surface.
  final Color? borderColor;

  /// The width of the edge.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The upper corners of a sheet on a phone.
  final double? sheetRadius;

  /// The shadows under the surface.
  final List<BoxShadow>? shadow;

  /// The width.
  final double? width;

  /// The room around the content.
  final EdgeInsetsGeometry? padding;

  /// The text of the content, on top of the theme's body text.
  final TextStyle? textStyle;

  /// How long it takes to appear; a sheet takes twice as long.
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionPopoverStyle({
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.sheetRadius,
    this.shadow,
    this.width,
    this.padding,
    this.textStyle,
    this.duration,
  });

  @override
  RefractionPopoverStyle merge(RefractionPopoverStyle? other) {
    if (other == null) return this;
    return RefractionPopoverStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      sheetRadius: sheetRadius ?? other.sheetRadius,
      shadow: shadow ?? other.shadow,
      width: width ?? other.width,
      padding: padding ?? other.padding,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      duration: duration ?? other.duration,
    );
  }
}

/// Opens and closes a [RefractionPopover] from code, such as once the form in
/// it is saved, and tells its listeners when the reader does.
///
/// Whoever creates it disposes of it.
class RefractionPopoverController extends FrameSafeNotifier {
  bool _open = false;

  /// Whether the popover is open.
  bool get isOpen => _open;

  /// Opens the popover.
  void open() => _set(true);

  /// Closes the popover.
  void close() => _set(false);

  /// Opens the popover when it is closed, and closes it when it is open.
  void toggle() => _set(!_open);

  void _set(bool open) {
    if (open == _open) return;
    _open = open;
    if (!isDisposed) notifyListeners();
  }
}

/// A lightweight floating panel anchored to a [trigger] widget.
///
/// `RefractionPopover` mirrors the `RefractionPopover` component from the
/// React and Astro flavours of Refraction UI (a shadcn-equivalent
/// pattern). Tapping the [trigger] opens an [Overlay] containing [content]
/// beside it: below its middle, unless [placement] and [align] say otherwise,
/// and on the opposite side where there is no room. Tapping anywhere else, or
/// Escape, dismisses it. A trigger that is itself a button does its own work as
/// well. A screen reader hears of the trigger as one button that is expanded or
/// collapsed. A [RefractionPopoverController] opens and closes it from code, and
/// so does [close] from a button in the [content].
///
/// Opening moves the focus to the first control in it, and closing gives it
/// back to the trigger. Content that may be higher than the window scrolls by
/// itself.
///
/// The popover paints itself with [RefractionColors.popover] and animates
/// in with a quick scale + fade. It is best suited for medium-density UI
/// such as filter pickers, share menus or quick-edit forms. For longer
/// blocking interactions prefer a dialog instead.
///
/// ```dart
/// RefractionPopover(
///   trigger: RefractionButton(
///     onPressed: () {},
///     child: const Text('Filters'),
///   ),
///   semanticLabel: 'Filters',
///   content: const Text('Filter by status'),
/// );
/// ```
///
/// See also:
///
///  * [RefractionTooltip] for a smaller, hover-only variant.
class RefractionPopover extends StatefulWidget {
  /// The widget the user taps to toggle the popover.
  final Widget trigger;

  /// The content rendered inside the floating panel when open.
  final Widget content;

  /// The side of [trigger] it opens on, where there is room.
  final RefractionPlacement placement;

  /// Which of its edges is in line with [trigger].
  final RefractionPlacementAlign align;

  /// The gap to [trigger]. By default it is 8 pixels.
  final double? sideOffset;

  /// The gap to [trigger] in its `dy`, and a shift along it in its `dx`.
  @Deprecated('Use sideOffset and align')
  final Offset offset;

  /// Whether it is a sheet at the bottom of a window that is narrower than 640
  /// pixels, as wide as the window and above the on-screen keyboard.
  final bool sheetOnPhone;

  /// Whether a press outside closes it. Either way the page around it stays in
  /// use, so the press also does what it was made for. A finger closes it when
  /// it lifts, as it may be starting to scroll.
  final bool closeOnPressOutside;

  /// Whether opening moves the focus to the first control in it, or to the
  /// popover itself.
  final bool focusOnOpen;

  /// Whether closing gives the focus back to [trigger].
  final bool returnFocus;

  /// Called when it opens and when it closes.
  final ValueChanged<bool>? onOpenChanged;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Opens and closes it from code. Without one only the reader does.
  final RefractionPopoverController? controller;

  /// The look of this one popover, before the theme's own popover style.
  final RefractionPopoverStyle? style;

  /// Creates a popover anchored to [trigger] showing [content] when tapped.
  const RefractionPopover({
    super.key,
    required this.trigger,
    required this.content,
    this.placement = RefractionPlacement.bottom,
    this.align = RefractionPlacementAlign.center,
    this.sideOffset,
    @Deprecated('Use sideOffset and align') this.offset = const Offset(0, 8),
    this.sheetOnPhone = false,
    this.closeOnPressOutside = true,
    this.focusOnOpen = true,
    this.returnFocus = true,
    this.onOpenChanged,
    this.semanticLabel,
    this.controller,
    this.style,
  });

  /// Closes the popover that [context] is in, for a button in its content.
  static void close(BuildContext context) => context
      .findAncestorStateOfType<_RefractionPopoverState>()
      ?._controller
      .close();

  @override
  State<RefractionPopover> createState() => _RefractionPopoverState();
}

class _RefractionPopoverState extends State<RefractionPopover> {
  final _panel = OverlayPortalController();
  final _triggerFocus = FocusNode(canRequestFocus: false, skipTraversal: true);
  final _content = FocusNode(debugLabel: 'RefractionPopover');

  /// In place of one from the page.
  late final _own = RefractionPopoverController();

  /// Where the panel went, told by its layout.
  final _side = _Side();

  /// Where a finger went down outside, until it lifts.
  Offset? _touchDown;

  RefractionPopoverController get _controller => widget.controller ?? _own;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_sync);
    if (_controller.isOpen) {
      _panel.show();
      _enter();
    }
  }

  @override
  void didUpdateWidget(RefractionPopover oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = oldWidget.controller ?? _own;
    if (old == _controller) return;
    old
      ..removeListener(_sync)
      ..close();
    _controller.addListener(_sync);
    // A panel cannot come or go in the middle of a build.
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_sync)
      ..close();
    _own.dispose();
    _triggerFocus.dispose();
    _content.dispose();
    super.dispose();
  }

  void _sync() {
    final open = _controller.isOpen;
    if (!mounted || open == _panel.isShowing) return;
    if (!open && _content.hasFocus) {
      if (widget.returnFocus) {
        _triggerFocus.traversalDescendants.firstOrNull?.requestFocus();
      } else {
        // Without this the scope gives it to what had it before: the trigger.
        FocusManager.instance.primaryFocus?.unfocus();
      }
    }
    setState(open ? _panel.show : _panel.hide);
    if (open) _enter();
    widget.onOpenChanged?.call(open);
  }

  /// Moves the focus into it once it is there, unless a field in it has taken
  /// it already.
  void _enter() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted ||
        !widget.focusOnOpen ||
        !_panel.isShowing ||
        _content.hasFocus) {
      return;
    }
    (_content.traversalDescendants.firstOrNull ?? _content).requestFocus();
  });

  /// The presses that reach the page around the panel, not the panel or what
  /// was opened from it. One on the trigger is the trigger's own.
  Widget _outside(Rect trigger) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (event) {
      if (trigger.contains(event.localPosition)) return;
      if (event.kind == PointerDeviceKind.touch) {
        _touchDown = event.localPosition;
      } else {
        _controller.close();
      }
    },
    onPointerUp: (event) {
      final down = _touchDown;
      _touchDown = null;
      if (down == null) return;
      if ((event.localPosition - down).distance <= kTouchSlop) {
        _controller.close();
      }
    },
    onPointerCancel: (_) => _touchDown = null,
    child: const SizedBox.expand(),
  );

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!_panel.isShowing ||
        event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    _controller.close();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onKeyEvent: _onKey,
    child: OverlayPortal.overlayChildLayoutBuilder(
      controller: _panel,
      overlayChildBuilder: _overlay,
      child: PressTrigger(
        isOpen: _panel.isShowing,
        onPressed: _controller.toggle,
        focusNode: _triggerFocus,
        child: widget.trigger,
      ),
    ),
  );

  Widget _overlay(BuildContext context, OverlayChildLayoutInfo info) {
    final media = windowMediaOf(context);
    final isSheet = widget.sheetOnPhone && media.size.width < 640;
    final trigger = MatrixUtils.transformRect(
      info.childPaintTransform,
      Offset.zero & info.childSize,
    );
    final surface = Semantics(
      role: SemanticsRole.dialog,
      container: true,
      explicitChildNodes: true,
      // Flutter web names a dialog only by a label that names the route.
      namesRoute: widget.semanticLabel != null,
      label: widget.semanticLabel,
      child: Focus(
        focusNode: _content,
        skipTraversal: true,
        includeSemantics: false,
        child: _surface(
          context,
          isSheet: isSheet,
          homeBar: media.padding.bottom,
        ),
      ),
    );
    return Stack(
      children: [
        if (widget.closeOnPressOutside)
          Positioned.fill(child: _outside(trigger)),
        if (isSheet)
          Positioned.fill(
            // The top of the page stays in sight.
            top: 64,
            bottom: media.viewInsets.bottom,
            child: Align(alignment: Alignment.bottomCenter, child: surface),
          )
        else
          Positioned.fill(
            child: CustomSingleChildLayout(
              delegate: _Beside(
                trigger: trigger,
                into: _side,
                placement: widget.placement,
                align: widget.align,
                // ignore: deprecated_member_use_from_same_package
                gap: widget.sideOffset ?? widget.offset.dy,
                // ignore: deprecated_member_use_from_same_package
                shift: widget.offset.dx,
                covered: EdgeInsets.only(
                  top: media.padding.top,
                  bottom: math.max(
                    media.padding.bottom,
                    media.viewInsets.bottom,
                  ),
                ),
                direction: Directionality.of(context),
              ),
              child: surface,
            ),
          ),
      ],
    );
  }

  Widget _surface(
    BuildContext context, {
    required bool isSheet,
    required double homeBar,
  }) {
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final corners = isSheet
        ? BorderRadius.vertical(
            top: Radius.circular(style?.sheetRadius ?? theme.radiusSheet),
          )
        : style?.borderRadius ?? BorderRadius.circular(theme.radiusLg);
    final shadow = style?.shadow ?? theme.dropdownShadow;
    // It lies on top of other things, so it has an edge in a theme whose cards
    // have none.
    final edge = style?.borderWidth ?? theme.lineWidth;
    final side = edge == 0
        ? BorderSide.none
        : BorderSide(
            color: style?.borderColor ?? theme.colors.border,
            width: edge,
          );
    final ink = style?.foreground ?? theme.colors.popoverForeground;
    final room = (style?.padding ?? EdgeInsets.all(theme.spacingLg)).resolve(
      Directionality.of(context),
    );
    final duration = motionOf(context, style?.duration);
    return TweenAnimationBuilder<double>(
      duration: isSheet ? duration * 2 : duration,
      curve: isSheet ? _slideCurve : Curves.easeOut,
      tween: Tween(begin: 0, end: 1),
      builder: (context, shown, child) => isSheet
          ? FractionalTranslation(
              translation: Offset(0, 1 - shown),
              child: child,
            )
          : Opacity(
              opacity: shown.clamp(0, 1),
              child: Transform.scale(
                scale: 0.95 + 0.05 * shown,
                // It grows from the trigger. The side is known from the second
                // frame on; the first is not seen.
                alignment: switch (_side.placement) {
                  RefractionPlacement.top => Alignment.bottomCenter,
                  RefractionPlacement.right => Alignment.centerLeft,
                  RefractionPlacement.bottom => Alignment.topCenter,
                  RefractionPlacement.left => Alignment.centerRight,
                },
                child: child,
              ),
            ),
      child: Container(
        width: isSheet ? double.infinity : style?.width ?? 288,
        decoration: BoxDecoration(borderRadius: corners, boxShadow: shadow),
        child: Material(
          color: style?.background ?? theme.colors.popover,
          surfaceTintColor: Colors.transparent,
          // A theme without shadows of its own still lifts a popover.
          elevation: shadow == null ? 4 : 0,
          clipBehavior: Clip.antiAlias,
          shape: isSheet
              ? _SheetEdge(borderRadius: corners, side: side)
              : RoundedRectangleBorder(borderRadius: corners, side: side),
          // Where the window is lower than the content, it scrolls.
          child: SingleChildScrollView(
            // The edge takes room of its own; a sheet has only the upper one.
            padding: isSheet
                ? room.copyWith(
                    top: room.top + edge,
                    // Clear of the home bar.
                    bottom: math.max(room.bottom, homeBar),
                  )
                : room + EdgeInsets.all(edge),
            child: IconTheme.merge(
              data: IconThemeData(color: ink),
              child: DefaultTextStyle.merge(
                style: theme.resolvedTypography.body
                    .copyWith(color: ink)
                    .merge(style?.textStyle),
                child: widget.content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The curve a sheet slides in with.
const _slideCurve = Cubic(0.16, 1, 0.3, 1);

/// Which side of its trigger the panel is on.
class _Side {
  RefractionPlacement placement = RefractionPlacement.bottom;
}

/// The outline of a sheet that fills the width of the window: only its upper
/// edge is drawn, as the others are at the edges of the screen.
class _SheetEdge extends RoundedRectangleBorder {
  const _SheetEdge({super.borderRadius, super.side});

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    canvas
      ..save()
      ..clipRect(rect);
    super.paint(
      canvas,
      EdgeInsets.fromLTRB(
        side.width,
        0,
        side.width,
        side.width,
      ).inflateRect(rect),
      textDirection: textDirection,
    );
    canvas.restore();
  }
}

/// Beside the trigger, on the side with room for it, and inside the window.
class _Beside extends SingleChildLayoutDelegate {
  const _Beside({
    required this.trigger,
    required this.placement,
    required this.align,
    required this.gap,
    required this.shift,
    required this.covered,
    required this.direction,
    required this.into,
  });

  /// Told which side the panel went to.
  final _Side into;

  final Rect trigger;
  final RefractionPlacement placement;
  final RefractionPlacementAlign align;
  final double gap;
  final double shift;

  /// What the system lays over the edges of the window.
  final EdgeInsets covered;
  final TextDirection direction;

  Rect _window(Size size) => (covered + const EdgeInsets.all(windowMargin))
      .deflateRect(Offset.zero & size);

  /// No higher than the room above or below the trigger, so that it does not
  /// cover it: what is higher scrolls. Beside the trigger it has the window.
  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final window = _window(constraints.biggest);
    final isBeside =
        placement == RefractionPlacement.left ||
        placement == RefractionPlacement.right;
    final most = math.max(
      trigger.top - window.top - gap,
      window.bottom - trigger.bottom - gap,
    );
    return BoxConstraints.loose(
      Size(
        window.width,
        math.max(0, isBeside ? window.height : math.min(window.height, most)),
      ),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final place = placeBeside(
      trigger: trigger,
      size: childSize,
      window: _window(size),
      side: placement,
      align: align,
      direction: direction,
      gap: gap,
      shift: shift,
    );
    into.placement = place.side;
    return place.at;
  }

  @override
  bool shouldRelayout(_Beside old) =>
      old.trigger != trigger ||
      old.placement != placement ||
      old.align != align ||
      old.gap != gap ||
      old.shift != shift ||
      old.covered != covered ||
      old.direction != direction;
}
