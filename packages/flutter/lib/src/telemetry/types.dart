/// Vendor-neutral telemetry contracts — a 1:1 Dart port of the
/// `@refraction-ui/logger` public surface. No vendor (Faro/Grafana/OTel)
/// type ever appears here or anywhere in the public API.
library;

import 'dart:async';

import 'policy.dart';
import 'stack_frames.dart';

/// Severity levels, ordered low -> high.
enum LogLevel { debug, info, warn, error, fatal }

/// Numeric ordering used for level threshold comparisons.
///
/// Mirrors `LEVEL_ORDER` in `@refraction-ui/logger`. The screaming-case name
/// is intentional — it is part of the ported public API surface.
// ignore: constant_identifier_names
const Map<LogLevel, int> LEVEL_ORDER = <LogLevel, int>{
  LogLevel.debug: 10,
  LogLevel.info: 20,
  LogLevel.warn: 30,
  LogLevel.error: 40,
  LogLevel.fatal: 50,
};

/// Wire/string name for a [LogLevel] (matches the TS string union values).
extension LogLevelName on LogLevel {
  /// The lowercase string identifier (`'debug'`, `'info'`, ...).
  String get wireName {
    switch (this) {
      case LogLevel.debug:
        return 'debug';
      case LogLevel.info:
        return 'info';
      case LogLevel.warn:
        return 'warn';
      case LogLevel.error:
        return 'error';
      case LogLevel.fatal:
        return 'fatal';
    }
  }
}

/// Bound key/value pairs attached to every record emitted by a logger.
typedef LogContext = Map<String, Object?>;

/// Telemetry environment — selects a behavior preset.
enum TelemetryEnv { development, production }

/// Wire/string name for a [TelemetryEnv] (matches the TS string union).
extension TelemetryEnvName on TelemetryEnv {
  /// The lowercase string identifier (`'development'` / `'production'`).
  String get wireName =>
      this == TelemetryEnv.development ? 'development' : 'production';
}

/// A single structured log record handed to a sink.
class LogRecord {
  /// Creates a [LogRecord].
  const LogRecord({
    required this.level,
    required this.message,
    required this.timestamp,
    required this.app,
    required this.env,
    required this.context,
    this.key = '',
  });

  /// Severity of the record.
  final LogLevel level;

  /// Human-readable message.
  final String message;

  /// Epoch milliseconds when the record was created.
  final int timestamp;

  /// Logical app/service name.
  final String app;

  /// Environment preset selector this record was emitted under.
  final TelemetryEnv env;

  /// Merged bound context (child loggers) + per-call context: redacted,
  /// scrubbed and written as text.
  final LogContext context;

  /// What makes two records the same report.
  final String key;
}

/// A span record handed to a sink when a span ends.
class SpanRecord {
  /// Creates a [SpanRecord].
  const SpanRecord({
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.durationMs,
    required this.app,
    required this.env,
    required this.context,
    required this.status,
    this.error,
  });

  /// Span name.
  final String name;

  /// Epoch milliseconds when the span started.
  final int startTime;

  /// Epoch milliseconds when the span ended.
  final int endTime;

  /// Wall-clock duration in milliseconds.
  final int durationMs;

  /// Logical app/service name.
  final String app;

  /// Environment preset selector this span was emitted under.
  final TelemetryEnv env;

  /// Merged bound context + span attributes, post-redaction.
  final LogContext context;

  /// `'ok'` unless ended with an error.
  final String status;

  /// Set when the span ended with an error.
  final SpanError? error;
}

/// Error detail attached to a [SpanRecord] when a span ends with an error.
class SpanError {
  /// Creates a [SpanError].
  const SpanError({required this.name, required this.message});

  /// Error class/type name (`'Error'` for non-[Error] throwables).
  final String name;

  /// Error message (stringified for non-[Error] throwables).
  final String message;
}

/// An error, as handed to an [ExceptionSink].
class ExceptionRecord {
  /// Creates an [ExceptionRecord].
  const ExceptionRecord({
    required this.type,
    required this.value,
    required this.frames,
    required this.context,
    required this.key,
    required this.timestamp,
    required this.app,
    required this.env,
  });

  /// Type name of the error.
  final String type;

  /// Its message, scrubbed.
  final String value;

  /// Its stack frames.
  final List<StackFrame> frames;

