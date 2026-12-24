import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:refraction_ui/refraction_ui.dart';

import '../example/lib/use_cases/level_bars_use_cases.dart';
import '../example/lib/use_cases/live_dot_use_cases.dart';
import '../example/lib/use_cases/status_badge_use_cases.dart';
import 'golden_test_helper.dart';

void main() {
  group('Live dot, status badge and level bars Goldens', () {
    /// Reduced motion holds every halo still, so a picture is always the same.
    Widget still(WidgetBuilder builder) => Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: Builder(builder: builder),
      ),
    );

    GoldenBuilder scenarios() => GoldenBuilder.column()
      ..addScenario('Live dot', still(defaultLiveDot))
      ..addScenario('Status badge', still(defaultStatusBadge))
      ..addScenario('Level bars', still(defaultLevelBars));

    for (final (name, material, refraction) in [
      ('light', ThemeData.light(), RefractionThemeData.light()),
      ('dark', ThemeData.dark(), RefractionThemeData.dark()),
    ]) {
      testGoldens('live_status_use_cases_$name', tags: ['golden'], (
        tester,
      ) async {
        await loadAppFonts();
        await tester.pumpWidgetBuilder(
          scenarios().build(),
          wrapper: (child) => buildThemedChild(child, material, refraction),
          surfaceSize: const Size(520, 260),
        );
        await screenMatchesGolden(tester, 'live_status_use_cases_$name');
      });
    }
  });
}
