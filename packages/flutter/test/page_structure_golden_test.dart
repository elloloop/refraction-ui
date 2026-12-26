import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:refraction_ui/refraction_ui.dart';

import '../example/lib/use_cases/action_list_use_cases.dart';
import '../example/lib/use_cases/media_frame_use_cases.dart';
import '../example/lib/use_cases/page_header_use_cases.dart';
import '../example/lib/use_cases/pane_header_use_cases.dart';
import 'golden_test_helper.dart';

void main() {
  group('Page structure Goldens', () {
    /// Each scenario on the theme's own background.
    Widget onBackground(WidgetBuilder builder) => Builder(
      builder: (context) => ColoredBox(
        color: context.refractionColors.background,
        child: builder(context),
      ),
    );

    GoldenBuilder scenarios() => GoldenBuilder.column()
      ..addScenario('Media frame', onBackground(defaultMediaFrame))
      ..addScenario('Action list', onBackground(defaultActionList))
      ..addScenario('Compact action list', onBackground(compactActionList))
      ..addScenario('Page header', onBackground(defaultPageHeader))
      ..addScenario('Narrow page header', onBackground(narrowPageHeader))
      ..addScenario('Pane header', onBackground(defaultPaneHeader));

    for (final (name, material, refraction) in [
      ('light', ThemeData.light(), RefractionThemeData.light()),
      ('dark', ThemeData.dark(), RefractionThemeData.dark()),
    ]) {
      testGoldens('page_structure_use_cases_$name', tags: ['golden'], (
        tester,
      ) async {
        await loadAppFonts();
        await tester.pumpWidgetBuilder(
          scenarios().build(),
          wrapper: (child) => buildThemedChild(child, material, refraction),
          surfaceSize: const Size(640, 1080),
        );
        await screenMatchesGolden(tester, 'page_structure_use_cases_$name');
      });
    }
  });
}
