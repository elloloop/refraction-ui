import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'choice_helper.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  testWidgets('a turned-off scale says so for the group', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: const Scaffold(
            body: RefractionRatingScale(
              disabled: true,
              semanticLabel: 'Difficulty',
            ),
          ),
        ),
      ),
    );
    expect(
      tester
          .getSemantics(find.bySemanticsLabel('Difficulty'))
          .flagsCollection
          .isEnabled
          .toBoolOrNull(),
      isFalse,
    );
    semantics.dispose();
  });

  group('RefractionRatingScale Tests', () {
    testWidgets('Renders the correct number of points', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(body: RefractionRatingScale(count: 5)),
          ),
        ),
      );

      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('6'), findsNothing);
    });

    testWidgets('Tapping updates value and triggers callback', (
      WidgetTester tester,
    ) async {
      int? selectedVal;
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  return RefractionRatingScale(
                    value: selectedVal,
                    count: 5,
                    onValueChange: (val) {
                      setState(() {
                        selectedVal = val;
                      });
                    },
                  );
                },
              ),
            ),
          ),
        ),
      );

      // Tap the point '3'
      await tester.tap(find.text('3'));
      await tester.pumpAndSettle();

      expect(selectedVal, equals(3));
    });

    testWidgets('Renders min and max labels', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionRatingScale(
                count: 3,
                minLabel: Text('MinLabel'),
                maxLabel: Text('MaxLabel'),
              ),
            ),
          ),
        ),
      );

      expect(find.text('MinLabel'), findsOneWidget);
      expect(find.text('MaxLabel'), findsOneWidget);
    });

    testWidgets('Keyboard navigation moves selection', (
      WidgetTester tester,
    ) async {
      int? selectedVal = 1;
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  return RefractionRatingScale(
                    value: selectedVal,
                    count: 3,
                    onChanged: (val) {
                      setState(() {
                        selectedVal = val;
                      });
                    },
                  );
                },
              ),
            ),
          ),
        ),
      );

      // Focus the first item
      final focusNode = Focus.of(tester.element(find.text('1')));
      focusNode.requestFocus();
      await tester.pump();

      // Press ArrowRight to select '2'
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(selectedVal, equals(2));

      // Press End to select '3'
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pumpAndSettle();
      expect(selectedVal, equals(3));

      // Press ArrowLeft to select '2'
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(selectedVal, equals(2));

      // Press Home to select '1'
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pumpAndSettle();
      expect(selectedVal, equals(1));
    });

    const words = [
      RefractionRatingScalePoint(value: 1, label: 'Strongly disagree'),
      RefractionRatingScalePoint(value: 2, label: 'Neutral'),
      RefractionRatingScalePoint(value: 3, label: 'Strongly agree'),
    ];

    expectReadableInEveryTheme(
      'every rating scale size',
      () => Column(
        children: [
          for (final size in RefractionRatingScaleSize.values) ...[
            RefractionRatingScale(
              value: 3,
              size: size,
              minLabel: const Text('Poor'),
              maxLabel: const Text('Great'),
            ),
            RefractionRatingScale(value: 2, size: size, points: words),
          ],
        ],
      ),
    );

    testWidgets('is a group of radios, each with its name once', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themed(const RefractionRatingScale(semanticLabel: 'Stay', value: 2)),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Stay')).role,
        SemanticsRole.radioGroup,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('2')),
        isSemantics(
          label: '2',
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('the arrow up is towards the high end, and stops there', (
      tester,
    ) async {
      final chosen = <int>[];
      await tester.pumpWidget(
        themed(
          RefractionRatingScale(
            initialValue: 2,
            count: 3,
            onChanged: chosen.add,
          ),
        ),
      );
      await press(tester, LogicalKeyboardKey.tab);
      expect(ring(drawnBox(tester, find.text('2'))), isNotNull);
      await press(tester, LogicalKeyboardKey.arrowUp);
      await press(tester, LogicalKeyboardKey.arrowUp);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(chosen, [3, 2]);
    });

    testWidgets('a word is not cut off, and points go on in the next line', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(const RefractionRatingScale(points: words), width: 300),
      );
      expect(tester.takeException(), isNull);
      final long = tester.getRect(find.text('Strongly disagree'));
      expect(long.height, lessThan(40));
      expect(
        tester.getTopLeft(find.text('Strongly agree')).dy,
        greaterThan(long.bottom),
      );
    });

    testWidgets('offers nothing to choose when disabled', (tester) async {
      final chosen = <int>[];
      await tester.pumpWidget(
        themed(
          RefractionRatingScale(
            value: 1,
            disabled: true,
            onChanged: chosen.add,
          ),
        ),
      );
      await tester.tap(find.text('3'));
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(chosen, isEmpty);
    });

    testWidgets('follows a scale that grows and shrinks', (tester) async {
      for (final count in [5, 2, 7]) {
        await tester.pumpWidget(themed(RefractionRatingScale(count: count)));
        expect(drawnBoxes(tester), hasLength(count));
      }
    });

    testWidgets('has the name it is given, or that of its field', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themed(const RefractionRatingScale(semanticLabel: 'Your stay')),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Your stay')).role,
        SemanticsRole.radioGroup,
      );
      await tester.pumpWidget(
        themed(
          const RefractionField(
            label: 'How was your stay?',
            child: RefractionRatingScale(),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('How was your stay?')).role,
        SemanticsRole.radioGroup,
      );
      handle.dispose();
    });

    testWidgets('the old names still work', (tester) async {
      final chosen = <int>[];
      await tester.pumpWidget(
        themed(
          RefractionRatingScale(
            // ignore: deprecated_member_use_from_same_package
            defaultValue: 4,
            // ignore: deprecated_member_use_from_same_package
            onValueChange: chosen.add,
            // ignore: deprecated_member_use_from_same_package
            style: const RefractionRatingScaleStyle(gap: 20),
          ),
        ),
      );
      expect(
        look(drawnBox(tester, find.text('4'))).color,
        RefractionThemeData.minimalLight().colors.primary,
      );
      await tester.tap(find.text('2'));
      expect(chosen, [2]);
      Rect box(String of) => tester.getRect(
        find.ancestor(
          of: find.text(of),
          matching: find.byType(AnimatedContainer),
        ),
      );
      expect(box('2').left - box('1').right, 20);
    });

    testWidgets('a style can set one size, the gaps, the time and the fading', (
      tester,
    ) async {
      final data = RefractionThemeData.minimalLight().copyWith(
        componentStyles: const [
          RefractionRatingScaleStyle(
            itemGap: 10,
            labelGap: 30,
            duration: Duration(seconds: 1),
            disabledOpacity: 0.3,
            sizes: {
              RefractionRatingScaleSize.sm: RefractionRatingScaleStyle(
                size: 28,
              ),
            },
          ),
        ],
      );
      Finder box(int index) => find.byType(AnimatedContainer).at(index);
      for (final (size, side) in [
        (RefractionRatingScaleSize.sm, 28.0),
        (RefractionRatingScaleSize.md, 40.0),
      ]) {
        await tester.pumpWidget(
          themed(
            RefractionRatingScale(
              size: size,
              disabled: true,
              minLabel: const Text('Poor'),
            ),
            theme: data,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.getSize(box(0)), Size(side, side));
        expect(tester.getRect(box(1)).left - tester.getRect(box(0)).right, 10);
      }
      expect(
        tester.getRect(box(0)).left - tester.getRect(find.text('Poor')).right,
        30,
      );
      expect(drawnBoxes(tester).first.duration, const Duration(seconds: 1));
      expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.3);
    });

    testWidgets('a style beats the theme style, which beats the tokens', (
      tester,
    ) async {
      const own = Color(0xFF112233);
      const brand = Color(0xFF445566);
      final data = RefractionThemeData.light().copyWith(
        componentStyles: const [
          RefractionRatingScaleStyle(
            selectedBackground: brand,
            borderRadius: BorderRadius.zero,
            size: 48,
          ),
        ],
      );
      BoxDecoration selected() => look(drawnBox(tester, find.text('3')));

      await tester.pumpWidget(
        themed(const RefractionRatingScale(value: 3), theme: data),
      );
      expect(selected().color, brand);
      expect(selected().borderRadius, BorderRadius.zero);
      expect(
        tester.getSize(find.byType(AnimatedContainer).first),
        const Size(48, 48),
      );

      await tester.pumpWidget(
        themed(
          const RefractionRatingScale(
            value: 3,
            style: RefractionRatingScaleStyle(selectedBackground: own),
          ),
          theme: data,
        ),
      );
      expect(selected().color, own);
      expect(selected().borderRadius, BorderRadius.zero);

      await tester.pumpWidget(themed(const RefractionRatingScale(value: 3)));
      expect(
        selected().color,
        RefractionThemeData.minimalLight().colors.primary,
      );
    });

    testWidgets('has no name of its own', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themed(const RefractionRatingScale()));
      expect(find.bySemanticsLabel('Rating Scale'), findsNothing);
      handle.dispose();
    });

    testWidgets('numbers are tabular, and lines as high as on the web', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(const RefractionRatingScale(minLabel: Text('Low'))),
      );
      final point = tester.widget<Text>(find.text('1')).style!;
      expect(point.fontFeatures, const [FontFeature.tabularFigures()]);
      expect(point.height, 1.25);
      expect(tester.getSize(find.text('Low')).height, 18);
    });
  });
}
