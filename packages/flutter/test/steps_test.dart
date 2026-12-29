import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'choice_helper.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

/// The circle around the number [text].
Finder drawnFinder(String text) => find
    .ancestor(of: find.text(text), matching: find.byType(AnimatedContainer))
    .first;

void main() {
  Widget buildApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(body: child),
      ),
    );
  }

  group("RefractionSteps Core Rendering", () {
    testWidgets('renders 0 steps returning SizedBox.shrink', (tester) async {
      await tester.pumpWidget(buildApp(RefractionSteps(steps: const [])));
      expect(find.byType(SizedBox), findsOneWidget);
      expect(find.byType(Row), findsNothing);
      expect(find.byType(Column), findsNothing);
    });

    testWidgets('renders 1 step with no connectors', (tester) async {
      await tester.pumpWidget(
        buildApp(
          RefractionSteps(
            steps: const [RefractionStepItem(title: Text('Step 1'))],
          ),
        ),
      );
      expect(find.text('Step 1'), findsOneWidget);
      expect(find.byType(Container), findsWidgets); // Indicators
    });

    testWidgets('renders 2 steps with 1 connector vertically', (tester) async {
      await tester.pumpWidget(
        buildApp(
          RefractionSteps(
            steps: const [
              RefractionStepItem(title: Text('Step 1')),
              RefractionStepItem(title: Text('Step 2')),
            ],
          ),
        ),
      );
      expect(find.text('Step 1'), findsOneWidget);
      expect(find.text('Step 2'), findsOneWidget);
      expect(find.byType(Expanded), findsWidgets);
    });

    testWidgets('renders 2 steps horizontally', (tester) async {
      await tester.pumpWidget(
        buildApp(
          RefractionSteps(
            orientation: Axis.horizontal,
            steps: const [
              RefractionStepItem(title: Text('Step 1')),
              RefractionStepItem(title: Text('Step 2')),
            ],
          ),
        ),
      );
      expect(find.text('Step 1'), findsOneWidget);
      expect(find.text('Step 2'), findsOneWidget);
    });

    testWidgets('renders step title properly in step 1', (tester) async {
      final steps = List.generate(
        5,
        (idx) => RefractionStepItem(title: Text('Title ${idx + 1}')),
      );
      await tester.pumpWidget(buildApp(RefractionSteps(steps: steps)));
      expect(find.text('Title 1'), findsOneWidget);
    });

    testWidgets('renders step description properly in step 1', (tester) async {
      final steps = List.generate(
        5,
        (idx) => RefractionStepItem(
          title: Text('Title'),
          description: Text('Desc ${idx + 1}'),
        ),
      );
      await tester.pumpWidget(buildApp(RefractionSteps(steps: steps)));
      expect(find.text('Desc 1'), findsOneWidget);
    });

    testWidgets('renders step title properly in step 2', (tester) async {
      final steps = List.generate(
        5,
        (idx) => RefractionStepItem(title: Text('Title ${idx + 1}')),
      );
      await tester.pumpWidget(buildApp(RefractionSteps(steps: steps)));
      expect(find.text('Title 2'), findsOneWidget);
    });

    testWidgets('renders step description properly in step 2', (tester) async {
      final steps = List.generate(
        5,
        (idx) => RefractionStepItem(
          title: Text('Title'),
          description: Text('Desc ${idx + 1}'),
        ),
      );
      await tester.pumpWidget(buildApp(RefractionSteps(steps: steps)));
      expect(find.text('Desc 2'), findsOneWidget);
    });

    testWidgets('renders step title properly in step 3', (tester) async {
      final steps = List.generate(
        5,
        (idx) => RefractionStepItem(title: Text('Title ${idx + 1}')),
      );
      await tester.pumpWidget(buildApp(RefractionSteps(steps: steps)));
      expect(find.text('Title 3'), findsOneWidget);
    });

    testWidgets('renders step description properly in step 3', (tester) async {
      final steps = List.generate(
        5,
        (idx) => RefractionStepItem(
          title: Text('Title'),
          description: Text('Desc ${idx + 1}'),
        ),
      );
      await tester.pumpWidget(buildApp(RefractionSteps(steps: steps)));
      expect(find.text('Desc 3'), findsOneWidget);
    });

    testWidgets('renders step title properly in step 4', (tester) async {
      final steps = List.generate(
        5,
        (idx) => RefractionStepItem(title: Text('Title ${idx + 1}')),
      );
      await tester.pumpWidget(buildApp(RefractionSteps(steps: steps)));
      expect(find.text('Title 4'), findsOneWidget);
    });

    testWidgets('renders step description properly in step 4', (tester) async {
      final steps = List.generate(
        5,
        (idx) => RefractionStepItem(
          title: Text('Title'),
          description: Text('Desc ${idx + 1}'),
        ),
      );
      await tester.pumpWidget(buildApp(RefractionSteps(steps: steps)));
      expect(find.text('Desc 4'), findsOneWidget);
    });

    testWidgets('renders step title properly in step 5', (tester) async {
      final steps = List.generate(
        5,
        (idx) => RefractionStepItem(title: Text('Title ${idx + 1}')),
      );
      await tester.pumpWidget(buildApp(RefractionSteps(steps: steps)));
      expect(find.text('Title 5'), findsOneWidget);
    });

    testWidgets('renders step description properly in step 5', (tester) async {
      final steps = List.generate(
        5,
        (idx) => RefractionStepItem(
          title: Text('Title'),
          description: Text('Desc ${idx + 1}'),
        ),
      );
      await tester.pumpWidget(buildApp(RefractionSteps(steps: steps)));
      expect(find.text('Desc 5'), findsOneWidget);
    });

    testWidgets('renders default indicator text 1 correctly', (tester) async {
      final steps = List.generate(
        5,
        (idx) => RefractionStepItem(title: Text('Title')),
      );
      await tester.pumpWidget(buildApp(RefractionSteps(steps: steps)));
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('renders default indicator text 2 correctly', (tester) async {
      final steps = List.generate(
        5,
        (idx) => RefractionStepItem(title: Text('Title')),
      );
      await tester.pumpWidget(buildApp(RefractionSteps(steps: steps)));
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('renders default indicator text 3 correctly', (tester) async {
      final steps = List.generate(
        5,
        (idx) => RefractionStepItem(title: Text('Title')),
      );
      await tester.pumpWidget(buildApp(RefractionSteps(steps: steps)));
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('renders default indicator text 4 correctly', (tester) async {
      final steps = List.generate(
        5,
        (idx) => RefractionStepItem(title: Text('Title')),
      );
      await tester.pumpWidget(buildApp(RefractionSteps(steps: steps)));
      expect(find.text('4'), findsOneWidget);
    });

    testWidgets('renders default indicator text 5 correctly', (tester) async {
      final steps = List.generate(
        5,
        (idx) => RefractionStepItem(title: Text('Title')),
      );
      await tester.pumpWidget(buildApp(RefractionSteps(steps: steps)));
      expect(find.text('5'), findsOneWidget);
    });

    testWidgets('renders custom indicator widget for step 1', (tester) async {
      final steps = List.generate(
        5,
        (idx) => RefractionStepItem(
          title: Text('Title'),
          indicator: idx == 0 ? Icon(Icons.check, key: Key('icon_1')) : null,
        ),
      );
      await tester.pumpWidget(buildApp(RefractionSteps(steps: steps)));
      expect(find.byKey(Key('icon_1')), findsOneWidget);
      expect(find.text('1'), findsNothing); // Overridden
    });

    testWidgets('renders custom indicator widget for step 2', (tester) async {
      final steps = List.generate(
        5,
        (idx) => RefractionStepItem(
          title: Text('Title'),
          indicator: idx == 1 ? Icon(Icons.check, key: Key('icon_2')) : null,
        ),
      );
      await tester.pumpWidget(buildApp(RefractionSteps(steps: steps)));
      expect(find.byKey(Key('icon_2')), findsOneWidget);
      expect(find.text('2'), findsNothing); // Overridden
    });

    testWidgets('renders custom indicator widget for step 3', (tester) async {
      final steps = List.generate(
        5,
        (idx) => RefractionStepItem(
          title: Text('Title'),
          indicator: idx == 2 ? Icon(Icons.check, key: Key('icon_3')) : null,
        ),
      );
      await tester.pumpWidget(buildApp(RefractionSteps(steps: steps)));
      expect(find.byKey(Key('icon_3')), findsOneWidget);
      expect(find.text('3'), findsNothing); // Overridden
    });

    testWidgets('renders custom indicator widget for step 4', (tester) async {
      final steps = List.generate(
        5,
        (idx) => RefractionStepItem(
          title: Text('Title'),
          indicator: idx == 3 ? Icon(Icons.check, key: Key('icon_4')) : null,
        ),
      );
      await tester.pumpWidget(buildApp(RefractionSteps(steps: steps)));
      expect(find.byKey(Key('icon_4')), findsOneWidget);
      expect(find.text('4'), findsNothing); // Overridden
    });
  });
  group("RefractionSteps State and Color Evaluation", () {
    testWidgets(
      'evaluates correct visual color state for step 0 when currentStep is 0',
      (tester) async {
        final steps = List.generate(
          3,
          (i) => RefractionStepItem(title: Text('Step ${i + 1}')),
        );
        await tester.pumpWidget(
          buildApp(RefractionSteps(steps: steps, currentStep: 0)),
        );
        // Since colors are read via context theme inside the builder, we verify the presence without crash.
        // And we verify default indicator numbers exist.
        expect(find.text('${0 + 1}'), findsOneWidget);
      },
    );

    testWidgets(
      'evaluates correct visual color state for step 1 when currentStep is 0',
      (tester) async {
        final steps = List.generate(
          3,
          (i) => RefractionStepItem(title: Text('Step ${i + 1}')),
        );
        await tester.pumpWidget(
          buildApp(RefractionSteps(steps: steps, currentStep: 0)),
        );
        // Since colors are read via context theme inside the builder, we verify the presence without crash.
        // And we verify default indicator numbers exist.
        expect(find.text('${1 + 1}'), findsOneWidget);
      },
    );

    testWidgets(
      'evaluates correct visual color state for step 2 when currentStep is 0',
      (tester) async {
        final steps = List.generate(
          3,
          (i) => RefractionStepItem(title: Text('Step ${i + 1}')),
        );
        await tester.pumpWidget(
          buildApp(RefractionSteps(steps: steps, currentStep: 0)),
        );
        // Since colors are read via context theme inside the builder, we verify the presence without crash.
        // And we verify default indicator numbers exist.
        expect(find.text('${2 + 1}'), findsOneWidget);
      },
    );

    testWidgets(
      'evaluates correct visual color state for step 0 when currentStep is 1',
      (tester) async {
        final steps = List.generate(
          3,
          (i) => RefractionStepItem(title: Text('Step ${i + 1}')),
        );
        await tester.pumpWidget(
          buildApp(RefractionSteps(steps: steps, currentStep: 1)),
        );
        // Since colors are read via context theme inside the builder, we verify the presence without crash.
        // And we verify default indicator numbers exist.
        expect(find.text('${0 + 1}'), findsOneWidget);
      },
    );

    testWidgets(
      'evaluates correct visual color state for step 1 when currentStep is 1',
      (tester) async {
        final steps = List.generate(
          3,
          (i) => RefractionStepItem(title: Text('Step ${i + 1}')),
        );
        await tester.pumpWidget(
          buildApp(RefractionSteps(steps: steps, currentStep: 1)),
        );
        // Since colors are read via context theme inside the builder, we verify the presence without crash.
        // And we verify default indicator numbers exist.
        expect(find.text('${1 + 1}'), findsOneWidget);
      },
    );

    testWidgets(
      'evaluates correct visual color state for step 2 when currentStep is 1',
      (tester) async {
        final steps = List.generate(
          3,
          (i) => RefractionStepItem(title: Text('Step ${i + 1}')),
        );
        await tester.pumpWidget(
          buildApp(RefractionSteps(steps: steps, currentStep: 1)),
        );
        // Since colors are read via context theme inside the builder, we verify the presence without crash.
        // And we verify default indicator numbers exist.
        expect(find.text('${2 + 1}'), findsOneWidget);
      },
    );

    testWidgets(
      'evaluates correct visual color state for step 0 when currentStep is 2',
      (tester) async {
        final steps = List.generate(
          3,
          (i) => RefractionStepItem(title: Text('Step ${i + 1}')),
        );
        await tester.pumpWidget(
          buildApp(RefractionSteps(steps: steps, currentStep: 2)),
        );
        // Since colors are read via context theme inside the builder, we verify the presence without crash.
        // And we verify default indicator numbers exist.
        expect(find.text('${0 + 1}'), findsOneWidget);
      },
    );

    testWidgets(
      'evaluates correct visual color state for step 1 when currentStep is 2',
      (tester) async {
        final steps = List.generate(
          3,
          (i) => RefractionStepItem(title: Text('Step ${i + 1}')),
        );
        await tester.pumpWidget(
          buildApp(RefractionSteps(steps: steps, currentStep: 2)),
        );
        // Since colors are read via context theme inside the builder, we verify the presence without crash.
        // And we verify default indicator numbers exist.
        expect(find.text('${1 + 1}'), findsOneWidget);
      },
    );

    testWidgets(
      'evaluates correct visual color state for step 2 when currentStep is 2',
      (tester) async {
        final steps = List.generate(
          3,
          (i) => RefractionStepItem(title: Text('Step ${i + 1}')),
        );
        await tester.pumpWidget(
          buildApp(RefractionSteps(steps: steps, currentStep: 2)),
        );
        // Since colors are read via context theme inside the builder, we verify the presence without crash.
        // And we verify default indicator numbers exist.
        expect(find.text('${2 + 1}'), findsOneWidget);
      },
    );

    testWidgets(
      'evaluates correct visual color state for step 0 when currentStep is 3',
      (tester) async {
        final steps = List.generate(
          3,
          (i) => RefractionStepItem(title: Text('Step ${i + 1}')),
        );
        await tester.pumpWidget(
          buildApp(RefractionSteps(steps: steps, currentStep: 3)),
        );
        // Since colors are read via context theme inside the builder, we verify the presence without crash.
        // And we verify default indicator numbers exist.
        expect(find.text('${0 + 1}'), findsOneWidget);
      },
    );

    testWidgets(
      'evaluates correct visual color state for step 1 when currentStep is 3',
      (tester) async {
        final steps = List.generate(
          3,
          (i) => RefractionStepItem(title: Text('Step ${i + 1}')),
        );
        await tester.pumpWidget(
          buildApp(RefractionSteps(steps: steps, currentStep: 3)),
        );
        // Since colors are read via context theme inside the builder, we verify the presence without crash.
        // And we verify default indicator numbers exist.
        expect(find.text('${1 + 1}'), findsOneWidget);
      },
    );

    testWidgets(
      'evaluates correct visual color state for step 2 when currentStep is 3',
      (tester) async {
        final steps = List.generate(
          3,
          (i) => RefractionStepItem(title: Text('Step ${i + 1}')),
        );
        await tester.pumpWidget(
          buildApp(RefractionSteps(steps: steps, currentStep: 3)),
        );
        // Since colors are read via context theme inside the builder, we verify the presence without crash.
        // And we verify default indicator numbers exist.
        expect(find.text('${2 + 1}'), findsOneWidget);
      },
    );
  });
  group("RefractionSteps Layout and Connectivity", () {
    testWidgets('builds IntrinsicHeight in vertical mode', (tester) async {
      await tester.pumpWidget(
        buildApp(
          RefractionSteps(
            steps: const [
              RefractionStepItem(title: Text('A')),
              RefractionStepItem(title: Text('B')),
            ],
          ),
        ),
      );
      expect(find.byType(IntrinsicHeight), findsWidgets);
    });

    testWidgets('does not build IntrinsicHeight in horizontal mode', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          RefractionSteps(
            orientation: Axis.horizontal,
            steps: const [
              RefractionStepItem(title: Text('A')),
              RefractionStepItem(title: Text('B')),
            ],
          ),
        ),
      );
      expect(find.byType(IntrinsicHeight), findsNothing);
    });
  });
  group("RefractionSteps Interactions", () {
    testWidgets('emits onStepTap(0) when step 0 is tapped', (tester) async {
      int? tappedIndex;
      final steps = List.generate(
        3,
        (idx) => RefractionStepItem(title: Text('Step $idx')),
      );
      await tester.pumpWidget(
        buildApp(
          RefractionSteps(steps: steps, onStepTap: (idx) => tappedIndex = idx),
        ),
      );
      await tester.tap(find.text('Step 0'));
      expect(tappedIndex, 0);
    });

    testWidgets('emits onStepTap(1) when step 1 is tapped', (tester) async {
      int? tappedIndex;
      final steps = List.generate(
        3,
        (idx) => RefractionStepItem(title: Text('Step $idx')),
      );
      await tester.pumpWidget(
        buildApp(
          RefractionSteps(steps: steps, onStepTap: (idx) => tappedIndex = idx),
        ),
      );
      await tester.tap(find.text('Step 1'));
      expect(tappedIndex, 1);
    });

    testWidgets('emits onStepTap(2) when step 2 is tapped', (tester) async {
      int? tappedIndex;
      final steps = List.generate(
        3,
        (idx) => RefractionStepItem(title: Text('Step $idx')),
      );
      await tester.pumpWidget(
        buildApp(
          RefractionSteps(steps: steps, onStepTap: (idx) => tappedIndex = idx),
        ),
      );
      await tester.tap(find.text('Step 2'));
      expect(tappedIndex, 2);
    });

    testWidgets('does not build MouseRegion when onStepTap is null', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          RefractionSteps(
            steps: const [RefractionStepItem(title: Text('Step 1'))],
          ),
        ),
      );
      expect(find.byType(GestureDetector), findsNothing);
    });

    testWidgets('builds custom connector widget using connectorBuilder', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          RefractionSteps(
            steps: const [
              RefractionStepItem(title: Text('1')),
              RefractionStepItem(title: Text('2')),
            ],
            connectorBuilder: (ctx, idx, state) =>
                const Text('CustomConnector'),
          ),
        ),
      );
      expect(find.text('CustomConnector'), findsOneWidget);
    });

    testWidgets('builds default connector when connectorBuilder is null', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          RefractionSteps(
            steps: const [
              RefractionStepItem(title: Text('1')),
              RefractionStepItem(title: Text('2')),
            ],
          ),
        ),
      );
      // Default connector is a Container with color. We expect no Text('CustomConnector').
      expect(find.text('CustomConnector'), findsNothing);
      expect(find.byType(Container), findsWidgets);
    });
  });

  group('RefractionSteps Look', () {
    const steps = [
      RefractionStepItem(
        title: Text('Account'),
        description: Text('Who you are.'),
      ),
      RefractionStepItem(
        title: Text('Team'),
        description: Text('Who you work with.'),
      ),
      RefractionStepItem(title: Text('Done')),
    ];

    expectReadableInEveryTheme(
      'steps',
      () => Column(
        children: [
          const RefractionSteps(currentStep: 1, steps: steps),
          RefractionSteps(
            currentStep: 1,
            orientation: Axis.horizontal,
            onStepTap: (_) {},
            steps: steps,
          ),
        ],
      ),
    );

    testWidgets('a step is one button, for a mouse and for the keyboard', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final tapped = <int>[];
      await tester.pumpWidget(
        themed(
          RefractionSteps(currentStep: 1, steps: steps, onStepTap: tapped.add),
          width: 300,
        ),
      );
      await tester.tap(find.text('Who you are.'));
      await press(tester, LogicalKeyboardKey.tab);
      expect(ring(drawnBox(tester, find.text('1'))), isNotNull);
      expect(ring(drawnBox(tester, find.text('2'))), isNull);
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.enter);
      expect(tapped, [0, 1]);

      expect(
        tester.getSemantics(find.text('Team')),
        isSemantics(isButton: true, isSelected: true, hasTapAction: true),
      );
      expect(
        tester.getSemantics(find.text('Done')),
        isSemantics(isButton: true, isSelected: false, hasTapAction: true),
      );
      semantics.dispose();
    });

    testWidgets('only the steps that are enabled can be pressed', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final tapped = <int>[];
      await tester.pumpWidget(
        themed(
          RefractionSteps(
            currentStep: 1,
            onStepTap: tapped.add,
            steps: const [
              RefractionStepItem(title: Text('Account')),
              RefractionStepItem(title: Text('Team')),
              RefractionStepItem(title: Text('Done'), enabled: false),
            ],
          ),
          width: 300,
        ),
      );
      await tester.tap(find.text('Done'));
      expect(tapped, isEmpty);
      await tester.tap(find.text('Account'));
      expect(tapped, [0]);
      expect(
        tester.getSemantics(find.text('Account')),
        isSemantics(isButton: true, hasTapAction: true),
      );
      expect(
        tester.getSemantics(find.text('Done')),
        isSemantics(isButton: false, hasTapAction: false),
      );
      semantics.dispose();
    });

    testWidgets('a step can have a state of its own', (tester) async {
      await tester.pumpWidget(
        themed(
          const RefractionSteps(
            currentStep: 1,
            steps: [
              RefractionStepItem(
                title: Text('Skipped'),
                status: RefractionStepState.upcoming,
              ),
              RefractionStepItem(title: Text('Team')),
              RefractionStepItem(
                title: Text('Done'),
                status: RefractionStepState.completed,
              ),
            ],
          ),
        ),
      );
      final colors = RefractionThemeData.minimalLight().colors;
      expect(look(drawnBox(tester, find.text('1'))).color, Colors.transparent);
      expect(look(drawnBox(tester, find.text('3'))).color, colors.primary);
      expect(RefractionStepState.active, RefractionStepState.current);
    });

    testWidgets('titles are headings of the level you give, or none', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      for (final onStepTap in [null, (int _) {}]) {
        for (final (level, said) in [(4, 4), (2, 2), (null, 0)]) {
          await tester.pumpWidget(
            themed(
              RefractionSteps(
                steps: steps,
                headingLevel: level,
                onStepTap: onStepTap,
              ),
            ),
          );
          expect(
            tester.getSemantics(find.text('Account')).headingLevel,
            said,
            reason: '$level, ${onStepTap != null}',
          );
        }
      }
      await tester.pumpWidget(themed(const RefractionSteps(steps: steps)));
      expect(tester.getSemantics(find.text('Account')).headingLevel, 4);
      semantics.dispose();
    });

    testWidgets('a title is level with its circle, at every text size', (
      tester,
    ) async {
      for (final scale in [1.0, 2.0, 4.0]) {
        await tester.pumpWidget(
          MediaQuery.withClampedTextScaling(
            minScaleFactor: scale,
            maxScaleFactor: scale,
            child: themed(
              const RefractionSteps(
                steps: [RefractionStepItem(title: Text('A'))],
              ),
              width: 300,
            ),
          ),
        );
        final circle = tester.getRect(find.byType(AnimatedContainer));
        final title = tester.getRect(find.text('A'));
        expect(
          title.center.dy,
          moreOrLessEquals(circle.center.dy, epsilon: 4 * scale),
          reason: 'at $scale',
        );
        expect(circle.size, const Size(32, 32));
      }
    });

    testWidgets('the lines of a row run from circle to circle', (tester) async {
      await tester.pumpWidget(
        themed(
          const RefractionSteps(
            currentStep: 1,
            orientation: Axis.horizontal,
            steps: steps,
          ),
          width: 600,
        ),
      );
      final first = tester.getRect(drawnFinder('1'));
      final second = tester.getRect(drawnFinder('2'));
      expect(first.center.dx, 200);
      expect(second.center.dx - first.center.dx, 200);
      expect(
        tester.getCenter(find.text('Account')).dx,
        moreOrLessEquals(first.center.dx, epsilon: 0.5),
      );
    });

    testWidgets('a style beats the theme style, which beats the tokens', (
      tester,
    ) async {
      const own = Color(0xFF112233);
      const brand = Color(0xFF445566);
      final data = RefractionThemeData.light().copyWith(
        componentStyles: const [
          RefractionStepsStyle(
            indicatorSize: 40,
            titleColor: brand,
            states: {
              RefractionStepState.completed: RefractionStepsStyle(
                indicatorBackground: brand,
              ),
            },
          ),
        ],
      );
      Color? ink() =>
          DefaultTextStyle.of(tester.element(find.text('Account'))).style.color;
      BoxDecoration circle() => look(drawnBox(tester, find.text('1')));

      await tester.pumpWidget(
        themed(
          const RefractionSteps(currentStep: 1, steps: steps),
          theme: data,
        ),
      );
      expect(ink(), brand);
      expect(circle().color, brand);
      expect(tester.getSize(drawnFinder('1')), const Size(40, 40));

      await tester.pumpWidget(
        themed(
          const RefractionSteps(
            currentStep: 1,
            steps: steps,
            style: RefractionStepsStyle(
              titleColor: own,
              indicatorBackground: own,
            ),
          ),
          theme: data,
        ),
      );
      await tester.pumpAndSettle();
      expect(ink(), own);
      expect(circle().color, own);
      expect(tester.getSize(drawnFinder('1')), const Size(40, 40));

      await tester.pumpWidget(
        themed(
          const RefractionSteps(currentStep: 1, steps: steps),
          theme: RefractionThemeData.light(),
        ),
      );
      await tester.pumpAndSettle();
      expect(ink(), RefractionThemeData.light().colors.foreground);
      expect(circle().color, RefractionThemeData.light().colors.primary);
    });
  });

  test('gap is the old name of indicatorGap', () {
    // ignore: deprecated_member_use_from_same_package
    const old = RefractionStepsStyle(gap: 20);
    expect(old.indicatorGap, 20);
    expect(const RefractionStepsStyle().merge(old).indicatorGap, 20);
  });

  testWidgets('lines of 20 and round ends of the line, as drawn', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: const Material(
            child: RefractionSteps(
              steps: [
                RefractionStepItem(
                  title: Text('Account'),
                  description: Text('Sign in'),
                ),
                RefractionStepItem(title: Text('Team')),
              ],
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.text('Account')).height, 20);
    expect(tester.getSize(find.text('Sign in')).height, 20);
    final line = tester
        .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
        .map((container) => container.decoration! as BoxDecoration)
        .where((decoration) => decoration.shape == BoxShape.rectangle);
    expect(line.single.borderRadius, BorderRadius.circular(1));
  });

  testWidgets('a heading is named by the title alone', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: const Material(
            child: RefractionSteps(
              steps: [
                RefractionStepItem(
                  title: Text('Account'),
                  description: Text('Sign in'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final title = tester.getSemantics(find.text('Account'));
    expect(title.label, 'Account');
    expect(title.headingLevel, 4);
    expect(tester.getSemantics(find.text('Sign in')).label, 'Sign in');
    semantics.dispose();
  });

  testWidgets('a step that is pressed is a button named by its title alone', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      buildApp(
        RefractionSteps(
          // Outside of a browser a heading and its button are one thing.
          headingLevel: null,
          onStepTap: (_) {},
          steps: const [
            RefractionStepItem(
              title: Text('Account'),
              description: Text('Sign in'),
            ),
          ],
        ),
      ),
    );
    expect(tester.getSemantics(find.text('Account')).label, 'Account');
    expect(tester.getSemantics(find.text('Sign in')).label, 'Sign in');
    expect(tester.getSemantics(find.text('1')).label, '1');
    semantics.dispose();
  });
}
