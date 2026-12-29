/// A sink over a Faro-shaped transport the app supplies: no vendor type appears
/// in this module's surface. Sending to an `endpoint` does not need it; the
/// collector sink does that.
library;

import 'types.dart';

/// Minimal structural shape of a Faro-ish transport. Not part of the public
/// vendor-neutral API beyond this engine's options. The payload envelope is
/// identical to the web engine.
abstract class FaroTransport {
  /// Receive a `{ kind, record }` envelope. [kind] is `'log'` or `'span'`;
  /// [record] is a [LogRecord] or [SpanRecord] respectively.
  void push({required String kind, required Object record});
}

/// Options for [createFaroSink].
class FaroEngineOptions {
  /// Creates [FaroEngineOptions].
  const FaroEngineOptions({
    required this.app,
    required this.endpoint,
    this.transport,
  });

  /// Logical app/service name.
  final String app;

  /// Consumer-supplied collector endpoint. Data goes to the consumer's
  /// endpoint, never refraction-ui's.
  final String endpoint;

  /// Records are forwarded to [FaroTransport.push].
  final FaroTransport? transport;
}

/// Map our levels onto Faro's log-level strings (`fatal` -> `error`).
const Map<LogLevel, String> _faroLevel = <LogLevel, String>{
  LogLevel.debug: 'debug',
  LogLevel.info: 'info',
  LogLevel.warn: 'warn',
  LogLevel.error: 'error',
  LogLevel.fatal: 'error',
};

class _FaroSink implements TelemetrySink {
  _FaroSink(this._transport);

  final FaroTransport _transport;

  @override
  String get name => 'faro';

  @override
  void log(LogRecord record) {
    _transport.push(kind: 'log', record: record);
  }

  @override
  void span(SpanRecord record) {
    _transport.push(kind: 'span', record: record);
  }

  @override
  Future<void> flush() async {
    // The vendor's own transport flushes on its schedule / on background;
    // the manager drives app-exit flushing. Nothing buffered here.
  }
}

/// The sink over [FaroEngineOptions.transport], or null without one.
Future<TelemetrySink?> createFaroSink(FaroEngineOptions opts) async {
  final transport = opts.transport;
  return transport == null ? null : _FaroSink(transport);
}

/// Faro context attributes are flat string maps; coerce ours to match.
/// Exposed for parity tests against the web engine's `flatten`.
Map<String, String> flattenContext(Map<String, Object?> ctx) {
  final out = <String, String>{};
  ctx.forEach((k, v) {
    out[k] = v is String ? v : _jsonish(v);
  });
  return out;
}

String _jsonish(Object? v) {
  if (v == null) return 'null';
  if (v is num || v is bool) return v.toString();
  if (v is String) return v;
  // Match JSON.stringify for collections.
  return _stringify(v);
}

String _stringify(Object? v) {
  if (v == null) return 'null';
  if (v is String) return '"$v"';
  if (v is num || v is bool) return v.toString();
  if (v is List) {
    return '[${v.map(_stringify).join(',')}]';
  }
  if (v is Map) {
    final entries = v.entries
        .map((e) => '"${e.key}":${_stringify(e.value)}')
        .join(',');
    return '{$entries}';
  }
  return '"$v"';
}

/// Maps a [LogLevel] to the Faro log-level string. Exposed for parity tests.
String faroLevelName(LogLevel level) => _faroLevel[level]!;
