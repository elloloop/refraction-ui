import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

void _enter(AppLifecycleState state) =>
    TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged(state);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('mobile lifecycle flush', () {
    late MockSinkExtended mock;
    late Telemetry telemetry;

    setUp(() {
      _enter(AppLifecycleState.resumed);
      mock = createMockSink();
      telemetry = createTelemetry(
        const TelemetryConfig(app: 'svc', env: TelemetryEnv.production),
      )..addSink(mock);
    });

    tearDown(() {
      telemetry.stop();
      _enter(AppLifecycleState.resumed);
    });

    test('flushes once each time the app leaves the screen', () {
      _enter(AppLifecycleState.inactive); // A dialog, not a leaving.
      expect(mock.flushCalls, 0);

      _enter(AppLifecycleState.hidden);
      expect(mock.flushCalls, 1);
      _enter(AppLifecycleState.paused); // The same leaving.
      expect(mock.flushCalls, 1);

      _enter(AppLifecycleState.hidden);
      _enter(AppLifecycleState.inactive);
      _enter(AppLifecycleState.resumed);
      expect(mock.flushCalls, 1);
      _enter(AppLifecycleState.inactive);
      _enter(AppLifecycleState.hidden);
      expect(mock.flushCalls, 2);
    });

    test('a cancelled subscription hears nothing more', () {
      var calls = 0;
      final subscription = LifecycleHook().onExit(() => calls++);
      subscription.cancel();
      _enter(AppLifecycleState.hidden);
      expect(calls, 0);
    });
  });
}
