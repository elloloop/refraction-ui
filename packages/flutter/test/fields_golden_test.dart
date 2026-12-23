import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:refraction_ui/refraction_ui.dart';

import '../example/lib/use_cases/color_chip_use_cases.dart';
import '../example/lib/use_cases/field_use_cases.dart';
import '../example/lib/use_cases/markup_text_use_cases.dart';
import '../example/lib/use_cases/step_card_use_cases.dart';
import '../example/lib/use_cases/thread_summary_use_cases.dart';
import 'golden_test_helper.dart';

void main() {
  group('Fields and Messages Goldens', () {
    /// Each scenario on the theme's own background.
    Widget onBackground(WidgetBuilder builder) => Builder(
      builder: (context) => ColoredBox(
        color: context.refractionColors.background,
        // Reduced motion holds the live dot still.
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: Builder(builder: builder),
        ),
      ),
    );

    GoldenBuilder scenarios() => GoldenBuilder.column()
      ..addScenario('Fields', onBackground(defaultField))
      ..addScenario('Beside', onBackground(inlineField))
      ..addScenario('Copy', onBackground(defaultMarkupText))
      ..addScenario('Message', onBackground(messageMarkupText))
      ..addScenario('Steps', onBackground(defaultStepCard))
      ..addScenario('Step', onBackground(expandedStepCard))
      ..addScenario('Instructions', onBackground(defaultInstructionList))
      ..addScenario('Chips', onBackground(defaultColorChip))
      ..addScenario('Editable', onBackground(editableColorChip))
      ..addScenario('Thread', onBackground(defaultThreadSummary));

    for (final (name, material, refraction) in [
      ('light', ThemeData.light(), RefractionThemeData.light()),
      ('dark', ThemeData.dark(), RefractionThemeData.dark()),
    ]) {
      testGoldens('fields_use_cases_$name', tags: ['golden'], (tester) async {
        await loadAppFonts();
        await tester.pumpWidgetBuilder(
          scenarios().build(),
          wrapper: (child) => buildThemedChild(child, material, refraction),
          surfaceSize: const Size(500, 2240),
        );
        await screenMatchesGolden(tester, 'fields_use_cases_$name');
      });
    }
  });
}
