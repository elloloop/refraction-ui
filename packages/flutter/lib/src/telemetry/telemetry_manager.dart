/// Telemetry manager — a 1:1 port of `@refraction-ui/logger`
/// `telemetry-manager.ts`. Manager/provider pattern, mirroring `createAI`.
library;

import 'dart:async';
import 'dart:math';

import 'collector_sink.dart';
import 'console_sink.dart';
import 'global_capture.dart';
import 'lifecycle.dart';
import 'noop.dart';
import 'policy.dart';
import 'presets.dart';
import 'redact.dart';
import 'types.dart';

final RegExp _traceId = RegExp(r'^[0-9a-fA-F]{32}$');
final RegExp _spanId = RegExp(r'^[0-9a-fA-F]{16}$');
final RegExp _allZeros = RegExp(r'^0+$');

const int _traceIdLength = 32;
const int _spanIdLength = 16;
const String _workTraceField = 'work_trace_id';

bool _validId(String id, RegExp shape) =>
    shape.hasMatch(id) && !_allZeros.hasMatch(id);

/// What is wrong with the ids or times of a call or of work, or null.
String? _timingProblem(String traceId, String spanId, int start, int end) {
  if (!_validId(traceId, _traceId)) {
    return 'its trace id is not 32 hex digits, not all zero';
  }
  if (!_validId(spanId, _spanId)) {
    return 'its span id is not 16 hex digits, not all zero';
  }
  if (start < 0 || end < 0) {
    return 'its times are not milliseconds since the epoch';
  }
  return end < start ? 'it ends before it starts' : null;
}

/// `createTelemetry` — creates a telemetry manager that fans records out to
/// registered sinks.
///
/// - `enabled: false` -> noop, nothing is recorded.
/// - development prints to the console; production does not.
/// - `endpoint` with `release` and `environment` -> records are also sent to it
///   in batches, and at once when the app leaves the foreground.
///
/// No method of the returned object throws. It IS a logger (root context =
/// `{}`); `child()` derives loggers with bound context.
Telemetry createTelemetry(
  TelemetryConfig config, {

  /// Override the random source (for deterministic sampling in tests).
  double Function()? randomSource,

  /// Override the app-exit hook (for tests / custom hosts).
  LifecycleHook? lifecycleHook,
}) {
  if (config.enabled == false) return createNoopTelemetry();
  return _Core(config, randomSource, lifecycleHook).root;
}

class _Core {
  _Core(
    this.config,
    double Function()? randomSource,
    LifecycleHook? lifecycleHook,
  ) : policy = ResolvedPolicy(config.policy),
      preset = resolvePreset(config.env),
      random = randomSource ?? config.random ?? Random().nextDouble,
      now = config.now ?? (() => DateTime.now().millisecondsSinceEpoch) {
    final declared = config.spans;
    spans = declared != null && declared.serviceName.isNotEmpty
        ? declared
        : null;
    if (declared != null && spans == null) {
      warn(
        'telemetry: `spans` names no `serviceName`, so no call or measurement '
        'is sent.',
      );
    }
    if (config.console ?? preset.console) {
      addSink(createConsoleSink(ConsoleSinkOptions(pretty: preset.pretty)));
    }
    _addCollector();
    _exit = (lifecycleHook ?? LifecycleHook()).onExit(_leaving);
    if (config.captureGlobalErrors) {
      _stopCapture = captureErrors(
        (error, stack, source) => root.exception(
          error,
          <String, Object?>{exceptionSourceField: source},
          null,
          stack,
        ),
      );
    }
  }

  final TelemetryConfig config;
  final ResolvedPolicy policy;
  final TelemetryPreset preset;
  final double Function() random;
  final int Function() now;
  late final TelemetrySpans? spans;

  final Map<String, TelemetrySink> sinks = <String, TelemetrySink>{};
  bool stopped = false;
  LifecycleSubscription? _exit;
  void Function()? _stopCapture;

