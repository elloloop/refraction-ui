import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// Test [LifecycleHook] whose registered exit listener can be fired manually.
class _FakeLifecycleHook implements LifecycleHook {
  void Function()? _listener;

  void fireExit() => _listener?.call();

  @override
  LifecycleSubscription onExit(void Function() onExit) {
    _listener = onExit;
    return _FakeSub();
  }
}

class _FakeSub implements LifecycleSubscription {
  @override
  void cancel() {}
}

void main() {
  group('createTelemetry — parity with telemetry-manager.ts', () {
    test('disabled -> noop, zero emissions', () {
      final t = createTelemetry(
        const TelemetryConfig(
          app: 'a',
          env: TelemetryEnv.development,
          enabled: false,
        ),
      );
      final mock = createMockSink();
      t.addSink(mock); // noop ignores
      t.error('should not emit');
      expect(t.sinks, isEmpty);
      expect(mock.logs, isEmpty);
    });

    test('no endpoint -> console-only (single console sink)', () {
      final t = createTelemetry(
        const TelemetryConfig(app: 'a', env: TelemetryEnv.development),
      );
      expect(t.sinks, <String>['console']);
    });

    test('dev preset: debug passes, sync delivery to a custom sink', () {
      final t = createTelemetry(
        const TelemetryConfig(app: 'svc', env: TelemetryEnv.development),
      );
      final mock = createMockSink();
      t.addSink(mock);
      t.debug('d', <String, Object?>{'x': 1});
      expect(mock.logs, hasLength(1));
      final r = mock.logs.single;
      expect(r.level, LogLevel.debug);
      expect(r.app, 'svc');
      expect(r.env, TelemetryEnv.development);
      expect(r.context, <String, Object?>{'x': '1'});
    });

    test('prod preset: below warn dropped, warn+ delivered at once', () {
      final t = createTelemetry(
        const TelemetryConfig(app: 'svc', env: TelemetryEnv.production),
        randomSource: () => 0.99,
      );
      final mock = createMockSink();
      t.addSink(mock);

      t.debug('drop');
      t.info('drop');
      expect(mock.logs, isEmpty); // below minLevel (warn)

      t.warn('kept');
      expect(mock.logs.single.message, 'kept');
      // As on the web, production prints nothing.
      expect(t.sinks, <String>['mock']);
    });

    test('sampling never drops an error or a fatal line', () {
      final t = createTelemetry(
        const TelemetryConfig(
          app: 'svc',
          env: TelemetryEnv.development,
          sampleRate: 0,
        ),
      );
      final mock = createMockSink();
      t.addSink(mock);
      t.warn('sampled out');
      t.error('kept');
      t.fatal('kept too');
      expect(mock.logs.map((r) => r.message), <String>['kept', 'kept too']);
    });

    test('a rate per level overrides the shared one', () {
      final t = createTelemetry(
        const TelemetryConfig(
          app: 'svc',
          env: TelemetryEnv.development,
          sampleRate: 0.5,
          sample: <LogLevel, double>{LogLevel.info: 1},
        ),
        randomSource: () => 0.9,
      );
      final mock = createMockSink();
      t.addSink(mock);
      t.debug('dropped');
      t.info('kept');
      expect(mock.logs.single.message, 'kept');
    });

    test(
      'redaction applies to log + span context (deep, case-insensitive)',
      () {
        final t = createTelemetry(
          const TelemetryConfig(
            app: 'svc',
            env: TelemetryEnv.development,
            redactKeys: <String>['password'],
          ),
        );
        final mock = createMockSink();
        t.addSink(mock);
        t.warn('w', <String, Object?>{'Password': 'secret', 'ok': 1});
        expect(mock.logs.single.context['Password'], '[REDACTED]');
        expect(mock.logs.single.context['ok'], '1');

        t.startSpan('s', <String, Object?>{'password': 'x'}).end();
        expect(mock.spans.single.context['password'], '[REDACTED]');
      },
    );

    test('child loggers merge bound context; parent unaffected', () {
      final t = createTelemetry(
        const TelemetryConfig(app: 'svc', env: TelemetryEnv.development),
      );
      final mock = createMockSink();
      t.addSink(mock);

      final session = t.child(<String, Object?>{'sessionId': 's-1'});
      final turn = session.child(<String, Object?>{'turnId': 't-7'});
      turn.info('hello', <String, Object?>{'extra': true});

      final ctx = mock.logs.single.context;
      expect(ctx['sessionId'], 's-1');
      expect(ctx['turnId'], 't-7');
      expect(ctx['extra'], 'true');

      // Parent has no bound child context.
      t.info('root');
      expect(mock.logs.last.context.containsKey('sessionId'), isFalse);
    });

    test('span lifecycle: duration, ok status, idempotent end, error', () {
      final t = createTelemetry(
        const TelemetryConfig(app: 'svc', env: TelemetryEnv.development),
      );
      final mock = createMockSink();
      t.addSink(mock);

      final span = t.startSpan('llm-call', <String, Object?>{'model': 'gpt'});
      span.end();
      span.end(); // idempotent — second emission suppressed
      expect(mock.spans, hasLength(1));
      final ok = mock.spans.single;
      expect(ok.name, 'llm-call');
      expect(ok.status, 'ok');
      expect(ok.error, isNull);
      expect(ok.durationMs, greaterThanOrEqualTo(0));
      expect(ok.endTime, greaterThanOrEqualTo(ok.startTime));
      expect(ok.context['model'], 'gpt');

      t
          .startSpan('boom')
          .end(
            SpanEndOptions(
              error: StateError('bad'),
              attributes: <String, Object?>{'phase': 2},
            ),
          );
      final errSpan = mock.spans.last;
      expect(errSpan.status, 'error');
      expect(errSpan.error, isNotNull);
      expect(errSpan.error!.message, contains('bad'));
      expect(errSpan.context['phase'], '2');
    });

    test('addSink/removeSink + insertion-ordered sink names', () {
      final t = createTelemetry(
        const TelemetryConfig(app: 'svc', env: TelemetryEnv.development),
      );
      t.addSink(createMockSink('a'));
      t.addSink(createMockSink('b'));
      expect(t.sinks, <String>['console', 'a', 'b']);
      t.removeSink('a');
      expect(t.sinks, <String>['console', 'b']);
    });

    test('leaving the app flushes a sink that holds records', () {
      final hook = _FakeLifecycleHook();
      final t = createTelemetry(
        const TelemetryConfig(app: 'svc', env: TelemetryEnv.production),
        lifecycleHook: hook,
      );
      final mock = createMockSink();
      t.addSink(mock);
      hook.fireExit();
      expect(mock.flushCalls, 1);
    });
  });

  group('what leaves is what the web library would send', () {
    late MockSinkExtended mock;
    late List<String> warnings;

    Telemetry telemetry({
      TelemetryPolicy policy = const TelemetryPolicy(),
      Map<String, String> Function()? context,
      TelemetrySpans? spans,
    }) {
      warnings = <String>[];
      mock = createMockSink();
      return createTelemetry(
        TelemetryConfig(
          app: 'svc',
          env: TelemetryEnv.production,
          policy: policy,
          context: context,
          spans: spans,
          warn: warnings.add,
          now: () => 1000,
        ),
      )..addSink(mock);
    }

    test('messages and values are text, scrubbed and cut', () {
      telemetry().error('mail pat@example.com', <String, Object?>{
        'url': 'https://a.test/?token=abc',
        'count': 2.0,
        'long': 'x' * 400,
        'gone': null,
        'map': <String, Object?>{'email': 'pat@example.com'},
      });
      final record = mock.logs.single;
      expect(record.message, 'mail redacted');
      expect(record.context['url'], 'https://a.test/?token=redacted');
      expect(record.context['count'], '2');
      expect((record.context['long']! as String).length, 300);
      expect(record.context.containsKey('gone'), isFalse);
      expect(record.context['map'], '[object Object]');
      expect(record.timestamp, 1000);
    });

    test('a refused name carries no attributes, refused keys are listed', () {
      final t = telemetry(
        policy: TelemetryPolicy(
          checkName: (name) => name == 'known',
          refusedAs: (key) => key == 'title' ? 'title' : null,
        ),
        context: () => <String, String>{'screen': 'home'},
      );
      t.error('free text', <String, Object?>{'a': 1});
      t.error('known', <String, Object?>{'title': 'secret', 'screen': 'no'});
      expect(mock.logs.first.message, 'log_name_refused');
      expect(mock.logs.first.context, <String, Object?>{'screen': 'home'});
      expect(mock.logs.last.context, <String, Object?>{
        'refused_keys': 'title',
        'screen': 'home',
      });
      expect(warnings.single, contains('not a log name'));
    });

    test('exceptions and events are recorded, ignored ones are not', () {
      final t = telemetry(
        policy: const TelemetryPolicy(ignoreMessages: <Pattern>['harmless']),
      );
      t.exception(StateError('harmless'));
      t.exception(
        const FormatException('bad pat@example.com'),
        <String, Object?>{'source': 'render'},
        null,
        StackTrace.fromString('#0      f (package:a/b.dart:3:7)'),
      );
      t.event('saved', <String, Object?>{'n': 1});
      final error = mock.exceptions.single;
      expect(error.type, 'FormatException');
      expect(error.value, 'bad redacted');
      expect(error.frames.single.function, 'f');
      expect(error.frames.single.lineno, 3);
      expect(error.context, <String, String>{'source': 'render'});
      expect(mock.events.single.name, 'saved');
      expect(mock.events.single.attributes, <String, String>{'n': '1'});
    });

    test('a sink that throws does not reach the app or the other sinks', () {
      final t = telemetry();
      t.removeSink('mock');
      t.addSink(_ThrowingSink());
      t.addSink(mock);
      t.error('still sent');
      expect(mock.logs, hasLength(1));
      expect(warnings.single, contains('sink broken failed'));
      expect(t.flush(), completes);
    });

    test('work is traced, and its lines name the trace', () async {
      final t = telemetry(spans: const TelemetrySpans(serviceName: 's'));
      await t.work('import', (work) => work.log.warn('slow'));
      final work = mock.works.single;
      expect(work.name, 'import');
      expect(work.traceId, matches(RegExp(r'^[0-9a-f]{32}$')));
      expect(work.failed, isFalse);
      expect(work.attributes, <String, String>{'logged': 'warn'});
      expect(mock.logs.single.context['work_trace_id'], work.traceId);

      await expectLater(
        t.work('import', (_) => throw StateError('x')),
        throwsStateError,
      );
      expect(mock.works.last.failed, isTrue);
    });

    test('calls and measurements need valid ids and times', () {
      final t = telemetry(spans: const TelemetrySpans(serviceName: 's'));
      t.reportCall(
        const CallReport(
          traceId: 'nope',
          spanId: '00f067aa0ba902b7',
          name: 'GET',
          startTime: 1,
          endTime: 2,
          failed: false,
        ),
      );
      t.measure('load', -1);
      t.measure('load', 12);
      expect(mock.calls, isEmpty);
      expect(mock.measurements.single.durationMs, 12);
      expect(warnings, hasLength(2));
    });

    test('stop stops the sinks and records nothing afterwards', () {
      final t = telemetry();
      t.stop();
      t.error('late');
      expect(mock.stopCalls, 1);
      expect(mock.logs, isEmpty);
      expect(t.sinks, isEmpty);
    });
  });
}

class _ThrowingSink implements TelemetrySink {
  @override
  String get name => 'broken';

  @override
  void log(LogRecord record) => throw StateError('no');

  @override
  void span(SpanRecord record) {}

  @override
  Future<void> flush() async => throw StateError('no');
}
