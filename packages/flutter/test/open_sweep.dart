import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'theme_sweep.dart';

/// Draws what [build] returns in every theme, lets [open] open it, and expects
/// all its text to be readable (WCAG AA) and nothing to overflow.
void expectReadableWhenOpen(
  String description,
  Widget Function() build,
  Future<void> Function(WidgetTester tester) open,
) {
  testWidgets('$description is readable in every theme', (tester) async {
    final handle = tester.ensureSemantics();
    tester.view.physicalSize = const Size(700, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final MapEntry(key: name, value: theme) in themeSweep.entries) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: theme,
            child: Scaffold(
              backgroundColor: theme.colors.background,
              body: Align(alignment: Alignment.topCenter, child: build()),
            ),
          ),
        ),
      );
      await open(tester);
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.takeException(), isNull, reason: name);
      final result = await textContrastGuideline.evaluate(tester);
      expect(result.passed, isTrue, reason: '$name: ${result.reason}');
    }
    handle.dispose();
  });
}
