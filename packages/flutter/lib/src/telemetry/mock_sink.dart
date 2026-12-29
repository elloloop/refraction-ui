/// Recording sink for tests — a 1:1 port of
/// `@refraction-ui/logger` `mock-sink.ts`. Mirrors `createMockAIProvider`.
library;

import 'types.dart';

/// A [TelemetrySink] that records everything for assertions instead of doing
/// I/O. Used to test the manager and the Faro engine without any network.
class MockSinkExtended
    implements
        TelemetrySink,
        ExceptionSink,
        EventSink,
        TraceSink,
        MeasurementSink,
        StoppableSink {
  /// Creates a [MockSinkExtended] with the given engine [name].
  MockSinkExtended([this._name = 'mock']);

  final String _name;

  /// Every log record received, in order.
  final List<LogRecord> logs = <LogRecord>[];

  /// Every span record received, in order.
  final List<SpanRecord> spans = <SpanRecord>[];

  /// Every exception received, in order.
  final List<ExceptionRecord> exceptions = <ExceptionRecord>[];

  /// Every event received, in order.
  final List<EventRecord> events = <EventRecord>[];

  /// Every call received, in order.
  final List<CallRecord> calls = <CallRecord>[];

  /// Every piece of work received, in order.
  final List<WorkRecord> works = <WorkRecord>[];

  /// Every measurement received, in order.
  final List<MeasurementRecord> measurements = <MeasurementRecord>[];

  /// Number of times [flush] was called.
  int flushCalls = 0;

  /// Number of times [stop] was called.
  int stopCalls = 0;

  @override
  String get name => _name;

  @override
  void log(LogRecord record) => logs.add(record);

  @override
  void span(SpanRecord record) => spans.add(record);

  @override
  void exception(ExceptionRecord record) => exceptions.add(record);

  @override
  void event(EventRecord record) => events.add(record);

  @override
  void call(CallRecord record) => calls.add(record);

  @override
  void work(WorkRecord record) => works.add(record);

  @override
  void measurement(MeasurementRecord record) => measurements.add(record);

  @override
  void stop() => stopCalls++;

  @override
  Future<void> flush() async {
    flushCalls++;
  }
}

/// `createMockSink` — a [TelemetrySink] that records everything for
/// assertions instead of doing I/O.
MockSinkExtended createMockSink([String name = 'mock']) =>
    MockSinkExtended(name);
