/// Sends records to the app's collector endpoint, in the wire shape of
/// `@refraction-ui/logger` `collector-sink.ts`.
library;

import 'browser_summary.dart';
import 'collector.dart';
import 'collector_transport.dart' as platform;
import 'collector_wire.dart';
import 'scrub.dart';
import 'types.dart';

/// Name of the collector sink.
const String collectorSinkName = 'collector';

/// The collector sink.
class CollectorSink
    implements
        TelemetrySink,
        ExceptionSink,
        EventSink,
        TraceSink,
        MeasurementSink,
        ClosingSink,
        StoppableSink {
  /// Creates a [CollectorSink] for [url].
  CollectorSink({
    required String url,
    required this.app,
    required String release,
    required String environment,
    required int Function() now,
    required void Function(String) warn,
    TelemetrySdk? sdk,
    this.sendSpans = false,
    TelemetrySpans? spans,
    CollectorSeams? seams,
    String Function(String)? scrub,
  }) : _release = release,
       _environment = environment,
       _sdk = sdk,
       _scrub = scrub ?? scrubText {
    _resource = spans == null
        ? null
        : <Map<String, Object>>[
            otlpAttribute('service.name', spans.serviceName),
            otlpAttribute('service.version', release),
            otlpAttribute('deployment.environment', environment),
          ];
    _collector = Collector(
      url: url,
      domain: app,
      meta: _meta,
      resource: _resource,
      now: now,
      warn: warn,
      deliver: seams?.deliver,
      setTimer: seams?.setTimer,
      keepaliveBudget: seams?.keepaliveBudget,
    );
  }

  /// App name, the domain of events.
  final String app;

  /// Send `startSpan` spans, as events.
  final bool sendSpans;

  final String _release;
  final String _environment;
  final TelemetrySdk? _sdk;
  final String Function(String) _scrub;
  late final List<Map<String, Object>>? _resource;
  late final Collector _collector;

  @override
  String get name => collectorSinkName;

  Map<String, Object?> _meta() {
    final location = platform.pageLocation();
    final agent = platform.userAgent();
    final sdk = _sdk;
    return <String, Object?>{
      'app': <String, String>{
        'name': app,
        'version': _release,
        'environment': _environment,
      },
      if (location != null)
        'page': <String, String>{
          'url': _scrub(
            scrubUrl('${location.origin}${scrubPath(location.pathname)}'),
          ),
        },
      if (agent != null) 'browser': browserSummary(agent),
      'sdk': sdk == null
          ? collectorSdk
          : <String, String>{'name': sdk.name, 'version': sdk.version},
    };
  }

  @override
  void log(LogRecord record) {
    final level = record.level == LogLevel.fatal
        ? LogLevel.error
        : record.level;
    _collector.report(
      <String, Object?>{
        'message': record.message,
        'level': level.wireName,
        'context': record.context,
      },
      record.key,
      at: record.timestamp,
      group: 'log|${record.level.wireName}|${record.message}',
    );
  }

  @override
  void exception(ExceptionRecord record) => _collector.report(
    <String, Object?>{
      'type': record.type,
      'value': record.value,
      if (record.frames.isNotEmpty)
        'stacktrace': <String, Object?>{
          'frames': <Object?>[for (final f in record.frames) f.toJson()],
        },
      'context': record.context,
    },
    record.key,
    at: record.timestamp,
  );

  @override
  void event(EventRecord record) => _collector.report(
    <String, Object?>{
      'name': record.name,
      'domain': app,
      'attributes': record.attributes,
    },
    record.key,
    at: record.timestamp,
  );

  @override
  void span(SpanRecord record) {
    if (!sendSpans) return;
    _collector.report(
      <String, Object?>{
        'name': 'span.${record.name}',
        'domain': app,
        'attributes': <String, Object?>{
          ...record.context,
          'duration_ms': '${record.durationMs}',
          'status': record.status,
        },
      },
      // Every span is its own report: spans are not repeats of each other.
      'span|${record.name}|${record.startTime}',
      at: record.endTime,
    );
  }

  Map<String, Object?> _spanOf(
    String traceId,
    String spanId,
    String name,
    int kind,
    int startTime,
    int endTime,
    Map<String, String> attributes, {
    required bool failed,
  }) => <String, Object?>{
    'traceId': traceId,
    'spanId': spanId,
    'name': name,
    'kind': kind,
    'startTimeUnixNano': unixNanos(startTime),
    'endTimeUnixNano': unixNanos(endTime),
    'status': <String, int>{'code': failed ? 2 : 1},
    'attributes': <Object>[
      for (final MapEntry(:key, :value) in attributes.entries)
        otlpAttribute(key, value),
    ],
  };

  @override
  void call(CallRecord r) => _collector.span(
    _spanOf(
      r.traceId,
      r.spanId,
      r.name,
      otlpClientKind,
      r.startTime,
      r.endTime,
      r.attributes,
      failed: r.failed,
    ),
  );

  @override
  void work(WorkRecord r) => _collector.span(
    _spanOf(
      r.traceId,
      r.spanId,
      r.name,
      otlpInternalKind,
      r.startTime,
      r.endTime,
      r.attributes,
      failed: r.failed,
    ),
  );

  @override
  void measurement(MeasurementRecord record) {
    if (_resource == null) return;
    _collector.measurement(<String, Object?>{
      'type': record.type,
      'values': <String, num>{'duration_ms': record.durationMs},
      'context': record.context,
    }, at: record.timestamp);
  }

  // An app's own flush: it is still running, so requests may retry.
  @override
  Future<void> flush() => _collector.flush(closing: false);

  @override
  void flushClosing() {
    _collector.flush();
  }

  @override
  void stop() => _collector.stop();
}
