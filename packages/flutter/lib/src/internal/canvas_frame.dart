import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../theme/refraction_theme.dart';
import 'theme_measures.dart';

/// The frame of a diagram on a canvas: a fill, a line around it and round
/// corners, where what is moved past the edge ends.
///
/// It is as wide as there is room and [height] high, unless what holds it gives
/// it a height.
class CanvasFrame extends StatelessWidget {
  /// What a screen reader calls the diagram.
  final String semanticLabel;

  final Color background;

  /// The colour of the line. Defaults to that of every border.
  final Color? borderColor;

  final double borderWidth;

  /// The corners. Defaults to those of a card.
  final BorderRadius? borderRadius;

  final double height;

  final Widget child;

  const CanvasFrame({
    super.key,
    required this.semanticLabel,
    required this.background,
    required this.borderColor,
    required this.borderWidth,
    required this.borderRadius,
    required this.height,
    required this.child,
  });

  /// The width of a line that a style says nothing about. A theme without
  /// borders still needs one here, or nothing would end the canvas.
  static double lineWidth(BuildContext context) =>
      context.refractionTheme.lineWidth;

  /// Whether the canvas is on a device for fingers, where its zoom buttons
  /// stand further apart.
  static bool usesFinger(BuildContext context) =>
      switch (Theme.of(context).platform) {
        TargetPlatform.android || TargetPlatform.iOS => true,
        _ => false,
      };

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final radius = borderRadius ?? BorderRadius.circular(theme.radiusLg);
    return Semantics(
      container: true,
      label: semanticLabel,
      explicitChildNodes: true,
      child: SizedBox(
        height: height,
        child: Container(
          clipBehavior: Clip.antiAlias,
          padding: EdgeInsets.all(borderWidth),
          decoration: BoxDecoration(color: background, borderRadius: radius),
          foregroundDecoration: BoxDecoration(
            borderRadius: radius,
            // A line of no width is still drawn, one device pixel thin.
            border: borderWidth > 0
                ? Border.all(
                    color: borderColor ?? theme.colors.border,
                    width: borderWidth,
                  )
                : null,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Moves and zooms what is on a canvas with a finger, a mouse or two fingers.
///
/// A drag that starts on it is its own, also in a page that scrolls, as on a
/// web element that takes no touch gestures of the page. A press that stays
/// within [CanvasDragRecognizer.slop] is left to what is pressed, and so is a
/// drag of something on the canvas that can be dragged itself.
class CanvasDrag extends StatelessWidget {
  final GestureScaleStartCallback? onStart;
  final GestureScaleUpdateCallback? onUpdate;
  final GestureScaleEndCallback? onEnd;

  /// Takes the focus when a pointer goes down, as a press on a web element
  /// gives it.
  final FocusNode? focusNode;

  final Widget child;

  const CanvasDrag({
    super.key,
    this.onStart,
    this.onUpdate,
    this.onEnd,
    this.focusNode,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final settings = MediaQuery.maybeGestureSettingsOf(context);
    return Listener(
      onPointerDown: (_) => focusNode?.requestFocus(),
      child: RawGestureDetector(
        gestures: {
          CanvasDragRecognizer:
              GestureRecognizerFactoryWithHandlers<CanvasDragRecognizer>(
                () => CanvasDragRecognizer(debugOwner: this),
                (recognizer) => recognizer
                  ..onStart = onStart
                  ..onUpdate = onUpdate
                  ..onEnd = onEnd
                  ..canvas = context.findRenderObject
                  ..gestureSettings = settings,
              ),
        },
        child: child,
      ),
    );
  }
}

/// A scale gesture that wins over the scroll views around it. Flutter waits for
/// a finger to move further for it than for a scroll, so it would never win.
class CanvasDragRecognizer extends ScaleGestureRecognizer {
  /// How far a pointer goes before a press on a canvas is a drag.
  static const double slop = 4;

  /// Where the canvas is. A drag of what is on it and can be dragged itself is
  /// not one of the canvas.
  RenderObject? Function()? canvas;

  CanvasDragRecognizer({super.debugOwner})
    : super(allowedButtonsFilter: _drags);

  /// The right button opens a menu; it does not move a canvas.
  static bool _drags(int buttons) =>
      buttons == kPrimaryButton || buttons == kMiddleMouseButton;

  final Map<int, Offset> _down = {};

  /// Pointers that went down on something that can be dragged itself.
  final Set<int> _elsewhere = {};

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      super.isPointerAllowed(event) && !_onTextField(event);

  /// A drag over a text field selects its text.
  static bool _onTextField(PointerEvent event) {
    final hit = HitTestResult();
    WidgetsBinding.instance.hitTestInView(hit, event.position, event.viewId);
    return hit.path.any((entry) => entry.target is RenderEditable);
  }

  /// Whether something on the canvas takes a drag from here.
  bool _onDraggable(PointerEvent event) {
    final box = canvas?.call();
    if (box is! RenderBox) return false;
    final hit = BoxHitTestResult();
    box.hitTest(hit, position: box.globalToLocal(event.position));
    return hit.path.any(
      (entry) => switch (entry.target) {
        RenderSemanticsGestureHandler(
          :final onHorizontalDragUpdate,
          :final onVerticalDragUpdate,
        ) =>
          onHorizontalDragUpdate != null && onVerticalDragUpdate != null,
        _ => false,
      },
    );
  }

  void _forget(int pointer) {
    _down.remove(pointer);
    _elsewhere.remove(pointer);
  }

  @override
  void addAllowedPointer(PointerDownEvent event) {
    _down[event.pointer] = event.position;
    if (_onDraggable(event)) _elsewhere.add(event.pointer);
    super.addAllowedPointer(event);
  }

  @override
  void handleEvent(PointerEvent event) {
    super.handleEvent(event);
    final from = _down[event.pointer];
    if (event is PointerUpEvent || event is PointerCancelEvent) {
      _forget(event.pointer);
    } else if (from != null &&
        (_down.length > 1 ||
            !_elsewhere.contains(event.pointer) &&
                (event.position - from).distance > slop)) {
      resolve(GestureDisposition.accepted);
    }
  }

  @override
  void rejectGesture(int pointer) {
    _forget(pointer);
    super.rejectGesture(pointer);
  }
}