  /// Fields of the report.
  final Map<String, String> context;

  /// What makes two records the same report.
  final String key;

  /// Epoch milliseconds.
  final int timestamp;

  /// Logical app/service name.
  final String app;

  /// Environment preset.
  final TelemetryEnv env;
}

/// A named event, as handed to an [EventSink].
class EventRecord {
  /// Creates an [EventRecord].
  const EventRecord({
    required this.name,
    required this.attributes,
    required this.key,
    required this.timestamp,
    required this.app,
    required this.env,
  });

  /// Event name.
  final String name;

  /// Its attributes.
  final Map<String, String> attributes;

  /// What makes two records the same report.
  final String key;

  /// Epoch milliseconds.
  final int timestamp;

  /// Logical app/service name.
  final String app;

  /// Environment preset.
  final TelemetryEnv env;
}

/// A call to a server the app has already timed.
class CallReport {
  /// Creates a [CallReport].
  const CallReport({
    required this.traceId,
    required this.spanId,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.failed,
    this.attributes = const <String, String>{},
  });

  /// 32 hex digits, not all zero.
  final String traceId;

  /// 16 hex digits, not all zero.
  final String spanId;

  /// Name of the call.
  final String name;

  /// Epoch milliseconds.
  final int startTime;

  /// Epoch milliseconds.
  final int endTime;

  /// Whether it failed.
  final bool failed;

  /// Attributes of the span.
  final Map<String, String> attributes;
}

/// A [CallReport] after the policy.
class CallRecord extends CallReport {
  /// Creates a [CallRecord].
  const CallRecord({
    required super.traceId,
    required super.spanId,
    required super.name,
    required super.startTime,
    required super.endTime,
    required super.failed,
    required super.attributes,
    required this.app,
    required this.env,
  });

  /// Logical app/service name.
  final String app;

  /// Environment preset.
  final TelemetryEnv env;
}

/// The worst level a piece of work logged.
enum WorkLogged { warn, error }

/// A piece of work the app has already timed.
class WorkReport {
  /// Creates a [WorkReport].
  const WorkReport({
    required this.name,
    required this.traceId,
    required this.spanId,
    required this.startTime,
    required this.endTime,
    required this.failed,
    this.logged,
  });

  /// Name of the work.
  final String name;

  /// 32 hex digits, not all zero.
  final String traceId;

  /// 16 hex digits, not all zero.
  final String spanId;

  /// Epoch milliseconds.
  final int startTime;

  /// Epoch milliseconds.
  final int endTime;

  /// Whether it failed.
  final bool failed;

  /// The worst level it logged.
  final WorkLogged? logged;
}

/// A [WorkReport] after the policy.
class WorkRecord {
  /// Creates a [WorkRecord].
  const WorkRecord({
    required this.name,
    required this.traceId,
    required this.spanId,
    required this.startTime,
    required this.endTime,
    required this.failed,
    required this.attributes,
    required this.app,
    required this.env,
  });

  /// Name of the work.
  final String name;

  /// Trace id.
  final String traceId;

  /// Span id.
  final String spanId;

  /// Epoch milliseconds.
  final int startTime;

  /// Epoch milliseconds.
  final int endTime;

  /// Whether it failed.
  final bool failed;

  /// Attributes of the span.
  final Map<String, String> attributes;

  /// Logical app/service name.
  final String app;

  /// Environment preset.
  final TelemetryEnv env;
}

/// A duration measured by the app.
class MeasurementRecord {
  /// Creates a [MeasurementRecord].
  const MeasurementRecord({
    required this.type,
    required this.durationMs,
    required this.context,
    required this.timestamp,
    required this.app,
    required this.env,
  });

  /// What was measured.
  final String type;

  /// How long it took.
  final num durationMs;

  /// `screen` and `client` of the base context.
  final Map<String, String> context;

  /// Epoch milliseconds.
  final int timestamp;

  /// Logical app/service name.
  final String app;

  /// Environment preset.
  final TelemetryEnv env;
}

/// Vendor-neutral telemetry sink. Engines (console, collector, custom)
/// implement this — no vendor type ever leaks across this boundary. A sink also
/// implements the interfaces below for the other records it takes.
abstract class TelemetrySink {
  /// Engine name, for diagnostics.
  String get name;

