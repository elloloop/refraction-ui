import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:refraction_ui/refraction_ui.dart';

import '../example/lib/use_cases/adaptive_tab_nav_use_cases.dart';
import '../example/lib/use_cases/collapsible_rail_use_cases.dart';
import '../example/lib/use_cases/gif_picker_use_cases.dart';
import '../example/lib/use_cases/jump_to_latest_use_cases.dart';
import '../example/lib/use_cases/pinned_bar_use_cases.dart';
import '../example/lib/use_cases/reaction_tray_use_cases.dart';
import 'golden_test_helper.dart';

void main() {
  group('Conversation and Navigation Goldens', () {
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
      ..addScenario('Jump', onBackground(defaultJumpToLatest))
      ..addScenario('Pinned', onBackground(defaultPinnedBar))
      ..addScenario('Pinned narrow', onBackground(narrowPinnedBar))
      ..addScenario('Pinned small', onBackground(collapsedPinnedBar))
      ..addScenario('Tray', onBackground(defaultReactionTray))
      ..addScenario('Tray open', onBackground(expandedReactionTray))
      ..addScenario('Tabs', onBackground(wideAdaptiveTabNav))
      ..addScenario('Tabs docked', onBackground(dockedAdaptiveTabNav))
      ..addScenario('Rail', onBackground(defaultCollapsibleRail))
      ..addScenario('Rail small', onBackground(collapsedCollapsibleRail))
      ..addScenario('Rail narrow', onBackground(overlayCollapsibleRail))
      ..addScenario('GIFs', onBackground(defaultGifPicker))
      ..addScenario('GIFs loading', onBackground(loadingGifPicker))
      ..addScenario('GIFs error', onBackground(failedGifPicker));

    for (final (name, material, refraction) in [
      ('light', ThemeData.light(), RefractionThemeData.light()),
      ('dark', ThemeData.dark(), RefractionThemeData.dark()),
    ]) {
      testGoldens('conversation_use_cases_$name', tags: ['golden'], (
        tester,
      ) async {
        await loadAppFonts();
        await tester.pumpWidgetBuilder(
          scenarios().build(),
          wrapper: (child) => buildThemedChild(child, material, refraction),
          surfaceSize: const Size(720, 2940),
        );
        await screenMatchesGolden(tester, 'conversation_use_cases_$name');
      });
    }
  });
}
