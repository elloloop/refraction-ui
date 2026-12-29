import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: Center(child: child)),
      ),
    );
  }

  group('RefractionPresenceIndicator - Basic Rendering', () {
    for (final status in RefractionPresenceStatus.values) {
      testWidgets('renders dot for status $status without label by default', (
        tester,
      ) async {
        await tester.pumpWidget(
          buildTestApp(RefractionPresenceIndicator(status: status)),
        );

        // Find the dot Container
        final containerFinder = find.descendant(
          of: find.byType(RefractionPresenceIndicator),
          matching: find.byType(Container),
        );
        expect(containerFinder, findsOneWidget);

        // Ensure text is not rendered
        expect(
          find.descendant(
            of: find.byType(RefractionPresenceIndicator),
            matching: find.byType(Text),
          ),
          findsNothing,
        );

        // Check the default color
        final container = tester.widget<Container>(containerFinder);
        final decoration = container.decoration as BoxDecoration;
        expect(
          decoration.color,
          RefractionPresenceIndicator.colorFor(
            RefractionThemeData.minimalLight().colors,
            status,
          ),
        );
        expect(decoration.shape, BoxShape.circle);
      });

      testWidgets(
        'renders dot and text for status $status when showLabel is true',
        (tester) async {
          await tester.pumpWidget(
            buildTestApp(
              RefractionPresenceIndicator(status: status, showLabel: true),
            ),
          );

          final expectedText =
              RefractionPresenceIndicator.defaultLabels[status]!;
          expect(find.text(expectedText), findsOneWidget);

          final containerFinder = find.descendant(
            of: find.byType(RefractionPresenceIndicator),
            matching: find.byType(Container),
          );
          expect(containerFinder, findsOneWidget);
        },
      );

      testWidgets('Semantics has correct label for status $status', (
        tester,
      ) async {
        await tester.pumpWidget(
          buildTestApp(RefractionPresenceIndicator(status: status)),
        );

        final semanticsFinder = find.descendant(
          of: find.byType(RefractionPresenceIndicator),
          matching: find.byType(Semantics),
        );
        expect(semanticsFinder, findsOneWidget);

        final semantics = tester.widget<Semantics>(semanticsFinder);
        expect(
          semantics.properties.label,
          RefractionPresenceIndicator.defaultLabels[status],
        );
      });
    }
  });

  group('RefractionPresenceIndicator - Sizes', () {
    final sizeCases = [
      {'size': RefractionPresenceSize.sm, 'expected': 8.0},
      {'size': RefractionPresenceSize.md, 'expected': 10.0},
      {'size': RefractionPresenceSize.lg, 'expected': 12.0},
    ];

    for (final testCase in sizeCases) {
      final sizeEnum = testCase['size'] as RefractionPresenceSize;
      final expectedDim = testCase['expected'] as double;

      for (final status in RefractionPresenceStatus.values) {
        testWidgets(
          'renders correct dimensions for size $sizeEnum and status $status',
          (tester) async {
            await tester.pumpWidget(
              buildTestApp(
                RefractionPresenceIndicator(status: status, size: sizeEnum),
              ),
            );

            final containerFinder = find.descendant(
              of: find.byType(RefractionPresenceIndicator),
              matching: find.byType(Container),
            );
            final container = tester.widget<Container>(containerFinder);

            // Use a tolerance or exact match
            expect(container.constraints?.minWidth, expectedDim);
            expect(container.constraints?.minHeight, expectedDim);
            expect(container.constraints?.maxWidth, expectedDim);
            expect(container.constraints?.maxHeight, expectedDim);
          },
        );
      }
    }
  });

  group('RefractionPresenceIndicator - Custom Overrides', () {
    for (final status in RefractionPresenceStatus.values) {
      testWidgets('respects custom color for status $status', (tester) async {
        const customColor = Colors.purple;
        await tester.pumpWidget(
          buildTestApp(
            RefractionPresenceIndicator(
              status: status,
              customColor: customColor,
            ),
          ),
        );

        final containerFinder = find.descendant(
          of: find.byType(RefractionPresenceIndicator),
          matching: find.byType(Container),
        );
        final container = tester.widget<Container>(containerFinder);
        final decoration = container.decoration as BoxDecoration;

        expect(decoration.color, customColor);
      });

      testWidgets('respects custom label for status $status', (tester) async {
        const customLabel = 'On Vacation';
        await tester.pumpWidget(
          buildTestApp(
            RefractionPresenceIndicator(
              status: status,
              showLabel: true,
              label: customLabel,
            ),
          ),
        );

        expect(find.text(customLabel), findsOneWidget);
        // Default label should not be found unless it coincidentally matches
        if (customLabel != RefractionPresenceIndicator.defaultLabels[status]) {
          expect(
            find.text(RefractionPresenceIndicator.defaultLabels[status]!),
            findsNothing,
          );
        }
      });

      testWidgets('Semantics uses custom label for status $status', (
        tester,
      ) async {
        const customLabel = 'Sleeping';
        await tester.pumpWidget(
          buildTestApp(
            RefractionPresenceIndicator(status: status, label: customLabel),
          ),
        );

        final semanticsFinder = find.descendant(
          of: find.byType(RefractionPresenceIndicator),
          matching: find.byType(Semantics),
        );
        final semantics = tester.widget<Semantics>(semanticsFinder);
        expect(semantics.properties.label, customLabel);
      });
    }
  });

  group('RefractionPresenceIndicator - Label Styling', () {
    for (final status in RefractionPresenceStatus.values) {
      testWidgets(
        'label text style uses theme mutedForeground and size 14 for status $status',
        (tester) async {
          await tester.pumpWidget(
            buildTestApp(
              RefractionPresenceIndicator(status: status, showLabel: true),
            ),
          );

          final textFinder = find.descendant(
            of: find.byType(RefractionPresenceIndicator),
            matching: find.byType(Text),
          );
          final text = tester.widget<Text>(textFinder);

          // default minimalLight mutedForeground is used
          expect(
            text.style?.color,
            RefractionThemeData.minimalLight().colors.mutedForeground,
          );
          expect(text.style?.fontSize, 14.0);
        },
      );
    }
  });

  group('RefractionPresenceIndicator - Layout Validation', () {
    testWidgets('Uses Row when showLabel is true', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionPresenceIndicator(
            status: RefractionPresenceStatus.online,
            showLabel: true,
          ),
        ),
      );

      expect(
        find.descendant(
          of: find.byType(RefractionPresenceIndicator),
          matching: find.byType(Row),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Row uses minAxisSize min', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionPresenceIndicator(
            status: RefractionPresenceStatus.online,
            showLabel: true,
          ),
        ),
      );

      final row = tester.widget<Row>(
        find.descendant(
          of: find.byType(RefractionPresenceIndicator),
          matching: find.byType(Row),
        ),
      );
      expect(row.mainAxisSize, MainAxisSize.min);
    });

    testWidgets('Contains gap widget of 6.0 width between dot and text', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionPresenceIndicator(
            status: RefractionPresenceStatus.online,
            showLabel: true,
          ),
        ),
      );

      final sizedBoxFinder = find.descendant(
        of: find.byType(RefractionPresenceIndicator),
        matching: find.byType(SizedBox),
      );
      bool hasGap = false;
      for (final element in sizedBoxFinder.evaluate()) {
        final box = element.widget as SizedBox;
        if (box.width == 6.0) {
          hasGap = true;
          break;
        }
      }
      expect(hasGap, isTrue);
    });
  });

  expectReadableInEveryTheme(
    'every presence',
    () => Column(
      children: [
        for (final status in RefractionPresenceStatus.values)
          for (final size in RefractionPresenceSize.values)
            RefractionPresenceIndicator(
              status: status,
              size: size,
              showLabel: true,
            ),
      ],
    ),
  );

  testWidgets('a visible label is read out once', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestApp(
        const RefractionPresenceIndicator(
          status: RefractionPresenceStatus.away,
          showLabel: true,
        ),
      ),
    );
    expect(find.bySemanticsLabel('Away'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a brand can make the dot square', (tester) async {
    await tester.pumpWidget(
      themed(
        const RefractionPresenceIndicator(
          status: RefractionPresenceStatus.online,
          showLabel: true,
          style: RefractionPresenceIndicatorStyle(
            dotBorderRadius: BorderRadius.zero,
          ),
        ),
      ),
    );
    final dot =
        tester
                .widget<Container>(
                  find.descendant(
                    of: find.byType(RefractionPresenceIndicator),
                    matching: find.byType(Container),
                  ),
                )
                .decoration!
            as BoxDecoration;
    expect(dot.shape, BoxShape.rectangle);
    expect(dot.borderRadius, BorderRadius.zero);
  });

  testWidgets('a line of its label is 20 high', (tester) async {
    await tester.pumpWidget(
      themed(
        const RefractionPresenceIndicator(
          status: RefractionPresenceStatus.online,
          showLabel: true,
        ),
      ),
    );
    expect(tester.getSize(find.text('Online')).height, 20);
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final theme = RefractionThemeData.minimalLight().copyWith(
      componentStyles: const [
        RefractionPresenceIndicatorStyle(
          dotColors: {RefractionPresenceStatus.online: brand},
          dotSizes: {RefractionPresenceSize.md: 15},
        ),
      ],
    );
    final dot = find.descendant(
      of: find.byType(RefractionPresenceIndicator),
      matching: find.byType(Container),
    );
    Color? color() =>
        (tester.widget<Container>(dot).decoration! as BoxDecoration).color;

    await tester.pumpWidget(
      themed(
        const RefractionPresenceIndicator(
          status: RefractionPresenceStatus.online,
        ),
        theme: theme,
      ),
    );
    expect(color(), brand);
    expect(tester.getSize(dot), const Size(15, 15));

    await tester.pumpWidget(
      themed(
        const RefractionPresenceIndicator(
          status: RefractionPresenceStatus.online,
          style: RefractionPresenceIndicatorStyle(
            dotColors: {RefractionPresenceStatus.online: own},
          ),
        ),
        theme: theme,
      ),
    );
    expect(color(), own);
    expect(tester.getSize(dot), const Size(15, 15));

    await tester.pumpWidget(
      themed(
        const RefractionPresenceIndicator(
          status: RefractionPresenceStatus.online,
          customColor: Colors.teal,
        ),
        theme: theme,
      ),
    );
    expect(color(), Colors.teal);
  });

  testWidgets('is a status with a node of its own', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestApp(
        const RefractionPresenceIndicator(
          status: RefractionPresenceStatus.online,
          label: 'Ada is here',
        ),
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Ada is here')).role,
      SemanticsRole.status,
    );
    handle.dispose();
  });

  testWidgets('a long label wraps in a narrow place at large text', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: const Scaffold(
            body: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(2)),
              child: SizedBox(
                width: 160,
                child: RefractionPresenceIndicator(
                  status: RefractionPresenceStatus.online,
                  showLabel: true,
                  label: 'Available until the end of the afternoon',
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      find.text('Available until the end of the afternoon'),
      findsOneWidget,
    );
  });
}
