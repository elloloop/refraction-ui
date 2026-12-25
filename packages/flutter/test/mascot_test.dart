import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets('RefractionMascot renders correctly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(const RefractionMascot(size: 200.0, mood: MascotMood.happy)),
    );

    // Verify CustomPaint is rendered inside RefractionMascot
    expect(
      find.descendant(
        of: find.byType(RefractionMascot),
        matching: find.byType(CustomPaint),
      ),
      findsOneWidget,
    );
  });

  testWidgets('RefractionMascot handles different moods', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(const RefractionMascot(size: 150.0, mood: MascotMood.think)),
    );

    final mascotFinder = find.descendant(
      of: find.byType(RefractionMascot),
      matching: find.byType(CustomPaint),
    );
    expect(mascotFinder, findsOneWidget);

    final CustomPaint customPaint = tester.widget(mascotFinder);
    final painter = customPaint.painter as MascotPainter;
    expect(painter.mood, MascotMood.think);
  });

  testWidgets('RefractionMascot handles waving mood', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(const RefractionMascot(size: 180.0, mood: MascotMood.wave)),
    );

    final mascotFinder = find.descendant(
      of: find.byType(RefractionMascot),
      matching: find.byType(CustomPaint),
    );
    expect(mascotFinder, findsOneWidget);

    final CustomPaint customPaint = tester.widget(mascotFinder);
    final painter = customPaint.painter as MascotPainter;
    expect(painter.mood, MascotMood.wave);
  });

  testWidgets('RefractionMascot stops animations when animate is false', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionMascot(
          size: 180.0,
          mood: MascotMood.happy,
          animate: false,
        ),
      ),
    );

    final mascotFinder = find.descendant(
      of: find.byType(RefractionMascot),
      matching: find.byType(CustomPaint),
    );
    expect(mascotFinder, findsOneWidget);

    // We pump frames to verify it doesn't trigger ongoing animation updates
    await tester.pump(const Duration(seconds: 1));

    final CustomPaint customPaint = tester.widget(mascotFinder);
    final painter = customPaint.painter as MascotPainter;
    expect(painter.bobTranslationY, 0.0);
    expect(painter.sproutRotationAngle, 0.0);
  });

  MascotPainter painterOf(WidgetTester tester) =>
      tester
              .widget<CustomPaint>(
                find.descendant(
                  of: find.byType(RefractionMascot),
                  matching: find.byType(CustomPaint),
                ),
              )
              .painter
          as MascotPainter;

  testWidgets('stands still for people who asked for less motion', (
    tester,
  ) async {
    Widget app({required bool still}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: still),
        child: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: const RefractionMascot(),
        ),
      ),
    );
    await tester.pumpWidget(app(still: true));
    await tester.pump(const Duration(milliseconds: 4050));
    expect(painterOf(tester).bobTranslationY, 0);
    expect(painterOf(tester).sproutRotationAngle, 0);
    expect(painterOf(tester).isBlinking, isFalse);
    expect(tester.hasRunningAnimations, isFalse);

    await tester.pumpWidget(app(still: false));
    await tester.pump(const Duration(milliseconds: 4000));
    await tester.pump(const Duration(milliseconds: 50));
    expect(painterOf(tester).bobTranslationY, isNot(0));
    expect(painterOf(tester).isBlinking, isTrue);
    await tester.pump(const Duration(milliseconds: 150));
    expect(painterOf(tester).isBlinking, isFalse);
  });

  testWidgets('says what it shows to a screen reader', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestApp(const RefractionMascot(mood: MascotMood.think)),
    );
    expect(find.bySemanticsLabel('Mascot, thinking'), findsOneWidget);
    await tester.pumpWidget(
      buildTestApp(const RefractionMascot(semanticLabel: 'Nothing to review')),
    );
    expect(find.bySemanticsLabel('Nothing to review'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('style beats theme style beats its own colors', (tester) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalDark().copyWith(
            componentStyles: const [
              RefractionMascotStyle(shellColor: themed, skinColor: themed),
            ],
          ),
          child: const RefractionMascot(
            animate: false,
            style: RefractionMascotStyle(shellColor: own),
          ),
        ),
      ),
    );
    final style = painterOf(tester).style;
    expect(style.shellColor, own);
    expect(style.skinColor, themed);
    expect(style.bellyColor, isNull);
    expect(
      style.shadowColor,
      RefractionColors.minimalDark.foreground.withValues(alpha: 0.12),
    );
    final paint = find.descendant(
      of: find.byType(RefractionMascot),
      matching: find.byType(CustomPaint),
    );
    bool drawn(Symbol method, List<dynamic> args, Color color) =>
        method == #drawPath &&
        (args[1] as Paint).color.toARGB32() == color.toARGB32();
    expect(
      paint,
      paints
        ..something((method, args) => drawn(method, args, own))
        ..something(
          (method, args) => drawn(method, args, const Color(0xFFBBF3CE)),
        ),
    );
  });

  expectReadableInEveryTheme(
    'mascot',
    () => Wrap(
      children: [
        for (final mood in MascotMood.values) RefractionMascot(mood: mood),
        const RefractionMascot(size: 24),
      ],
    ),
  );
}
