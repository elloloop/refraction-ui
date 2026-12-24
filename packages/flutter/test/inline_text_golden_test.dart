import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:refraction_ui/refraction_ui.dart';

import '../example/lib/use_cases/highlight_text_use_cases.dart';
import '../example/lib/use_cases/keycap_use_cases.dart';
import 'golden_test_helper.dart';

void main() {
  group('Inline text Goldens', () {
    /// Each scenario on the theme's own background.
    Widget onBackground(WidgetBuilder builder) => Builder(
      builder: (context) => ColoredBox(
        color: context.refractionColors.background,
        child: builder(context),
      ),
    );

    GoldenBuilder scenarios() => GoldenBuilder.column()
      ..addScenario('Highlight text', onBackground(defaultHighlightText))
      ..addScenario('Keycap', onBackground(defaultKeycap))
      ..addScenario('Key legend', onBackground(defaultKeyLegend));

    for (final (name, material, refraction) in [
      ('light', ThemeData.light(), RefractionThemeData.light()),
      ('dark', ThemeData.dark(), RefractionThemeData.dark()),
    ]) {
      testGoldens('inline_text_use_cases_$name', tags: ['golden'], (
        tester,
      ) async {
        await loadAppFonts();
        await tester.pumpWidgetBuilder(
          scenarios().build(),
          wrapper: (child) => buildThemedChild(child, material, refraction),
          surfaceSize: const Size(640, 400),
        );
        await screenMatchesGolden(tester, 'inline_text_use_cases_$name');
      });
    }
  });
}
