import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../internal/focus_ring.dart';
import '../internal/frame_safe_notifier.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionPopover], down to the pixel. What a field leaves
/// out comes from the theme's tokens.
class RefractionPopoverStyle
    extends RefractionComponentStyle<RefractionPopoverStyle> {
  /// The surface.
  final Color? background;

  /// The edge of the surface.
  final Color? borderColor;

  /// The width of the edge.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadows under the surface.
  final List<BoxShadow>? shadow;

  /// The width.
  final double? width;

  /// The room around the content. None by default: the content brings its own.
  final EdgeInsetsGeometry? padding;

  /// The text of the content, on top of the theme's body text.
  final TextStyle? textStyle;

  /// Creates a style. Everything is optional.
  const RefractionPopoverStyle({
    this.background,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.width,
    this.padding,
    this.textStyle,
  });

  @override
  RefractionPopoverStyle merge(RefractionPopoverStyle? other) {
    if (other == null) return this;
    return RefractionPopoverStyle(
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      width: width ?? other.width,
      padding: padding ?? other.padding,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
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
/// positioned just below the trigger, or above it where there is more room;
/// tapping anywhere else, or Escape, dismisses it. A trigger that is itself a
/// button does its own work as well. A screen reader hears of the trigger as
/// one button that is expanded or collapsed. A [RefractionPopoverController]
/// opens and closes it from code.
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
///   content: const Padding(
///     padding: EdgeInsets.all(12),
///     child: Text('Filter by status'),
///   ),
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

  /// Pixel offset applied to the popover relative to the bottom of [trigger].
  ///
  /// Defaults to `Offset(0, 8)` which leaves an 8px gap.
  final Offset offset;

  /// Opens and closes it from code. Without one only the reader does.
  final RefractionPopoverController? controller;

  /// The look of this one popover, before the theme's own popover style.
  final RefractionPopoverStyle? style;

  /// Creates a popover anchored to [trigger] showing [content] when tapped.
  const RefractionPopover({
    super.key,
    required this.trigger,
    required this.content,
    this.offset = const Offset(0, 8),
    this.controller,
    this.style,
  });

  @override
  State<RefractionPopover> createState() => _RefractionPopoverState();
}

class _RefractionPopoverState extends State<RefractionPopover> {
  final _panel = OverlayPortalController();
  final _trigger = GlobalKey();

  /// In place of one from the page.
  late final _own = RefractionPopoverController();

  RefractionPopoverController get _controller => widget.controller ?? _own;

  static const _presses = [
    SingleActivator(LogicalKeyboardKey.enter, includeRepeats: false),
    SingleActivator(LogicalKeyboardKey.numpadEnter, includeRepeats: false),
    SingleActivator(LogicalKeyboardKey.space, includeRepeats: false),
  ];

  @override
  void initState() {
    super.initState();
    _controller.addListener(_sync);
    if (_controller.isOpen) _panel.show();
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
    FocusManager.instance.removeEarlyKeyEventHandler(_onTriggerKey);
    _controller
      ..removeListener(_sync)
      ..close();
    _own.dispose();
    super.dispose();
  }

  void _sync() {
    if (!mounted || _controller.isOpen == _panel.isShowing) return;
    setState(_controller.isOpen ? _panel.show : _panel.hide);
  }

  /// A tap of a screen reader, which comes past the gestures: a trigger that is
  /// a button gets it as well.
  void _onSemanticTap() {
    _tapOf(_trigger.currentContext!.findRenderObject()!)?.call();
    _controller.toggle();
  }

  void _onTriggerFocus(bool focused) => focused
      ? FocusManager.instance.addEarlyKeyEventHandler(_onTriggerKey)
      : FocusManager.instance.removeEarlyKeyEventHandler(_onTriggerKey);

  /// The keys that press a trigger that is a button, which keeps them to
  /// itself: so they are read before it gets them, and left to it.
  KeyEventResult _onTriggerKey(KeyEvent event) {
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused?.findAncestorWidgetOfExactType<EditableText>() == null &&
        _presses.any((key) => key.accepts(event, HardwareKeyboard.instance))) {
      _controller.toggle();
    }
    return KeyEventResult.ignored;
  }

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
      child: MergeSemantics(
        child: Semantics(
          button: true,
          expanded: _panel.isShowing,
          onTap: _onSemanticTap,
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            includeSemantics: false,
            onFocusChange: _onTriggerFocus,
            child: RawGestureDetector(
              key: _trigger,
              gestures: {
                _SharedTap: GestureRecognizerFactoryWithHandlers<_SharedTap>(
                  _SharedTap.new,
                  (tap) => tap.onTap = _controller.toggle,
                ),
              },
              child: widget.trigger,
            ),
          ),
        ),
      ),
    ),
  );

  Widget _overlay(BuildContext context, OverlayChildLayoutInfo info) {
    final media = MediaQuery.of(context);
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: _controller.close,
          ),
        ),
        Positioned.fill(
          child: CustomSingleChildLayout(
            delegate: _Beside(
              trigger: MatrixUtils.transformRect(
                info.childPaintTransform,
                Offset.zero & info.childSize,
              ),
              offset: widget.offset,
              covered: EdgeInsets.only(
                top: media.padding.top,
                bottom: math.max(media.padding.bottom, media.viewInsets.bottom),
              ),
              direction: Directionality.of(context),
            ),
            child: _surface(context),
          ),
        ),
      ],
    );
  }

  Widget _surface(BuildContext context) {
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final corners =
        style?.borderRadius ?? BorderRadius.circular(theme.radiusLg);
    final shadow = style?.shadow ?? theme.elevationMd;
    // It lies on top of other things, so it has an edge in a theme whose cards
    // have none.
    final edge = style?.borderWidth ?? math.max(1.0, theme.borderWidth);
    return TweenAnimationBuilder<double>(
      duration: motionOf(context),
      curve: theme.motionCurve,
      tween: Tween(begin: 0, end: 1),
      builder: (context, shown, child) => Opacity(
        opacity: shown.clamp(0, 1),
        child: Transform.scale(scale: 0.97 + 0.03 * shown, child: child),
      ),
      child: Container(
        width: style?.width ?? 250,
        decoration: BoxDecoration(borderRadius: corners, boxShadow: shadow),
        child: Material(
          color: style?.background ?? theme.colors.popover,
          surfaceTintColor: Colors.transparent,
          // A theme without shadows of its own still lifts a popover.
          elevation: shadow == null ? 4 : 0,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: corners,
            side: edge == 0
                ? BorderSide.none
                : BorderSide(
                    color: style?.borderColor ?? theme.colors.border,
                    width: edge,
                  ),
          ),
          child: Padding(
            padding: style?.padding ?? EdgeInsets.zero,
            child: DefaultTextStyle.merge(
              style: theme.resolvedTypography.body
                  .copyWith(color: theme.colors.popoverForeground)
                  .merge(style?.textStyle),
              child: widget.content,
            ),
          ),
        ),
      ),
    );
  }
}

