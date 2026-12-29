/// Isolate-aware telemetry ingestion (SendPort bridge).
///
/// A background isolate (compute / `Isolate.spawn`) has its own memory and
/// cannot reach the main isolate's [Telemetry] / sinks, so its logs would be
/// lost. This bridges them: the main isolate opens an ingest port; a worker
/// isolate is handed the [SendPort] and emits through a lightweight [Logger]
/// that serializes each record and posts it over the port. The host re-emits
/// every received record through the real telemetry pipeline (redaction →
/// sinks → durable queue), so background-isolate logs survive.
///
/// Internal detail behind the existing surface — the public API is unchanged
/// and identical across web / android / ios / desktop. (On Flutter web there
/// are no `dart:isolate` worker isolates in the same sense; the host side is a
/// harmless no-op there and direct logging is used instead — the consumer
/// code path is the same.)
library;

import 'dart:isolate';

import 'policy.dart';
import 'types.dart';

/// Host side: owns a [ReceivePort], re-emits worker records into [target].
class TelemetryIsolateHost {
  TelemetryIsolateHost._(this._port, this._target) {
    _port.listen(_onMessage);
  }

  final ReceivePort _port;
  final Logger _target;
  bool _closed = false;

  /// Hand this to a spawned isolate; use it to build a
  /// [createIsolateLogger]. Safe to pass through `Isolate.spawn`.
  SendPort get sendPort => _port.sendPort;

  /// Open an ingest host that forwards worker records into [target]
  /// (typically your root [Telemetry] or a child of it).
  factory TelemetryIsolateHost.attach(Logger target) =>
      TelemetryIsolateHost._(ReceivePort(), target);

  void _onMessage(dynamic message) {
    if (_closed || message is! Map) return;
    final env = message.cast<String, Object?>();
    final ctx =
        (env['context'] as Map?)?.cast<String, Object?>() ??
        const <String, Object?>{};
    final text = env['message'] as String? ?? '';
    final errorType = env['errorType'] as String?;
    final error = errorType == null
        ? null
        : ReportedError(
            errorType,
            env['errorMessage'] as String? ?? '',
            env['errorStack'] as String?,
          );
    final key = env['key'] as String?;
    switch (env['kind']) {
      case 'log':
        final log = switch (env['level']) {
          'debug' => _target.debug,
          'warn' => _target.warn,
          'error' => _target.error,
          'fatal' => _target.fatal,
          _ => _target.info,
        };
        log(text, ctx, error);
      case 'exception':
        _target.exception(error, ctx, key);
      case 'event':
        _target.event(text, ctx, key);
      case 'span':
        // Start and end already happened in the worker.
        _target.startSpan(env['name'] as String? ?? 'isolate-span', ctx).end();
    }
  }

  /// Stop accepting worker records.
  void close() {
    if (_closed) return;
    _closed = true;
    _port.close();
  }
}

/// Worker side: a minimal [Logger] that serializes onto [port]. [flush] is a
/// no-op (the host isolate owns flushing) and a span posts one envelope.
class _IsolateLogger implements Logger {
  _IsolateLogger(this._port, this._bound);

  final SendPort _port;
  final Map<String, Object?> _bound;

  /// [value] as something a port can carry.
  Map<String, Object?> _sendable(Map<String, Object?>? value) =>
      <String, Object?>{
        for (final MapEntry(:key, value: v) in <String, Object?>{
          ..._bound,
          ...?value,
        }.entries)
          key: v == null || v is num || v is bool ? v : textOf(v),
      };

  Map<String, Object?> _error(Object? error, [StackTrace? stack]) =>
      error == null
      ? const <String, Object?>{}
      : <String, Object?>{
          'errorType': exceptionTypeOf(error),
          'errorMessage': messageOf(error),
          'errorStack': (stack ?? (error is Error ? error.stackTrace : null))
              ?.toString(),
        };

  void _post(
    String level,
    String message,
    Map<String, Object?>? context,
    Object? error,
  ) => _port.send(<String, Object?>{
    'kind': 'log',
    'level': level,
    'message': message,
    'context': _sendable(context),
    ..._error(error),
  });

  @override
  void debug(String message, [LogContext? context, Object? error]) =>
      _post('debug', message, context, error);

  @override
  void info(String message, [LogContext? context, Object? error]) =>
      _post('info', message, context, error);

  @override
  void warn(String message, [LogContext? context, Object? error]) =>
      _post('warn', message, context, error);

  @override
  void error(String message, [LogContext? context, Object? error]) =>
      _post('error', message, context, error);

  @override
  void fatal(String message, [LogContext? context, Object? error]) =>
      _post('fatal', message, context, error);

  @override
  void exception(
    Object? error, [
    LogContext? context,
    String? key,
    StackTrace? stackTrace,
  ]) => _port.send(<String, Object?>{
    'kind': 'exception',
    'context': _sendable(context),
    'key': key,
    ..._error(error, stackTrace),
  });

  @override
  void event(String name, [LogContext? attributes, String? key]) =>
      _port.send(<String, Object?>{
        'kind': 'event',
        'message': name,
        'context': _sendable(attributes),
        'key': key,
      });

  @override
  Logger child(LogContext context) =>
      _IsolateLogger(_port, <String, Object?>{..._bound, ...context});

  @override
  Span startSpan(String name, [LogContext? attributes]) => _IsolateSpan(
    () => _port.send(<String, Object?>{
      'kind': 'span',
      'name': name,
      'context': _sendable(attributes),
    }),
  );

  @override
  Future<void> flush() async {
    // The host isolate owns sinks/flush; nothing to do here.
  }
}

class _IsolateSpan implements Span {
  _IsolateSpan(this._onEnd);

  final void Function() _onEnd;
  bool _ended = false;

  @override
  void end([SpanEndOptions? opts]) {
    if (_ended) return;
    _ended = true;
    _onEnd();
  }
}

/// Build a worker-isolate [Logger] that forwards to the host via [port]
/// (obtained from [TelemetryIsolateHost.sendPort] and passed into the
/// spawned isolate).
Logger createIsolateLogger(SendPort port) =>
    _IsolateLogger(port, const <String, Object?>{});
