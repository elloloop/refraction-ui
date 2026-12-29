/// Kill-switch logger — a 1:1 port of `@refraction-ui/logger` `noop.ts`.
library;

import 'dart:async';

import 'types.dart';

/// Shared no-op span — emits nothing, allocates nothing per call.
class _NoopSpan implements Span {
  const _NoopSpan();

  @override
  void end([SpanEndOptions? opts]) {
    // no-op
  }
}

const _NoopSpan _noopSpan = _NoopSpan();

class _NoopWork implements Work, WorkLog {
  const _NoopWork();

  @override
  String? get traceId => null;

  @override
  WorkLog get log => this;

  @override
  void fail() {}

  @override
  void info(String message, [LogContext? context, Object? error]) {}

  @override
  void warn(String message, [LogContext? context, Object? error]) {}

  @override
  void error(String message, [LogContext? context, Object? error]) {}
}

class _NoopTelemetry implements Telemetry {
  const _NoopTelemetry();

  @override
  void debug(String message, [LogContext? context, Object? error]) {}

  @override
  void info(String message, [LogContext? context, Object? error]) {}

  @override
  void warn(String message, [LogContext? context, Object? error]) {}

  @override
  void error(String message, [LogContext? context, Object? error]) {}

  @override
  void fatal(String message, [LogContext? context, Object? error]) {}

  @override
  void exception(
    Object? error, [
    LogContext? context,
    String? key,
    StackTrace? stackTrace,
  ]) {}

  @override
  void event(String name, [LogContext? attributes, String? key]) {}

  @override
  Telemetry child(LogContext context) => this;

  @override
  Span startSpan(String name, [LogContext? attributes]) => _noopSpan;

  @override
  void reportCall(CallReport call) {}

  @override
  Future<T> work<T>(String name, FutureOr<T> Function(Work work) run) async =>
      await run(const _NoopWork());

  @override
  void reportWork(WorkReport work) {}

  @override
  void measure(String type, num durationMs) {}

  @override
  bool spansOn() => false;

  @override
  Future<void> flush() async {}

  @override
  List<String> get sinks => const <String>[];

  @override
  void addSink(TelemetrySink sink) {}

  @override
  void removeSink(String name) {}

  @override
  void stop() {}
}

/// Returned by `createTelemetry` when `enabled: false`. Every method is an
/// empty stub, so the call sites can be dead-code-eliminated and the engines
/// (console/Faro) are never constructed. Zero emissions.
Telemetry createNoopTelemetry() => const _NoopTelemetry();
