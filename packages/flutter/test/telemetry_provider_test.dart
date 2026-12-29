import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

void main() {
  testWidgets('hands the logger and its scope to the widgets below', (
    tester,
  ) async {
    final telemetry = createTelemetry(
      const TelemetryConfig(app: 'svc', env: TelemetryEnv.development),
    );
    final mock = createMockSink();
    telemetry.addSink(mock);

    await tester.pumpWidget(
      TelemetryProvider(
        telemetry: telemetry,
        child: Builder(
          builder: (context) {
            TelemetryProvider.loggerOf(context, <String, Object?>{
              'screen': 'home',
            }).info('built');
            return const SizedBox();
          },
        ),
      ),
    );

    expect(mock.logs.single.context, <String, Object?>{'screen': 'home'});
  });

  testWidgets('records nothing, and does not fail, without a provider', (
    tester,
  ) async {
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          TelemetryProvider.of(context).error('nowhere');
          return const SizedBox();
        },
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