  late final Telemetry root = _Logger(this, const <String, Object?>{});

  void warn(String message) {
    try {
      final channel = config.warn;
      if (channel != null) {
        channel(message);
      } else {
        // ignore: avoid_print
        print(message);
      }
    } catch (_) {
      // The warning channel is the last place telemetry can report to; when it
      // fails there is nowhere safer left, and throwing would reach the app.
    }
  }

  void _addCollector() {
    final endpoint = config.endpoint;
    if (endpoint == null || endpoint.isEmpty) return;
    final release = config.release ?? '';
    final environment = config.environment ?? '';
    if (release.isEmpty || environment.isEmpty) {
      warn(
        'telemetry: `endpoint` is set without `release` and `environment`, so '
        'nothing is sent.',
      );
      return;
    }
    addSink(
      CollectorSink(
        url: endpoint,
        app: config.app,
        release: release,
        environment: environment,
        sdk: config.sdk,
        sendSpans: config.sendSpans,
        spans: spans,
        seams: config.collector,
        scrub: policy.scrub,
        now: now,
        warn: warn,
      ),
    );
  }

  void _stopSink(TelemetrySink sink) {
    if (sink is! StoppableSink) return;
    try {
      (sink as StoppableSink).stop();
    } catch (error) {
      warn('telemetry: sink ${sink.name} stop failed ($error)');
    }
  }

  void addSink(TelemetrySink sink) {
    if (stopped) return;
    final replaced = sinks[sink.name];
    // A sink replaced under its name must not go on sending beside the new one.
    if (replaced != null && replaced != sink) _stopSink(replaced);
    sinks[sink.name] = sink;
  }

  /// Runs [make]; a failure is said, never thrown into the app.
  void guarded(String what, void Function() make) {
    if (stopped) return;
    try {
      make();
    } catch (error) {
      warn('telemetry: $what failed ($error)');
    }
  }

  void deliver(void Function(TelemetrySink sink) handOver) {
    for (final sink in List<TelemetrySink>.of(sinks.values)) {
      guarded('sink ${sink.name}', () => handOver(sink));
    }
  }

  Future<void> flush() => Future.wait(<Future<void>>[
    for (final sink in List<TelemetrySink>.of(sinks.values))
      Future<void>.sync(sink.flush).catchError((Object error) {
        warn('telemetry: sink ${sink.name} flush failed ($error)');
      }),
  ]).then((_) {});

  void _leaving() {
    deliver((sink) {
      if (sink is ClosingSink) {
        (sink as ClosingSink).flushClosing();
      } else {
        unawaited(
          sink.flush().catchError((Object error) {
            warn('telemetry: sink ${sink.name} flush failed ($error)');
          }),
        );
      }
    });
  }

  void stop() {
    if (stopped) return;
    _stopCapture?.call();
    _exit?.cancel();
    sinks.values.forEach(_stopSink);
    stopped = true;
    sinks.clear();
  }

  bool keeps(LogLevel level) {
    final minLevel = config.minLevel ?? preset.minLevel;
    if (LEVEL_ORDER[level]! < LEVEL_ORDER[minLevel]!) return false;
    if (level == LogLevel.error || level == LogLevel.fatal) return true;
    final rate = config.sample[level] ?? config.sampleRate ?? preset.sampleRate;
    if (rate >= 1) return true;
    if (rate <= 0) return false;
    return random() < rate;
  }

  Map<String, String> base() =>
      policy.cleanedContext(config.context?.call() ?? const <String, String>{});

  LogContext redacted(LogContext context) =>
      redact(context, config.redactKeys ?? const <String>[]);

  String newId(int length) {
    final digits = <String>[
      for (var i = 0; i < length; i++)
        min(15, (random() * 16).floor()).toRadixString(16),
    ].join();
    return _allZeros.hasMatch(digits) ? '${digits.substring(1)}1' : digits;
  }

