import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:refraction_ui/refraction_ui.dart';

import '../example/lib/use_cases/file_card_use_cases.dart';
import '../example/lib/use_cases/incoming_call_card_use_cases.dart';
import '../example/lib/use_cases/link_preview_use_cases.dart';
import '../example/lib/use_cases/voice_note_use_cases.dart';
import 'golden_test_helper.dart';

void main() {
  group('Calls Goldens', () {
    /// Each scenario on the theme's own background.
    Widget onBackground(WidgetBuilder builder) => Builder(
      builder: (context) => ColoredBox(
        color: context.refractionColors.background,
        // Reduced motion holds the pulse still.
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: Builder(builder: builder),
        ),
      ),
    );

    GoldenBuilder scenarios() => GoldenBuilder.column()
      ..addScenario('incoming call', onBackground(defaultIncomingCallCard))
      ..addScenario('voice note', onBackground(defaultVoiceNote))
      ..addScenario('voice note failed', onBackground(failedVoiceNote))
      ..addScenario('link preview', onBackground(defaultLinkPreview))
      ..addScenario('link preview compact', onBackground(compactLinkPreview))
      ..addScenario('file card', onBackground(defaultFileCard));

    for (final (name, material, refraction) in [
      ('light', ThemeData.light(), RefractionThemeData.light()),
      ('dark', ThemeData.dark(), RefractionThemeData.dark()),
    ]) {
      testGoldens('calls_use_cases_$name', tags: ['golden'], (tester) async {
        await loadAppFonts();
        await tester.pumpWidgetBuilder(
          scenarios().build(),
          wrapper: (child) => buildThemedChild(child, material, refraction),
          surfaceSize: const Size(480, 1150),
        );
        await screenMatchesGolden(tester, 'calls_use_cases_$name');
      });
    }
  });
}
