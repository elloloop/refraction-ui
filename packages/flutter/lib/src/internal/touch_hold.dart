import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// Tells [onHeld] where a finger or a pen rested on [child] for [delay]. A mouse
/// that is held down selects text, so it does not count.
///
/// It says nothing to a screen reader; put a [Semantics] around it.
class TouchHold extends StatelessWidget {
  final Duration delay;

  /// Called with the place from the top left of [child]. Null for one that is
  /// not held.
  final ValueChanged<Offset>? onHeld;
  final Widget child;

  const TouchHold({
    super.key,
    required this.delay,
    required this.onHeld,
    required this.child,
  });

  /// How far a resting finger may move, the same as in a browser.
  static const slop = 10.0;

  @override
  Widget build(BuildContext context) => RawGestureDetector(
    excludeFromSemantics: true,
    gestures: {
      if (onHeld case final onHeld?)
        LongPressGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
              () => LongPressGestureRecognizer(
                debugOwner: this,
                duration: delay,
                supportedDevices: const {
                  PointerDeviceKind.touch,
                  PointerDeviceKind.stylus,
                  PointerDeviceKind.invertedStylus,
                },
              ),
              (recognizer) => recognizer
                ..gestureSettings = const DeviceGestureSettings(touchSlop: slop)
                ..onLongPressStart = (details) => onHeld(details.localPosition),
            ),
    },
    child: child,
  );
}
