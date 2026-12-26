import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:refraction_ui/refraction_ui.dart';

import '../example/lib/use_cases/steps_use_cases.dart';
import 'golden_test_helper.dart';

void main() {
  group('RefractionSteps Golden Tests', () {
    testGoldens('Steps Use Cases', tags: ['golden'], (tester) async {
      final builder = GoldenBuilder.column()
        ..addScenario('Vertical', Builder(builder: (ctx) => verticalSteps(ctx)))
        ..addScenario(
          'Horizontal',
          Builder(builder: (ctx) => horizontalSteps(ctx)),
        );

      await tester.pumpWidgetBuilder(
        builder.build(),
        wrapper: (child) => buildThemedChild(
          child,
          ThemeData.light(),
          RefractionThemeData.light(),
        ),
        surfaceSize: const Size(600, 800),
      );

      await screenMatchesGolden(
        tester,
        'steps_use_cases_light',
        // Until the circles have reached the colors of the theme.
        customPump: (tester) => tester.pumpAndSettle(),
      );

      await tester.pumpWidgetBuilder(
        builder.build(),
        wrapper: (child) => buildThemedChild(
          child,
          ThemeData.dark(),
          RefractionThemeData.dark(),
        ),
        surfaceSize: const Size(600, 800),
      );

      await screenMatchesGolden(
        tester,
        'steps_use_cases_dark',
        // Until the circles have reached the colors of the theme.
        customPump: (tester) => tester.pumpAndSettle(),
      );
    });
  });
}