  bool allowsWork(String name) {
    if (name.isNotEmpty && policy.checkName(name)) return true;
    warn(
      'telemetry: "${policy.clean(name)}" is not a name of work this app '
      'allows, so its trace is not sent.',
    );
    return false;
  }

  void deliverWork(WorkReport work, String? screen) {
    final record = WorkRecord(
      app: config.app,
      env: config.env,
      traceId: work.traceId,
      spanId: work.spanId,
      name: policy.clean(work.name),
      startTime: work.startTime,
      endTime: work.endTime,
      failed: work.failed,
      attributes: <String, String>{
        'screen': ?screen,
        'logged': ?work.logged?.name,
      },
    );
    deliver((sink) {
      if (sink is TraceSink) (sink as TraceSink).work(record);
    });
  }
}

class _Span implements Span {
  _Span(this._onEnd);

  final void Function(SpanEndOptions?) _onEnd;
  bool _ended = false;

  @override
  void end([SpanEndOptions? opts]) {
    if (_ended) return;
    _ended = true;
    _onEnd(opts);
  }
}

class _Work implements Work, WorkLog {
  _Work(this._logger, this.traceId);

  final _Logger _logger;

  @override
  final String? traceId;

  bool failed = false;
  WorkLogged? logged;

  Map<String, String> get _own => <String, String>{_workTraceField: ?traceId};

  @override
  WorkLog get log => this;

  @override
  void fail() => failed = true;

  @override
  void info(String message, [LogContext? context, Object? error]) =>
      _logger.emit(LogLevel.info, message, context, error, _own);

  @override
  void warn(String message, [LogContext? context, Object? error]) {
    logged ??= WorkLogged.warn;
    _logger.emit(LogLevel.warn, message, context, error, _own);
  }

  @override
  void error(String message, [LogContext? context, Object? error]) {
    logged = WorkLogged.error;
    _logger.emit(LogLevel.error, message, context, error, _own);
  }
}

class _Logger implements Telemetry {
  _Logger(this._core, this._bound);

  final _Core _core;
  final LogContext _bound;

  ResolvedPolicy get _policy => _core.policy;

  Map<String, String> _attributes(LogContext? context) =>
      _policy.allowedAttributes(
        _core.redacted(<String, Object?>{..._bound, ...?context}),
      );

  void emit(
    LogLevel level,
    String message, [
    LogContext? context,
    Object? error,
    Map<String, String> own = const <String, String>{},
  ]) {
    _core.guarded('a log record', () {
      if (!_core.keeps(level)) return;
      final named = _policy.checkName(message);
      if (!named) {
        _core.warn(
          'telemetry: "${_policy.clean(message)}" is not a log name this app '
          'allows; it was sent as $refusedName.',
        );
      }
      final text = named ? _policy.clean(message) : refusedName;
      final attributes = named ? _attributes(context) : <String, String>{};
      final described = named && error != null
          ? _policy.cleanedContext(
              _policy.policy.describeError?.call(error)?.context ??
                  const <String, String>{},
            )
          : const <String, String>{};
      final record = LogRecord(
        level: level,
        message: text,
        timestamp: _core.now(),
        app: _core.config.app,
        env: _core.config.env,
        // The app's base context wins over a caller's keys; a related error's
        // context comes after it, and the logger's own last.
        context: <String, Object?>{
          ...attributes,
          ..._core.base(),
          ...described,
          ...own,
        },
        key: logKey(level.wireName, text, <String, String>{
          ...attributes,
          ...described,
        }),
      );
      _core.deliver((sink) => sink.log(record));
    });
  }

  @override
  void debug(String message, [LogContext? context, Object? error]) =>
      emit(LogLevel.debug, message, context, error);

  @override
  void info(String message, [LogContext? context, Object? error]) =>
      emit(LogLevel.info, message, context, error);

  @override
  void warn(String message, [LogContext? context, Object? error]) =>
      emit(LogLevel.warn, message, context, error);

