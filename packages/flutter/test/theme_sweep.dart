import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// Every built-in theme, light and dark.
final themeSweep = <String, RefractionThemeData>{
  'minimalLight': RefractionThemeData.minimalLight(),
  'minimalDark': RefractionThemeData.minimalDark(),
  'fintechLight': RefractionThemeData.fintechLight(),
  'fintechDark': RefractionThemeData.fintechDark(),
  'wellnessLight': RefractionThemeData.wellnessLight(),
  'wellnessDark': RefractionThemeData.wellnessDark(),
  'creativeLight': RefractionThemeData.creativeLight(),
  'creativeDark': RefractionThemeData.creativeDark(),
  'productivityLight': RefractionThemeData.productivityLight(),
  'productivityDark': RefractionThemeData.productivityDark(),
  'refractionLight': RefractionThemeData.refractionLight(),
  'refractionDark': RefractionThemeData.refractionDark(),
  'luxeLight': RefractionThemeData.luxeLight(),
  'luxeDark': RefractionThemeData.luxeDark(),
  'warmLight': RefractionThemeData.warmLight(),
  'warmDark': RefractionThemeData.warmDark(),
  'signalLight': RefractionThemeData.signalLight(),
  'signalDark': RefractionThemeData.signalDark(),
  'pulseLight': RefractionThemeData.pulseLight(),
  'pulseDark': RefractionThemeData.pulseDark(),
  'monoLight': RefractionThemeData.monoLight(),
  'monoDark': RefractionThemeData.monoDark(),
};

/// Draws what [build] returns in every theme and expects its text to be
/// readable (WCAG AA) and nothing to overflow.
///
/// Give it every variant and state at once; keep disabled ones out, which the
/// guideline does not hold for.
void expectReadableInEveryTheme(
  String description,
  Widget Function() build, {
  Size size = const Size(900, 700),
}) {
  testWidgets('$description is readable in every theme', (tester) async {
    final handle = tester.ensureSemantics();
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final MapEntry(key: name, value: data) in themeSweep.entries) {
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(name),
          home: MediaQuery(
            data: MediaQueryData(size: size, disableAnimations: true),
            child: RefractionTheme(
              data: data,
              child: Scaffold(
                backgroundColor: data.colors.background,
                body: DefaultTextStyle(
                  style: data.textStyle,
                  child: SingleChildScrollView(child: build()),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.takeException(), isNull, reason: name);
      final result = await textContrastGuideline.evaluate(tester);
      expect(result.passed, isTrue, reason: '$name: ${result.reason}');
    }
    handle.dispose();
  });
}
