import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('installCrashCapture — hooks route to the sink pipeline', () {
    test('FlutterError.onError -> error record (non-fatal); prior handler '
        'preserved', () {
      final t = createTelemetry(
        const TelemetryConfig(app: 'svc', env: TelemetryEnv.development),
      );
      final mock = createMockSink();
      t.addSink(mock);

      var priorCalled = false;
      final saved = FlutterError.onError;
      FlutterError.onError = (d) => priorCalled = true;

      final guard = installCrashCapture(
        t,
        store: MemoryDurableStore(),
        installIsolateListener: false,
      );

      FlutterError.reportError(
        FlutterErrorDetails(
          exception: StateError('render boom'),
          stack: StackTrace.current,
          library: 'test',
        ),
      );

      final error = mock.exceptions.single;
      expect(error.value, contains('render boom'));
      expect(error.context['source'], 'FlutterError.onError');
      expect(priorCalled, isTrue, reason: 'previous handler chained');

      guard.dispose();
      FlutterError.onError = saved;
    });

    test('PlatformDispatcher.onError: the crash is saved, scrubbed, until the '
        'sinks have flushed it', () async {
      final t = createTelemetry(
        const TelemetryConfig(app: 'svc', env: TelemetryEnv.development),
      );
      final mock = createMockSink();
      t.addSink(mock);
      final store = MemoryDurableStore();

      final guard = installCrashCapture(
        t,
        store: store,
        installIsolateListener: false,
      );

      final handled = PlatformDispatcher.instance.onError!(
        StateError('async boom for pat@example.com'),
        StackTrace.current,
      );

      expect(handled, isTrue);
      expect(mock.exceptions.single.type, 'StateError');
      expect(mock.exceptions.single.value, contains('async boom for redacted'));
      // Saved before the flush, so a process that dies now does not lose it.
      expect(store.read('telemetry.crash'), contains('async boom'));
      expect(store.read('telemetry.crash'), isNot(contains('pat@example.com')));

      await Future<void>.delayed(Duration.zero);
      // Flushed: the next run must not report it a second time.
      expect(store.read('telemetry.crash'), isNull);

      guard.dispose();
    });

    test('crash-on-next-launch: a crash persisted by a prior run is '
        're-emitted as fatal on the next install, then cleared', () {
      final store = MemoryDurableStore();
      // Simulate: previous process died after persisting a fatal crash.
      debugWritePersistedCrash(
        store,
        message: 'died last launch',
        type: 'OutOfMemoryError',
      );

      final t = createTelemetry(
        const TelemetryConfig(app: 'svc', env: TelemetryEnv.development),
      );
      final mock = createMockSink();
      t.addSink(mock);

      final guard = installCrashCapture(
        t,
        store: store,
        installIsolateListener: false,
      );

      // Replayed immediately on install.
      final error = mock.exceptions.single;
      expect(error.type, 'OutOfMemoryError');
      expect(error.value, 'died last launch');
      expect(error.context['source'], 'crash-on-next-launch');
      // Cleared so it is not re-sent on the run after.
      expect(store.read('telemetry.crash'), isNull);

      guard.dispose();
    });

    test('dispose restores the previous handlers', () {
      final before = FlutterError.onError;
      final beforePd = PlatformDispatcher.instance.onError;
      final t = createTelemetry(
        const TelemetryConfig(app: 'svc', env: TelemetryEnv.development),
      );
      final guard = installCrashCapture(
        t,
        store: MemoryDurableStore(),
        installIsolateListener: false,
      );
      expect(identical(FlutterError.onError, before), isFalse);
      guard.dispose();
      expect(identical(FlutterError.onError, before), isTrue);
      expect(identical(PlatformDispatcher.instance.onError, beforePd), isTrue);
    });

    test('crash record flows all the way through a durable sink', () async {
      final transport = RecordingDurableTransport();
      final t = createTelemetry(
        const TelemetryConfig(app: 'svc', env: TelemetryEnv.development),
      );
      t.addSink(createDurableSink(transport, store: MemoryDurableStore()));
      final guard = installCrashCapture(
        t,
        store: MemoryDurableStore(),
        installIsolateListener: false,
      );

      PlatformDispatcher.instance.onError!(
        StateError('pipeline'),
        StackTrace.current,
      );
      await t.flush();

      expect(transport.delivered, hasLength(1));
      expect(
        (transport.delivered.single['record'] as Map)['value'],
        contains('pipeline'),
      );
      guard.dispose();
    });
  });
}