  @override
  void error(String message, [LogContext? context, Object? error]) =>
      emit(LogLevel.error, message, context, error);

  @override
  void fatal(String message, [LogContext? context, Object? error]) =>
      emit(LogLevel.fatal, message, context, error);

  @override
  void exception(
    Object? error, [
    LogContext? context,
    String? key,
    StackTrace? stackTrace,
  ]) {
    _core.guarded('an exception record', () {
      if (_policy.isIgnored(error)) return;
      final parts = ExceptionParts.of(error, stackTrace, _policy);
      // A caller's `source` (where the exception was caught) is the logger's
      // own field on an exception, so it is let through a key policy.
      final caller = _policy.allowedAttributes(
        _core.redacted(<String, Object?>{..._bound, ...?context}),
        allow: context?[exceptionSourceField] == null
            ? null
            : exceptionSourceField,
      );
      final record = ExceptionRecord(
        type: parts.type,
        value: parts.value,
        frames: parts.frames,
        timestamp: _core.now(),
        app: _core.config.app,
        env: _core.config.env,
        context: <String, String>{
          ..._core.base(),
          ...caller,
          ...parts.described,
        },
        key: key == null
            ? parts.key(caller[exceptionSourceField])
            : _policy.scrub(key),
      );
      _core.deliver((sink) {
        if (sink is ExceptionSink) (sink as ExceptionSink).exception(record);
      });
    });
  }

  @override
  void event(String name, [LogContext? attributes, String? key]) {
    _core.guarded('an event record', () {
      final record = EventRecord(
        name: _policy.clean(name),
        timestamp: _core.now(),
        app: _core.config.app,
        env: _core.config.env,
        attributes: <String, String>{
          ..._attributes(attributes),
          ..._core.base(),
        },
        key: '${_policy.scrub(name)}|${_policy.scrub(key ?? name)}',
      );
      _core.deliver((sink) {
        if (sink is EventSink) (sink as EventSink).event(record);
      });
    });
  }

  @override
  Telemetry child(LogContext context) =>
      _Logger(_core, <String, Object?>{..._bound, ...context});

  @override
  Span startSpan(String name, [LogContext? attributes]) {
    int? started;
    _core.guarded('a span', () => started = _core.now());
    return _Span((opts) {
      final startTime = started;
      if (startTime == null) return;
      _core.guarded('a span record', () {
        final endTime = _core.now();
        final failure = opts?.error;
        final message = messageOf(failure);
        final record = SpanRecord(
          name: _policy.clean(name),
          startTime: startTime,
          endTime: endTime,
          durationMs: endTime - startTime,
          app: _core.config.app,
          env: _core.config.env,
          context: <String, Object?>{
            ..._attributes(<String, Object?>{
              ...?attributes,
              ...?opts?.attributes,
            }),
            ..._core.base(),
          },
          status: failure != null ? 'error' : 'ok',
          error: failure == null
              ? null
              : SpanError(
                  name: _policy.clean(
                    failure is Error || failure is Exception
                        ? exceptionTypeOf(failure)
                        : 'Error',
                  ),
                  message: _policy.clean(
                    message.isEmpty ? textOf(failure) ?? '' : message,
                  ),
                ),
        );
        _core.deliver((sink) => sink.span(record));
      });
    });
  }

  @override
  void reportCall(CallReport call) {
    _core.guarded('a call span', () {
      if (_core.spans == null) return;
      final name = _policy.clean(call.name);
      final problem =
          _timingProblem(
            call.traceId,
            call.spanId,
            call.startTime,
            call.endTime,
          ) ??
          (name.isEmpty ? 'it has no name' : null);
      if (problem != null) {
        _core.warn('telemetry: a call was not sent as a span: $problem.');
        return;
      }
      // Refused keys are dropped, not listed: a span carries only its own
      // attributes.
      final attributes = _policy.allowedAttributes(
        _core.redacted(<String, Object?>{...call.attributes}),
      )..remove(refusedKeysField);
      final screen = _core.base()['screen'];
      final record = CallRecord(
        app: _core.config.app,
        env: _core.config.env,
        traceId: call.traceId,
        spanId: call.spanId,
        name: name,
        startTime: call.startTime,
        endTime: call.endTime,
        failed: call.failed,
        attributes: <String, String>{...attributes, 'screen': ?screen},
      );
      _core.deliver((sink) {
        if (sink is TraceSink) (sink as TraceSink).call(record);
      });
    });
  }

