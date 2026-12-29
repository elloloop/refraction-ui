import 'dart:math' as math;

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
          child: const RefractionMascot(animation: MascotAnimation.float),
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

  Future<MascotPainter> after(
    WidgetTester tester,
    int milliseconds,
    RefractionMascot mascot,
  ) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(buildTestApp(mascot));
    await tester.pump();
    await tester.pump(Duration(milliseconds: milliseconds));
    return painterOf(tester);
  }

  testWidgets('stands still unless it is told how to move', (tester) async {
    final painter = await after(tester, 700, const RefractionMascot());
    expect(painter.bobTranslationY, 0);
    expect(painter.sproutRotationAngle, 0);
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pump(const Duration(milliseconds: 3350));
    expect(painterOf(tester).isBlinking, isTrue);
  });

  testWidgets('floats and sways', (tester) async {
    const floating = RefractionMascot(animation: MascotAnimation.float);
    final up = await after(tester, 1500, floating);
    expect(up.bobTranslationY, closeTo(-8, 0.01));
    expect(up.sproutRotationAngle, closeTo(4 * math.pi / 180, 0.001));
    expect(up.squash, 0);
    final down = await after(tester, 3000, floating);
    expect(down.bobTranslationY, closeTo(0, 0.01));
    final alone = await after(
      tester,
      1500,
      const RefractionMascot(
        animation: MascotAnimation.float,
        animateBobbing: false,
      ),
    );
    expect(alone.bobTranslationY, 0);
    expect(alone.sproutRotationAngle, isNot(0));
  });

  testWidgets('jumps, pressed to the ground before and after', (tester) async {
    const jumping = RefractionMascot(animation: MascotAnimation.bounce);
    final ground = await after(tester, 0, jumping);
    expect(ground.bobTranslationY, 0);
    expect(ground.squash, 1);
    expect(
      find.descendant(
        of: find.byType(RefractionMascot),
        matching: find.byType(CustomPaint),
      ),
      paints..something(
        (method, args) =>
            method == #scale && args.first == 1.02 && args.last == 0.96,
      ),
    );
    final top = await after(tester, 600, jumping);
    expect(top.bobTranslationY, closeTo(-16, 0.01));
    expect(top.squash, closeTo(0, 0.001));
  });

  testWidgets('waves its arm in the mood for it', (tester) async {
    final waving = await after(
      tester,
      600,
      const RefractionMascot(mood: MascotMood.wave),
    );
    expect(waving.armRotationAngle, closeTo(-18 * math.pi / 180, 0.001));
    final still = await after(
      tester,
      600,
      const RefractionMascot(mood: MascotMood.wave, animate: false),
    );
    expect(still.armRotationAngle, 0);
  });

  testWidgets('its style sets the pace', (tester) async {
    const style = RefractionMascotStyle(
      bobDuration: Duration(milliseconds: 500),
      swayDuration: Duration(milliseconds: 1000),
      waveDuration: Duration(milliseconds: 1000),
    );
    final painter = await after(
      tester,
      500,
      const RefractionMascot(
        mood: MascotMood.wave,
        animation: MascotAnimation.float,
        style: style,
      ),
    );
    expect(painter.bobTranslationY, closeTo(-8, 0.01));
    expect(painter.sproutRotationAngle, closeTo(2 * math.pi / 180, 0.001));
    expect(painter.armRotationAngle, closeTo(-18 * math.pi / 180, 0.001));
    final jumping = await after(
      tester,
      200,
      const RefractionMascot(
        animation: MascotAnimation.bounce,
        style: RefractionMascotStyle(
          bounceDuration: Duration(milliseconds: 400),
        ),
      ),
    );
    expect(jumping.bobTranslationY, closeTo(-16, 0.01));
  });

  testWidgets('is as wide as its size says', (tester) async {
    Future<Size> sizeOf(
      RefractionMascot mascot, [
      RefractionMascotStyle? themed,
    ]) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.minimalLight().copyWith(
              componentStyles: [?themed],
            ),
            child: Scaffold(body: mascot),
          ),
        ),
      );
      return tester.getSize(find.byType(RefractionMascot));
    }

    Matcher drawing(double width) => isA<Size>()
        .having((size) => size.width, 'width', width)
        .having((size) => size.height, 'height', closeTo(width / 3.4 * 3, 0.1));

    expect(await sizeOf(const RefractionMascot()), drawing(144));
    for (final (name, width) in [
      (RefractionMascotSize.sm, 96.0),
      (RefractionMascotSize.md, 144.0),
      (RefractionMascotSize.lg, 192.0),
      (RefractionMascotSize.xl, 256.0),
    ]) {
      expect(await sizeOf(RefractionMascot(sizeName: name)), drawing(width));
    }
    expect(
      await sizeOf(
        const RefractionMascot(size: 50, sizeName: RefractionMascotSize.xl),
      ),
      const Size.square(50),
    );
    const themed = RefractionMascotStyle(
      width: 120,
      sizes: {RefractionMascotSize.lg: RefractionMascotStyle(width: 240)},
    );
    expect(await sizeOf(const RefractionMascot(), themed), drawing(120));
    expect(
      await sizeOf(
        const RefractionMascot(sizeName: RefractionMascotSize.lg),
        themed,
      ),
      drawing(240),
    );
    expect(
      await sizeOf(
        const RefractionMascot(
          sizeName: RefractionMascotSize.lg,
          style: RefractionMascotStyle(width: 80),
        ),
        themed,
      ),
      drawing(80),
    );
  });

  testWidgets('has the colors of its mood', (tester) async {
    for (final (mood, shell, cheek) in [
      (MascotMood.happy, 0xFF37CD64, 0xFFFFA057),
      (MascotMood.wave, 0xFFEC6A13, 0xFFF67E55),
      (MascotMood.think, 0xFF5B42D7, 0xFFED5EBE),
    ]) {
      await tester.pumpWidget(
        buildTestApp(RefractionMascot(mood: mood, animate: false)),
      );
      bool drawn(Symbol called, Symbol method, List<dynamic> args, int color) =>
          called == method && (args[1] as Paint).color.toARGB32() == color;
      expect(
        find.descendant(
          of: find.byType(RefractionMascot),
          matching: find.byType(CustomPaint),
        ),
        paints
          ..something((name, args) => drawn(name, #drawPath, args, shell))
          ..something((name, args) => drawn(name, #drawOval, args, cheek)),
        reason: '$mood',
      );
    }
  });

  test('lineColor and lineWidth are the old names of the border', () {
    const color = Color(0xFF112233);
    // ignore: deprecated_member_use_from_same_package
    const style = RefractionMascotStyle(lineColor: color, lineWidth: 5);
    expect(style.borderColor, color);
    expect(style.borderWidth, 5);
    // ignore: deprecated_member_use_from_same_package
    expect(style.lineColor, color);
    // ignore: deprecated_member_use_from_same_package
    expect(style.lineWidth, 5);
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
          (method, args) => drawn(method, args, const Color(0xFFBAEEC9)),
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

  testWidgets('is as wide as the middle named size when given none', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(const Center(child: RefractionMascot())),
    );
    expect(
      tester
          .getSize(
            find.descendant(
              of: find.byType(RefractionMascot),
              matching: find.byType(CustomPaint),
            ),
          )
          .width,
      RefractionMascotSize.md.width,
    );
    await tester.pumpWidget(const SizedBox());
  });
}
