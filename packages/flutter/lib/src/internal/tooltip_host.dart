import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../components/placement.dart';
import 'focus_ring.dart';
import 'tooltip_look.dart';

/// A [Tooltip] with the look of the package: under a mouse, on a long press,
/// and while the keyboard's focus is on [child] or on something in it. A press
/// hides it, and a press of the mouse on [child] keeps it away until the
/// pointer has left: what the press does is what there is to see. So does Escape, which goes on to what else listens for it.
class TooltipHost extends StatefulWidget {
  /// Creates a tooltip that draws [content].
  const TooltipHost({
    super.key,
    required this.look,
    required this.child,
    required this.content,
    this.text,
    this.textStyle,
    this.said = true,
    this.waitDuration = const Duration(milliseconds: 300),
    this.closeOnEscape = true,
    this.enabled = true,
    this.side = RefractionPlacement.top,
    this.gap = TooltipLook.gap,
    this.open,
    this.defaultOpen = false,
    this.onOpenChanged,
  });

  /// Whether it shows, where the app decides that.
  final bool? open;
  final bool defaultOpen;
  final ValueChanged<bool>? onOpenChanged;

  final TooltipLook look;
  final Widget content;

  /// What [content] reads as, which a finder of tooltips goes by.
  final String? text;
  final TextStyle? textStyle;

  /// Whether a screen reader hears the [text] somewhere else, and so not from
  /// the tooltip while it shows.
  final bool said;

  /// How long the pointer rests on [child] before it shows.
  final Duration waitDuration;
  final bool closeOnEscape;

  /// Turns the tooltip off without rebuilding [child], which would lose its
  /// focus.
  final bool enabled;

  /// The side of [child] it shows on, where there is room.
  final RefractionPlacement side;
  final double gap;
  final Widget child;

  @override
  State<TooltipHost> createState() => _TooltipHostState();
}

class _TooltipHostState extends State<TooltipHost> {
  final _tooltip = GlobalKey<TooltipState>();

  /// [Tooltip] leaves the tree around its child when it is turned off; the key
  /// keeps the child, and its focus, through that.
  final _child = GlobalKey();

  /// Whether the person last used a mouse or a finger rather than keys: the
  /// focus they give by it shows no tooltip, as it shows no ring in a browser.
  static bool _byPointer = false;

  bool _focused = false;
  bool _hovered = false;

  /// Whether the mouse pressed the child and has not left it since.
  bool _pressed = false;

  /// How long the pointer has to get from the child to the bubble, across the
  /// gap between them.
  static const _crossing = Duration(milliseconds: 100);

  final _portal = OverlayPortalController();
  late bool _ownOpen = widget.defaultOpen;
  bool _dismissed = false;
  bool _longPressed = false;
  Timer? _timer;

  /// Whether the state of being open is kept here or by the app, and not by a
  /// [Tooltip], which cannot be told to stay or be asked what it does.
  bool get _held =>
      widget.open != null || widget.defaultOpen || widget.onOpenChanged != null;

  bool get _open => widget.open ?? _ownOpen;

  void _request(bool open) {
    _timer?.cancel();
    if (!mounted || open == _open) return;
    if (widget.open == null) setState(() => _ownOpen = open);
    widget.onOpenChanged?.call(open);
  }

  void _onEnter() {
    _hovered = true;
    if (!_held) return;
    _timer?.cancel();
    if (_dismissed) return;
    _timer = Timer(widget.waitDuration, () => _request(true));
  }

  void _leave() {
    _dismissed = false;
    _longPressed = false;
    _request(false);
  }

  void _linger() {
    _timer?.cancel();
    _timer = Timer(_crossing, _leave);
  }

  void _dismiss() {
    _dismissed = true;
    _request(false);
  }

  void _onPress(PointerDownEvent event) {
    if (_held) {
      _dismiss();
      return;
    }
    // A finger shows the tooltip by holding, and never leaves.
    if (event.kind != PointerDeviceKind.mouse) return;
    Tooltip.dismissAllToolTips();
    setState(() => _pressed = true);
  }

  void _onExit() {
    _hovered = false;
    if (_held) {
      if (_open) {
        _linger();
      } else {
        _leave();
      }
    }
    if (_pressed) setState(() => _pressed = false);
  }

  @override
  void initState() {
    super.initState();
    _portal.show();
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void didUpdateWidget(TooltipHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Such as the caret of a menu that closed and gave the focus back.
    if (widget.enabled && !oldWidget.enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showForKeys());
    }
  }