  WorkReport? _startWork(String name) {
    WorkReport? started;
    _core.guarded('the start of work', () {
      if (!_core.allowsWork(name) || _core.spans == null) return;
      if (!_core.sinks.values.any((sink) => sink is TraceSink)) return;
      final startTime = _core.now();
      started = WorkReport(
        name: name,
        traceId: _core.newId(_traceIdLength),
        spanId: _core.newId(_spanIdLength),
        startTime: startTime,
        endTime: startTime,
        failed: false,
      );
    });
    return started;
  }

  @override
  Future<T> work<T>(String name, FutureOr<T> Function(Work work) run) async {
    final started = _startWork(name);
    final work = _Work(this, started?.traceId);
    void finish() {
      if (started == null) return;
      _core.guarded('the end of work', () {
        // A clock that moved back would end the work before it started.
        final endTime = max(started.startTime, _core.now());
        _core.deliverWork(
          WorkReport(
            name: name,
            traceId: started.traceId,
            spanId: started.spanId,
            startTime: started.startTime,
            endTime: endTime,
            failed: work.failed,
            logged: work.logged,
          ),
          _core.base()['screen'],
        );
      });
    }

    try {
      final result = await run(work);
      finish();
      return result;
    } catch (error) {
      work.failed = true;
      var ignored = false;
      _core.guarded('the end of work', () {
        ignored = _policy.isIgnored(error);
      });
      if (!ignored) finish();
      rethrow;
    }
  }

  @override
  void reportWork(WorkReport work) {
    _core.guarded('a work report', () {
      if (_core.spans == null) return;
      final problem = _timingProblem(
        work.traceId,
        work.spanId,
        work.startTime,
        work.endTime,
      );
      if (problem != null) {
        _core.warn('telemetry: work was not sent: $problem.');
        return;
      }
      // Timed elsewhere, so the screen now showing says nothing of it.
      if (_core.allowsWork(work.name)) _core.deliverWork(work, null);
    });
  }

  @override
  void measure(String type, num durationMs) {
    _core.guarded('a measurement', () {
      if (_core.spans == null) return;
      final name = _policy.clean(type);
      if (name.isEmpty) {
        _core.warn('telemetry: a measurement was not sent: it has no type.');
        return;
      }
      if (!durationMs.isFinite || durationMs < 0) {
        _core.warn(
          'telemetry: a measurement was not sent: its duration is not a number '
          'of milliseconds.',
        );
        return;
      }
      final base = _core.base();
      final record = MeasurementRecord(
        app: _core.config.app,
        env: _core.config.env,
        type: name,
        durationMs: durationMs,
        timestamp: _core.now(),
        context: <String, String>{
          'screen': ?base['screen'],
          'client': ?base['client'],
        },
      );
      _core.deliver((sink) {
        if (sink is MeasurementSink) {
          (sink as MeasurementSink).measurement(record);
        }
      });
    });
  }

  @override
  bool spansOn() =>
      !_core.stopped &&
      _core.spans != null &&
      _core.sinks.containsKey(collectorSinkName);

  @override
  Future<void> flush() => _core.flush();

  @override
  List<String> get sinks => List<String>.of(_core.sinks.keys);

  @override
  void addSink(TelemetrySink sink) => _core.addSink(sink);

  @override
  void removeSink(String name) => _core.sinks.remove(name);

  @override
  void stop() => _core.stop();
}