  /// Receive a log record. May buffer; honor [flush].
  void log(LogRecord record);

  /// Receive a finished span. May buffer; honor [flush].
  void span(SpanRecord record);

  /// Force-deliver any buffered records. Resolves once delivery is attempted.
  Future<void> flush();
}

/// A sink that takes exceptions.
abstract interface class ExceptionSink {
  /// Receive an exception.
  void exception(ExceptionRecord record);
}

/// A sink that takes named events.
abstract interface class EventSink {
  /// Receive an event.
  void event(EventRecord record);
}

/// A sink that takes calls and work as trace spans.
abstract interface class TraceSink {
  /// Receive a timed call.
  void call(CallRecord record);

  /// Receive a piece of timed work.
  void work(WorkRecord record);
}

/// A sink that takes measurements.
abstract interface class MeasurementSink {
  /// Receive a measurement.
  void measurement(MeasurementRecord record);
}

/// A sink to tell that the app is leaving the foreground.
abstract interface class ClosingSink {
  /// Send everything now: the app may not run again.
  void flushClosing();
}

/// A sink holding timers or listeners.
abstract interface class StoppableSink {
  /// Release them.
  void stop();
}

/// What became of one request to the collector.
class Delivery {
  /// Creates a [Delivery].
  const Delivery({
    required this.taken,
    this.retryable = false,
    this.retryAfter,
  });

  /// The collector took it.
  final bool taken;

  /// Sending it again may work.
  final bool retryable;

  /// How long the collector asked to wait.
  final Duration? retryAfter;
}

/// Sends one request body to the collector.
typedef Deliver = Future<Delivery> Function(
  String url,
  String body, {
  required bool keepalive,
});

/// Runs [run] after [delay].
typedef SetTimer = void Function(void Function() run, Duration delay);

/// Who built the reports.
class TelemetrySdk {
  /// Creates a [TelemetrySdk].
  const TelemetrySdk({required this.name, required this.version});

  /// Name.
  final String name;

  /// Version.
  final String version;
}

/// Turns on trace spans for calls, work and measurements.
class TelemetrySpans {
  /// Creates a [TelemetrySpans].
  const TelemetrySpans({required this.serviceName});

  /// The service the spans belong to.
  final String serviceName;
}

/// Replaces how the collector sends and waits (for tests and custom hosts).
class CollectorSeams {
  /// Creates [CollectorSeams].
  const CollectorSeams({this.deliver, this.setTimer, this.keepaliveBudget});

  /// Sends a request.
  final Deliver? deliver;

  /// Schedules a batch.
  final SetTimer? setTimer;

  /// Bytes a closing app may have in flight; the platform's own when null.
  final int? keepaliveBudget;
}

/// Config for `createTelemetry` — mirrors `createAI`'s config shape.
class TelemetryConfig {
  /// Creates a [TelemetryConfig].
  const TelemetryConfig({
    required this.app,
    required this.env,
    this.endpoint,
    this.enabled,
    this.sampleRate,
    this.redactKeys,
    this.release,
    this.environment,
    this.sdk,
    this.sendSpans = false,
    this.spans,
    this.collector,
    this.minLevel,
    this.sample = const <LogLevel, double>{},
    this.policy = const TelemetryPolicy(),
    this.context,
    this.captureGlobalErrors = false,
    this.console,
    this.now,
    this.random,
    this.warn,
  });

  /// Logical app/service name attached to every record.
  final String app;

  /// Environment preset selector.
  final TelemetryEnv env;

  /// Remote collector endpoint. Nothing is sent without it, and it needs
  /// [release] and [environment].
  final String? endpoint;

  /// Master kill switch. When `false`, a tree-shakeable noop logger is
  /// returned and zero records are ever produced. Defaults to `true`.
  final bool? enabled;

  /// Fraction of debug, info and warn lines kept, 0..1 (default 1). Errors are
  /// always kept.
  final double? sampleRate;

  /// Context keys to strip (deep) before a record is emitted. Use for
  /// PII / secrets, e.g. `['password', 'token', 'authorization']`.
  final List<String>? redactKeys;

  /// Version of the app, needed to send.
  final String? release;

  /// Where the app runs (`'prod'`, `'staging'`), needed to send.
  final String? environment;

  /// Named in each request.
  final TelemetrySdk? sdk;