/// What a tap of a screen reader does in [object] or the first thing in it that
/// takes one.
VoidCallback? _tapOf(RenderObject object) {
  var tap = switch (object) {
    RenderSemanticsAnnotations(:final properties) => properties.onTap,
    RenderSemanticsGestureHandler(:final onTap) => onTap,
    _ => null,
  };
  if (tap == null) {
    object.visitChildrenForSemantics((child) => tap ??= _tapOf(child));
  }
  return tap;
}

/// A tap that counts for the popover also when the trigger takes it for itself.
class _SharedTap extends TapGestureRecognizer {
  @override
  void rejectGesture(int pointer) => acceptGesture(pointer);
}

/// Below the trigger and in line with its start, or above it when it does not
/// fit below and there is more room; always inside the window.
class _Beside extends SingleChildLayoutDelegate {
  const _Beside({
    required this.trigger,
    required this.offset,
    required this.covered,
    required this.direction,
  });

  final Rect trigger;
  final Offset offset;

  /// What the system lays over the edges of the window.
  final EdgeInsets covered;
  final TextDirection direction;

  /// The room it keeps from the edges of the window.
  static const _margin = EdgeInsets.all(8);

  Rect _window(Size size) =>
      (covered + _margin).deflateRect(Offset.zero & size);

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(_window(constraints.biggest).size);

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final window = _window(size);
    final below = trigger.bottom + offset.dy;
    final above = trigger.top - offset.dy - childSize.height;
    final fits = below + childSize.height <= window.bottom;
    final roomier =
        above - window.top > window.bottom - below - childSize.height;
    final x = direction == TextDirection.ltr
        ? trigger.left + offset.dx
        : trigger.right - offset.dx - childSize.width;
    return Offset(
      x.clamp(
        window.left,
        math.max(window.left, window.right - childSize.width),
      ),
      (fits || !roomier ? below : above).clamp(
        window.top,
        math.max(window.top, window.bottom - childSize.height),
      ),
    );
  }

  @override
  bool shouldRelayout(_Beside old) =>
      old.trigger != trigger ||
      old.offset != offset ||
      old.covered != covered ||
      old.direction != direction;
}
