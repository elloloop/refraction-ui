import 'dart:ui' show SemanticsRole;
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

  testWidgets('RefractionMasteryBar renders labels and clamps value', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionMasteryBar(
          value: 120.0,
          leadingLabel: 'LANG_FLUTTER',
          label: 'LEVEL_ADVANCED',
        ),
      ),
    );

    expect(find.text('LANG_FLUTTER'), findsOneWidget);
    expect(find.text('LEVEL_ADVANCED'), findsOneWidget);

    final fractionallySizedBoxFinder = find.byType(FractionallySizedBox);
    expect(fractionallySizedBoxFinder, findsOneWidget);

    final FractionallySizedBox box = tester.widget(fractionallySizedBoxFinder);
    expect(box.widthFactor, 1.0); // Clamped to 100%
  });

  Color fillOf(WidgetTester tester) =>
      (tester
                  .widget<DecoratedBox>(
                    find.descendant(
                      of: find.byType(FractionallySizedBox),
                      matching: find.byType(DecoratedBox),
                    ),
                  )
                  .decoration
              as BoxDecoration)
          .color!;

  testWidgets('a lone label sits at the end', (tester) async {
    await tester.pumpWidget(
      buildTestApp(const RefractionMasteryBar(value: 40, label: '40%')),
    );
    final bar = tester.getRect(find.byType(RefractionMasteryBar));
    expect(tester.getRect(find.text('40%')).right, bar.right);
  });

  testWidgets('long labels wrap', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const Center(
          child: SizedBox(
            width: 160,
            child: RefractionMasteryBar(
              value: 40,
              leadingLabel: 'Adding fractions with unlike denominators',
              label: '12 of 25 lessons',
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final bar = tester.getRect(find.byType(RefractionMasteryBar));
    expect(tester.getRect(find.text('12 of 25 lessons')).right, bar.right);
  });

  testWidgets('says its name and how far, once', (tester) async {
    final semantics = tester.ensureSemantics();
    Future<void> expectSaid(Widget bar, String label, String value) async {
      await tester.pumpWidget(buildTestApp(bar));
      final node = tester.semantics
          .simulatedAccessibilityTraversal()
          .singleWhere((node) => node.role == SemanticsRole.progressBar);
      expect(node.label, label);
      expect(node.value, value);
    }

    await expectSaid(
      const RefractionMasteryBar(
        value: 65,
        leadingLabel: 'Fractions',
        label: '65%',
      ),
      'Fractions',
      '65%',
    );
    await expectSaid(
      const RefractionMasteryBar(value: 60, label: 'Level 3'),
      'Mastery progress',
      '60%',
    );
    await expectSaid(
      const RefractionMasteryBar(
        value: 60,
        leadingLabel: 'Fr',
        semanticLabel: 'French',
      ),
      'French',
      '60%',
    );
    semantics.dispose();
  });

  testWidgets('a style corrects one size and the pace', (tester) async {
    for (final (size, height) in [
      (RefractionMasteryBarSize.sm, 6.0),
      (RefractionMasteryBarSize.md, 3.0),
      (RefractionMasteryBarSize.lg, 16.0),
    ]) {
      await tester.pumpWidget(
        buildTestApp(
          RefractionMasteryBar(
            value: 40,
            size: size,
            style: const RefractionMasteryBarStyle(
              sizes: {
                RefractionMasteryBarSize.md: RefractionMasteryBarStyle(
                  height: 3,
                ),
                RefractionMasteryBarSize.lg: RefractionMasteryBarStyle(
                  height: 16,
                ),
              },
              duration: Duration(seconds: 1),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(ClipRRect)).height, height);
    }
    expect(
      tester
          .widget<TweenAnimationBuilder<double>>(
            find.byType(TweenAnimationBuilder<double>),
          )
          .duration,
      const Duration(seconds: 1),
    );
  });

  testWidgets('a new value takes twice as long as a change of state', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(const RefractionMasteryBar(value: 40)),
    );
    expect(
      tester
          .widget<TweenAnimationBuilder<double>>(
            find.byType(TweenAnimationBuilder<double>),
          )
          .duration,
      const Duration(milliseconds: 300),
    );
  });

  testWidgets('style beats the theme, which beats the tokens', (tester) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    Widget app(RefractionMasteryBar bar, {bool withStyles = true}) =>
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.minimalLight().copyWith(
              componentStyles: withStyles
                  ? const [
                      RefractionMasteryBarStyle(
                        color: themed,
                        mutedColor: themed,
                        height: 20,
                        labelStyle: TextStyle(color: themed, fontSize: 15),
                      ),
                    ]
                  : const [],
            ),
            child: Scaffold(body: bar),
          ),
        );

    await tester.pumpWidget(
      app(const RefractionMasteryBar(value: 40), withStyles: false),
    );
    expect(fillOf(tester), RefractionThemeData.minimalLight().colors.primary);

    await tester.pumpWidget(app(const RefractionMasteryBar(value: 40)));
    expect(fillOf(tester), themed);

    await tester.pumpWidget(
      app(
        const RefractionMasteryBar(
          value: 40,
          label: '40%',
          style: RefractionMasteryBarStyle(
            color: own,
            labelStyle: TextStyle(color: own),
          ),
        ),
      ),
    );
    expect(fillOf(tester), own);
    expect(tester.getSize(find.byType(ClipRRect)).height, 20);
    final label = tester.widget<Text>(find.text('40%')).style!;
    expect(label.color, own);
    expect(label.fontSize, 15);
  });

  expectReadableInEveryTheme(
    'a bar of each size, plain and muted',
    () => Column(
      children: [
        for (final size in RefractionMasteryBarSize.values)
          for (final muted in const [false, true])
            RefractionMasteryBar(
              value: 60,
              leadingLabel: 'Fractions',
              label: '60%',
              size: size,
              muted: muted,
            ),
      ],
    ),
  );

  testWidgets('a long label at the end takes three fifths at most', (
    tester,
  ) async {
    const long = 'four of ten lessons are done and six are still to do today';
    await tester.pumpWidget(
      buildTestApp(
        const Center(
          child: SizedBox(
            width: 200,
            child: RefractionMasteryBar(
              value: 40,
              leadingLabel: 'Fractions and decimals of every sort',
              label: long,
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.text(long)).width, 120);

    await tester.pumpWidget(
      buildTestApp(
        const Center(
          child: SizedBox(
            width: 200,
            child: RefractionMasteryBar(
              value: 40,
              leadingLabel: 'Fractions and decimals of every sort',
              label: '4',
            ),
          ),
        ),
      ),
    );
    // A short one takes its own width, and the leading one the rest.
    expect(
      tester.getSize(find.textContaining('Fractions')).width,
      200 - tester.getSize(find.text('4')).width - 12,
    );
  });

  testWidgets('right to left the leading label is on the right', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const Directionality(
          textDirection: TextDirection.rtl,
          child: RefractionMasteryBar(
            value: 40,
            leadingLabel: 'Fractions',
            label: '40%',
          ),
        ),
      ),
    );
    final bar = tester.getRect(find.byType(RefractionMasteryBar));
    expect(tester.getRect(find.text('Fractions')).right, bar.right);
    expect(tester.getRect(find.text('40%')).left, bar.left);
  });

  testWidgets('large text in little room is shown without overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(3)),
          // The labels wrap as on the web, where the page scrolls to them.
          child: SingleChildScrollView(
            child: Center(
              child: SizedBox(
                width: 200,
                child: RefractionMasteryBar(
                  value: 40,
                  leadingLabel: 'Fractions and decimals',
                  label: '4 of 10 lessons',
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final bar = tester.getRect(find.byType(RefractionMasteryBar));
    for (final words in ['Fractions and decimals', '4 of 10 lessons']) {
      final rect = tester.getRect(find.text(words));
      expect(rect.left, greaterThanOrEqualTo(bar.left), reason: words);
      expect(rect.right, lessThanOrEqualTo(bar.right), reason: words);
    }
  });
}
