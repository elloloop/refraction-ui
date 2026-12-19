import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:refraction_ui/refraction_ui.dart';

import '../example/lib/use_cases/swatch_picker_use_cases.dart';
import 'golden_test_helper.dart';

void main() {
  group('RefractionSwatchPicker Goldens', () {
    GoldenBuilder scenarios() => GoldenBuilder.column()
      ..addScenario(
        'Choosing a colour',
        Builder(builder: (ctx) => defaultSwatchPicker(ctx)),
      )
      ..addScenario(
        'Disabled',
        Builder(builder: (ctx) => disabledSwatchPicker(ctx)),
      );

    testGoldens('swatch_picker_use_cases_light', tags: ['golden'], (
      tester,
    ) async {
      await loadAppFonts();
      await tester.pumpWidgetBuilder(
        scenarios().build(),
        wrapper: (child) => buildThemedChild(
          child,
          ThemeData.light(),
          RefractionThemeData.light(),
        ),
        surfaceSize: const Size(400, 240),
      );
      await screenMatchesGolden(tester, 'swatch_picker_use_cases_light');
    });

    testGoldens('swatch_picker_use_cases_dark', tags: ['golden'], (
      tester,
    ) async {
      await loadAppFonts();
      await tester.pumpWidgetBuilder(
        scenarios().build(),
        wrapper: (child) => buildThemedChild(
          child,
          ThemeData.dark(),
          RefractionThemeData.dark(),
        ),
        surfaceSize: const Size(400, 240),
      );
      await screenMatchesGolden(tester, 'swatch_picker_use_cases_dark');
    });
  });
}
