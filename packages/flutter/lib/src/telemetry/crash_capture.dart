/// Crash capture + crash-on-next-launch persistence.
///
/// Reports every error nothing else caught through [Logger.exception], so it is
/// scrubbed and sent like any other exception:
///
///  - `FlutterError.onError`            — framework/build/render errors
///  - `PlatformDispatcher.instance.onError` — uncaught async/zone errors
///  - `Isolate.current.addErrorListener` — errors on the current isolate
///
/// **Crash-on-next-launch**: an uncaught error outside the framework is first
/// saved, scrubbed, to the durable store, and removed once the sinks have
/// flushed it. If the app dies before that, the next
/// [installCrashCapture] reports the saved one.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:isolate';

import 'package:flutter/foundation.dart' show visibleForTesting;

import 'durable_store.dart';
import 'global_capture.dart';
import 'policy.dart';
import 'scrub.dart';
import 'types.dart';

/// Source named on an error from the current isolate's listener.
const String _isolateSource = 'Isolate.onError';

/// Source named on an error saved by an earlier run.
const String _replaySource = 'crash-on-next-launch';

/// Installed crash guard. [dispose] removes the hooks (mainly for tests).
class TelemetryCrashGuard {
  TelemetryCrashGuard._(this._restore, this._isolatePort);

  final void Function() _restore;
  final RawReceivePort? _isolatePort;
  bool _disposed = false;

  /// Detach hooks / close the isolate error port.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _restore();
    _isolatePort?.close();
  }
}

const String _crashKey = 'telemetry.crash';

/// Install crash capture against [logger]. Call once, as early as possible
/// (before `runApp`), ideally inside the same zone as the app.
///
/// - [store] controls crash-on-next-launch persistence (defaults to the
///   platform durable store).
/// - [installIsolateListener] adds `Isolate.current.addErrorListener`
///   (skip in environments where that throws, e.g. some test runners).
/// - [now] is injectable for deterministic tests.
TelemetryCrashGuard installCrashCapture(
  Logger logger, {
  DurableStore? store,
  bool installIsolateListener = true,
  DateTime Function()? now,
}) {
  final durable = resolveDurableStore(store);
  final clock = now ?? DateTime.now;

  // The crash saved by the previous run, if it never got away.
  _replayPersistedCrash(logger, durable);

  void report(Object error, StackTrace? stack, String source) {
    final fatal = source != flutterErrorSource;
    if (fatal) {
      _save(
        durable,
        type: exceptionTypeOf(error),
        message: scrubText(messageOf(error)),
        stack: stack == null ? null : scrubText(stack.toString()),
        timestamp: clock().millisecondsSinceEpoch,
      );
    }
    logger.exception(
      error,
      <String, Object?>{exceptionSourceField: source},
      null,
      stack,
    );
    if (fatal) {
      unawaited(logger.flush().then((_) => durable.remove(_crashKey)));
    }
  }

  final restore = captureErrors(report);

  // Errors arrive as a 2-element list [error, stackTrace], both strings.
  RawReceivePort? isolatePort;
  if (installIsolateListener) {
    try {
      isolatePort = RawReceivePort((dynamic pair) {
        final list = pair as List<dynamic>;
        report(
          ReportedError(
            'IsolateError',
            '${list.first}',
            list.length > 1 ? list[1]?.toString() : null,
          ),
          null,
          _isolateSource,
        );
      });
      Isolate.current.addErrorListener(isolatePort.sendPort);
    } on UnsupportedError {
      // No isolate errors to listen to on this platform.
      isolatePort?.close();
      isolatePort = null;
    }
  }

  return TelemetryCrashGuard._(() {
    restore();
    final port = isolatePort;
    if (port != null) Isolate.current.removeErrorListener(port.sendPort);
  }, isolatePort);
}

void _save(
  DurableStore store, {
  required String type,
  required String message,
  required String? stack,
  required int timestamp,
}) => store.write(
  _crashKey,
  jsonEncode(<String, Object?>{
    'message': message,
    'type': type,
    'stack': stack,
    'timestamp': timestamp,
  }),
);

void _replayPersistedCrash(Logger logger, DurableStore store) {
  final raw = store.read(_crashKey);
  if (raw == null || raw.isEmpty) return;
  // Removed first, so a crash that cannot be reported is not tried for ever.
  store.remove(_crashKey);
  final Object? decoded;
  try {
    decoded = jsonDecode(raw);
  } on FormatException {
    return;
  }
  if (decoded is! Map) return;
  logger.exception(
    ReportedError(
      decoded['type']?.toString() ?? 'Error',
      decoded['message']?.toString() ?? '',
      decoded['stack']?.toString(),
    ),
    <String, Object?>{
      exceptionSourceField: _replaySource,
      'original_timestamp': decoded['timestamp'],
    },
  );
}

/// Test helper: persist a synthetic crash as if a prior run died, so a
/// subsequent [installCrashCapture] replays it. Not part of the consumer flow.
@visibleForTesting
void debugWritePersistedCrash(
  DurableStore store, {
  required String message,
  String type = 'StateError',
}) => _save(store, type: type, message: message, stack: null, timestamp: 0);