  void _showForKeys() {
    if (mounted && _focused && widget.enabled && !_byPointer) {
      if (!_held) {
        _tooltip.currentState?.ensureTooltipVisible();
      } else if (!_dismissed) {
        _request(true);
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  void _onPointer(PointerEvent event) {
    if (event is PointerDownEvent) _byPointer = true;
  }

  /// Never takes the key: a dialog closes at one press of Escape, though a
  /// button in it shows its name.
  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    _byPointer = false;
    if (_held) {
      if (widget.closeOnEscape &&
          (_open || _focused || _hovered) &&
          event.logicalKey == LogicalKeyboardKey.escape) {
        _dismiss();
      }
      return false;
    }
    if (widget.closeOnEscape &&
        (_focused || _hovered) &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      Tooltip.dismissAllToolTips();
    }
    return false;
  }

  void _onFocusChange(bool focused) {
    _focused = focused;
    if (!focused) {
      if (_held) _leave();
      Tooltip.dismissAllToolTips();
      return;
    }
    // The control that loses the focus may hear of it after this one, and
    // hides every tooltip.
    scheduleMicrotask(_showForKeys);
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onFocusChange: _onFocusChange,
    child: MouseRegion(
      onEnter: (_) => _onEnter(),
      onExit: (_) => _onExit(),
      child: _held ? _buildHeld() : _buildOwn(),
    ),
  );

  Widget get _anchor =>
      Listener(key: _child, onPointerDown: _onPress, child: widget.child);

  Widget _buildHeld() => TapRegion(
    onTapOutside: (_) {
      if (_longPressed) _leave();
    },
    child: GestureDetector(
      excludeFromSemantics: true,
      onLongPress: () {
        _dismissed = false;
        _longPressed = true;
        _request(true);
      },
      child: OverlayPortal.overlayChildLayoutBuilder(
        controller: _portal,
        overlayChildBuilder: _overlay,
        child: _anchor,
      ),
    ),
  );

  Widget _overlay(BuildContext context, OverlayChildLayoutInfo info) {
    if (!_open || !widget.enabled) return const SizedBox.shrink();
    final target = MatrixUtils.transformRect(
      info.childPaintTransform,
      Offset.zero & info.childSize,
    );
    return CustomSingleChildLayout(
      delegate: _Beside(
        look: widget.look,
        target: target,
        side: widget.side,
        gap: widget.gap,
        direction: Directionality.of(context),
      ),
      child: MouseRegion(
        onEnter: (_) => _timer?.cancel(),
        onExit: (_) => _linger(),
        child: _bubble(inSpan: false),
      ),
    );
  }

  Widget _bubble({required bool inSpan}) => _Bubble(
    look: widget.look,
    side: widget.side,
    textStyle: widget.textStyle ?? widget.look.textStyle,
    said: widget.said,
    inSpan: inSpan,
    child: widget.content,
  );

  Widget _buildOwn() => TooltipVisibility(
    visible: widget.enabled && !_pressed,
    child: Tooltip(
      key: _tooltip,
      richMessage: _BubbleSpan(text: widget.text, child: _bubble(inSpan: true)),
      excludeFromSemantics: true,
      waitDuration: widget.waitDuration,
      // The line that the bubble stands in is no higher than its own.
      textStyle: widget.look.textStyle.copyWith(height: 1),
      // The bubble is all there is to see: it paints and pads itself, so
      // that it grows as one.
      decoration: const BoxDecoration(),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(),
      positionDelegate: (position) =>
          widget.look.place(position, side: widget.side, gap: widget.gap),
      child: _anchor,
    ),
  );
}

/// Where a held bubble goes, by the rule of every tooltip here.
class _Beside extends SingleChildLayoutDelegate {
  const _Beside({
    required this.look,
    required this.target,
    required this.side,
    required this.gap,
    required this.direction,
  });

  final TooltipLook look;
  final Rect target;
  final RefractionPlacement side;
  final double gap;
  final TextDirection direction;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) => look.place(
    TooltipPositionContext(
      target: target.center,
      targetSize: target.size,
      tooltipSize: childSize,
      verticalOffset: 0,
      overlaySize: size,
    ),
    side: side,
    direction: direction,
    gap: gap,
  );

  @override
  bool shouldRelayout(_Beside old) =>
      target != old.target ||
      side != old.side ||
      gap != old.gap ||
      direction != old.direction;
}

/// The bubble as the message of a [Tooltip], which reads as [text].
class _BubbleSpan extends WidgetSpan {
  const _BubbleSpan({required this.text, required super.child})
    : super(alignment: PlaceholderAlignment.middle);

  final String? text;

  @override
  void computeToPlainText(
    StringBuffer buffer, {
    bool includeSemanticsLabels = true,
    bool includePlaceholders = true,
  }) {
    final text = this.text;
    if (includeSemanticsLabels && text != null) {
      buffer.write(text);
    } else {
      super.computeToPlainText(
        buffer,
        includeSemanticsLabels: includeSemanticsLabels,
        includePlaceholders: includePlaceholders,
      );
    }
  }
}

/// The painted tooltip. It grows from the side of its child as it appears.
class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.look,
    required this.side,
    required this.textStyle,
    required this.said,
    required this.inSpan,
    required this.child,
  });

  final TooltipLook look;
  final RefractionPlacement side;
  final TextStyle textStyle;
  final bool said;

  /// Whether it stands in the text of a [Tooltip].
  final bool inSpan;
  final Widget child;

  /// The size it appears from, of its own.
  static const _from = 0.95;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    excluding: said,
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: _from, end: 1),
      duration: motionOf(context, look.duration),
      curve: Curves.easeOut,
      builder: (context, scale, child) => Transform.scale(
        scale: scale,
        alignment: switch (side) {
          RefractionPlacement.top => Alignment.bottomCenter,
          RefractionPlacement.bottom => Alignment.topCenter,
          RefractionPlacement.left => Alignment.centerRight,
          RefractionPlacement.right => Alignment.centerLeft,
        },
        child: child,
      ),
      // The span that holds it is scaled with the text of the device already.
      child: inSpan ? MediaQuery.withNoTextScaling(child: _box()) : _box(),
    ),
  );

  // Not a [Container], which is how a button's own box is found.
  Widget _box() => ConstrainedBox(
    constraints: look.constraints,
    child: DecoratedBox(
      decoration: look.decoration,
      child: Padding(
        padding: look.padding,
        child: DefaultTextStyle.merge(style: textStyle, child: child),
      ),
    ),
  );
}
