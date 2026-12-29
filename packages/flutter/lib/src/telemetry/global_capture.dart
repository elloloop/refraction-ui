/// Errors nothing else caught: the framework's and the platform's error hooks.
library;

import 'package:flutter/foundation.dart';

/// Source named on a framework (build, layout, paint) error.
const String flutterErrorSource = 'FlutterError.onError';

/// Source named on an uncaught asynchronous error.
const String platformErrorSource = 'PlatformDispatcher.onError';

void Function()? _restoreCurrent;

/// Hands every uncaught error to [report], keeping the handlers already there.
/// One capture per app: a later one replaces an earlier one. The returned
/// function removes it.
void Function() captureErrors(
  void Function(Object error, StackTrace? stack, String source) report,
) {
  _restoreCurrent?.call();
  var active = true;
  final previousFlutter = FlutterError.onError;
  final previousPlatform = PlatformDispatcher.instance.onError;
  void onFlutter(FlutterErrorDetails details) {
    if (active) {
      report(details.exception, details.stack, flutterErrorSource);
    }
    if (previousFlutter != null) {
      previousFlutter(details);
    } else {
      FlutterError.presentError(details);
    }
  }

  bool onPlatform(Object error, StackTrace stack) {
    if (active) report(error, stack, platformErrorSource);
    return previousPlatform?.call(error, stack) ?? true;
  }

  FlutterError.onError = onFlutter;
  PlatformDispatcher.instance.onError = onPlatform;

  late final void Function() restore;
  restore = () {
    if (!active) return;
    active = false;
    // A handler installed after this one still calls it, which then only
    // passes the error on.
    if (FlutterError.onError == onFlutter) {
      FlutterError.onError = previousFlutter;
    }
    if (PlatformDispatcher.instance.onError == onPlatform) {
      PlatformDispatcher.instance.onError = previousPlatform;
    }
    if (_restoreCurrent == restore) _restoreCurrent = null;
  };
  _restoreCurrent = restore;
  return restore;
}