  /// Send [Logger.startSpan] spans too, as events.
  final bool sendSpans;

  /// Send calls, work and measurements.
  final TelemetrySpans? spans;

  /// Replaces how the collector sends and waits.
  final CollectorSeams? collector;

  /// Lowest level kept; the preset's when null.
  final LogLevel? minLevel;

  /// Sample rate by level, for debug, info and warn.
  final Map<LogLevel, double> sample;

  /// What reports may carry.
  final TelemetryPolicy policy;

  /// Fields added to every record.
  final Map<String, String> Function()? context;

  /// Report errors nothing else caught.
  final bool captureGlobalErrors;

  /// Print records; the preset's choice when null.
  final bool? console;

  /// Clock, epoch milliseconds.
  final int Function()? now;

  /// Random source, 0 up to 1.
  final double Function()? random;

  /// Where telemetry says it could not do something.
  final void Function(String message)? warn;
}

/// Options passed to [Span.end].
class SpanEndOptions {
  /// Creates [SpanEndOptions].
  const SpanEndOptions({this.error, this.attributes});

  /// When set, the span is recorded with `status: 'error'`.
  final Object? error;

  /// Additional attributes merged into the span context.
  final LogContext? attributes;
}

/// An in-flight span returned by [Logger.startSpan].
abstract class Span {
  /// End the span and emit a [SpanRecord]. Optionally attach error/attrs.
  /// Idempotent — a second call is a no-op.
  void end([SpanEndOptions? opts]);
}

/// A logger bound to a context. Child loggers inherit + extend that context.
abstract class Logger {
  /// Emit a record at [LogLevel.debug]. [error] is a related error, described
  /// by the policy.
  void debug(String message, [LogContext? context, Object? error]);

  /// Emit a record at [LogLevel.info].
  void info(String message, [LogContext? context, Object? error]);

  /// Emit a record at [LogLevel.warn].
  void warn(String message, [LogContext? context, Object? error]);

  /// Emit a record at [LogLevel.error].
  void error(String message, [LogContext? context, Object? error]);

  /// Emit a record at [LogLevel.fatal].
  void fatal(String message, [LogContext? context, Object? error]);

  /// Report an error with its stack.
  void exception(
    Object? error, [
    LogContext? context,
    String? key,
    StackTrace? stackTrace,
  ]);

  /// Report a named event.
  void event(String name, [LogContext? attributes, String? key]);

  /// Derive a logger with additional bound context (e.g.
  /// `{ sessionId, interviewId, turnId }`). Merges over the parent's context.
  /// The parent is unaffected.
  Logger child(LogContext context);

  /// Begin a span. Call [Span.end] to record its duration.
  Span startSpan(String name, [LogContext? attributes]);

  /// Force-deliver buffered records on every sink.
  Future<void> flush();
}

/// The log lines of one piece of work.
abstract class WorkLog {
  /// Emit a record at [LogLevel.info].
  void info(String message, [LogContext? context, Object? error]);

  /// Emit a record at [LogLevel.warn].
  void warn(String message, [LogContext? context, Object? error]);

  /// Emit a record at [LogLevel.error].
  void error(String message, [LogContext? context, Object? error]);
}

/// A piece of work run through [Telemetry.work].
abstract class Work {
  /// Trace id of the work, when it is traced.
  String? get traceId;

  /// Log lines that belong to the work.
  WorkLog get log;

  /// Mark the work as failed.
  void fail();
}

/// Return type of `createTelemetry`. Extends [Logger] with sink management.
abstract class Telemetry implements Logger {
  /// Registered sink names, in insertion order.
  List<String> get sinks;

  /// Register a sink; one of the same name is replaced and stopped.
  void addSink(TelemetrySink sink);

  /// Remove a sink by name.
  void removeSink(String name);

  /// Send a call the app has timed.
  void reportCall(CallReport call);

  /// Run [run] as a named piece of work.
  Future<T> work<T>(String name, FutureOr<T> Function(Work work) run);

  /// Send work timed elsewhere.
  void reportWork(WorkReport work);

  /// Send a duration.
  void measure(String type, num durationMs);

  /// Whether calls and work are sent as spans.
  bool spansOn();

  /// Stop every sink; nothing is recorded afterwards.
  void stop();

  @override
  Telemetry child(LogContext context);
}
