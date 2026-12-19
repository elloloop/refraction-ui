import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:refraction_ui/refraction_ui.dart';

import '../example/lib/use_cases/snackbar_use_cases.dart';
import 'golden_test_helper.dart';

void main() {
  group('RefractionSnackbar Goldens', () {
    GoldenBuilder scenarios() => GoldenBuilder.column()
      ..addScenario(
        'With an action',
        Builder(builder: (ctx) => actionSnackbar(ctx)),
      )
      ..addScenario(
        'Message only',
        Builder(builder: (ctx) => plainSnackbar(ctx)),
      );

    /// Presses the button named [button], and lets the bar come in.
    Future<void> shown(
      WidgetTester tester,
      String golden,
      String button,
    ) async {
      await screenMatchesGolden(
        tester,
        golden,
        customPump: (tester) async {
          await tester.tap(find.text(button));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
        },
      );
      // Its time runs out before the test ends.
      await tester.pump(const Duration(seconds: 7));
      await tester.pump(const Duration(milliseconds: 300));
    }

    testGoldens('snackbar_use_cases_light', tags: ['golden'], (tester) async {
      await loadAppFonts();
      await tester.pumpWidgetBuilder(
        scenarios().build(),
        wrapper: (child) => buildThemedChild(
          child,
          ThemeData.light(),
          RefractionThemeData.light(),
        ),
        surfaceSize: const Size(720, 420),
      );
      await shown(tester, 'snackbar_use_cases_light', 'Archive');
    });

    testGoldens('snackbar_use_cases_dark', tags: ['golden'], (tester) async {
      await loadAppFonts();
      await tester.pumpWidgetBuilder(
        scenarios().build(),
        wrapper: (child) => buildThemedChild(
          child,
          ThemeData.dark(),
          RefractionThemeData.dark(),
        ),
        surfaceSize: const Size(720, 420),
      );
      await shown(tester, 'snackbar_use_cases_dark', 'Archive');
    });
  });
}
