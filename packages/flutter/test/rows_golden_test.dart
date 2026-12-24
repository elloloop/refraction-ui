import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:refraction_ui/refraction_ui.dart';

import '../example/lib/use_cases/icon_button_use_cases.dart';
import '../example/lib/use_cases/list_item_use_cases.dart';
import '../example/lib/use_cases/nav_item_use_cases.dart';
import 'golden_test_helper.dart';

void main() {
  group('Rows Goldens', () {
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
      ..addScenario('Icon buttons', onBackground(defaultIconButton))
      ..addScenario('Sidebar', onBackground(defaultNavItem))
      ..addScenario('Rail', onBackground(collapsedNavItem))
      ..addScenario('Conversations', onBackground(defaultListItem))
      ..addScenario('Choices', onBackground(choiceListItems));

    for (final (name, material, refraction) in [
      ('light', ThemeData.light(), RefractionThemeData.light()),
      ('dark', ThemeData.dark(), RefractionThemeData.dark()),
    ]) {
      testGoldens('rows_use_cases_$name', tags: ['golden'], (tester) async {
        await loadAppFonts();
        await tester.pumpWidgetBuilder(
          scenarios().build(),
          wrapper: (child) => buildThemedChild(child, material, refraction),
          surfaceSize: const Size(480, 960),
        );
        await screenMatchesGolden(tester, 'rows_use_cases_$name');
      });
    }
  });
}
