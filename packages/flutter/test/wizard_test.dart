import 'dart:ui' show SemanticsRole;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

import 'line_icon_find.dart';

void main() {
  group('RefractionWizard Tests', () {
    final List<RefractionWizardStep> testSteps = const [
      RefractionWizardStep(id: '1', label: 'Step One'),
      RefractionWizardStep(id: '2', label: 'Step Two', optional: true),
      RefractionWizardStep(id: '3', label: 'Step Three'),
    ];

    testWidgets('Renders rail steps and current step content', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Scaffold(
              body: RefractionWizard(
                steps: testSteps,
                builder: (context, index) {
                  return Text('Current Step Content $index');
                },
              ),
            ),
          ),
        ),
      );

      // Verify all steps are rendered in the rail
      expect(find.text('Step One'), findsOneWidget);
      expect(find.text('Step Two'), findsOneWidget);
      expect(find.text('Step Three'), findsOneWidget);
      expect(find.text('(Optional)'), findsOneWidget);

      // Verify step 1 content is shown initially
      expect(find.text('Current Step Content 0'), findsOneWidget);
    });

    testWidgets('Next and Back buttons navigate correctly', (
      WidgetTester tester,
    ) async {
      int activeIndex = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  return RefractionWizard(
                    steps: testSteps,
                    step: activeIndex,
                    onStepChange: (index) {
                      setState(() {
                        activeIndex = index;
                      });
                    },
                    builder: (context, index) {
                      return Text('Current Step Content $index');
                    },
                  );
                },
              ),
            ),
          ),
        ),
      );

      // Verify at step 0, Back is disabled (RefractionButton dim/disabled, but it has no callback)
      // Tap Next to go to Step 1
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(activeIndex, equals(1));
      expect(find.text('Current Step Content 1'), findsOneWidget);

      // We are at step 1 (which is optional). Skip button should be present.
      expect(find.text('Skip'), findsOneWidget);

      // Tap Back to go back to Step 0
      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();

      expect(activeIndex, equals(0));
      expect(find.text('Current Step Content 0'), findsOneWidget);
    });

    testWidgets('Skip button skips the optional step', (
      WidgetTester tester,
    ) async {
      int activeIndex = 1; // Start directly at the optional step
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  return RefractionWizard(
                    steps: testSteps,
                    step: activeIndex,
                    onStepChange: (index) {
                      setState(() {
                        activeIndex = index;
                      });
                    },
                    builder: (context, index) {
                      return Text('Current Step Content $index');
                    },
                  );
                },
              ),
            ),
          ),
        ),
      );

      // Skip is present
      expect(find.text('Skip'), findsOneWidget);

      // Tap Skip -> should advance to step 2
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(activeIndex, equals(2));
      expect(find.text('Current Step Content 2'), findsOneWidget);
    });

    testWidgets('Tapping Complete on last step triggers onComplete', (
      WidgetTester tester,
    ) async {
      bool completed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Scaffold(
              body: RefractionWizard(
                steps: testSteps,
                defaultStep: 2, // Start at last step
                onComplete: () {
                  completed = true;
                },
                builder: (context, index) {
                  return Text('Current Step Content $index');
                },
              ),
            ),
          ),
        ),
      );

      // Verify button shows "Complete"
      expect(find.text('Complete'), findsOneWidget);

      // Tap Complete
      await tester.tap(find.text('Complete'));
      await tester.pumpAndSettle();

      expect(completed, isTrue);
    });
  });

  const steps = [
    RefractionWizardStep(id: 'a', label: 'Account'),
    RefractionWizardStep(id: 'b', label: 'Team', optional: true),
    RefractionWizardStep(id: 'c', label: 'Done'),
  ];

  expectReadableInEveryTheme(
    'a wizard',
    () => const Column(
      children: [
        RefractionWizard(
          steps: steps,
          defaultStep: 1,
          child: Text('Who is in your team?'),
        ),
        RefractionWizard(
          steps: steps,
          defaultStep: 2,
          orientation: RefractionWizardOrientation.horizontal,
          child: Text('All set.'),
        ),
      ],
    ),
  );

  testWidgets('the content goes below the steps where both do not fit', (
    tester,
  ) async {
    Future<void> show(double width) => tester.pumpWidget(
      themed(
        const RefractionWizard(steps: steps, child: Text('Content')),
        width: width,
      ),
    );

    await show(700);
    expect(
      tester.getTopLeft(find.text('Content')).dx,
      greaterThan(tester.getTopRight(find.text('Account')).dx),
    );
    expect(
      tester.getTopLeft(find.text('Content')).dy,
      lessThan(tester.getTopLeft(find.text('Team')).dy),
    );

    await show(320);
    expect(
      tester.getTopLeft(find.text('Content')).dy,
      greaterThan(tester.getBottomLeft(find.text('Done')).dy),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits in a dialog and fills a page', (tester) async {
    await tester.pumpWidget(
      themed(
        const AlertDialog(
          content: RefractionWizard(steps: steps, child: Text('Content')),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Content'), findsOneWidget);

    await tester.pumpWidget(
      themed(
        const SizedBox(
          width: 700,
          height: 500,
          child: RefractionWizard(
            steps: steps,
            child: Expanded(child: Text('Content')),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getBottomLeft(find.text('Next')).dy, greaterThan(500));
  });

  testWidgets('a step past the last one is the last one', (tester) async {
    await tester.pumpWidget(
      themed(const RefractionWizard(steps: steps, step: 7), width: 700),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Complete'), findsOneWidget);
    expect(findLineIcon(RefractionIcons.stepCheck), findsNWidgets(2));
  });

  testWidgets('a finished step opens on a press, if you let it', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final went = <int>[];
    Widget wizard({bool open = true}) => themed(
      RefractionWizard(
        steps: steps,
        defaultStep: 1,
        openFinishedSteps: open,
        onStepChange: went.add,
        builder: (context, index) => Text('Content $index'),
      ),
      width: 700,
    );
    await tester.pumpWidget(wizard(open: false));
    await tester.tap(find.text('Account'));
    await tester.pump();
    expect(went, isEmpty);

    await tester.pumpWidget(wizard());
    // Neither the current step nor one ahead leads anywhere.
    await tester.tap(find.text('Team'));
    await tester.tap(find.text('Done'));
    expect(went, isEmpty);
    expect(
      tester.getSemantics(find.text('Account')),
      isSemantics(isButton: true, hasTapAction: true),
    );
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    expect(went, [0]);
    expect(find.text('Content 0'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('stays on its step while it works', (tester) async {
    var moves = 0;
    await tester.pumpWidget(
      themed(
        RefractionWizard(
          steps: steps,
          defaultStep: 1,
          openFinishedSteps: true,
          isLoading: true,
          loadingLabel: 'Sending…',
          onStepChange: (_) => moves++,
          child: const Text('Content'),
        ),
        width: 700,
      ),
    );
    expect(find.text('Sending…'), findsOneWidget);
    for (final name in ['Account', 'Back', 'Skip', 'Sending…']) {
      await tester.tap(find.text(name), warnIfMissed: false);
      await tester.pump();
    }
    expect(moves, 0);
  });

  testWidgets('says your words to eyes and to a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        const RefractionWizard(
          steps: steps,
          optionalLabel: Text('If you like'),
          progressLabel: 'Your order',
          semanticLabel: 'Checkout',
        ),
        width: 700,
      ),
    );
    expect(find.text('If you like'), findsOneWidget);
    expect(find.text('(Optional)'), findsNothing);
    expect(find.bySemanticsLabel('Your order'), findsOneWidget);
    expect(find.bySemanticsLabel('Checkout'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('steps above the content scroll to the current one', (
    tester,
  ) async {
    Widget wizard(int step) => themed(
      RefractionWizard(
        steps: [
          for (var index = 0; index < 6; index++)
            RefractionWizardStep(id: '$index', label: 'Step $index'),
        ],
        step: step,
        orientation: RefractionWizardOrientation.horizontal,
      ),
      width: 320,
    );
    await tester.pumpWidget(wizard(0));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final place = tester.getRect(find.byType(RefractionWizard));
    expect(tester.getCenter(find.text('Step 0')).dx, place.left + 44);
    expect(tester.getCenter(find.text('Step 4')).dx, greaterThan(place.right));

    await tester.pumpWidget(wizard(3));
    await tester.pumpAndSettle();
    expect(
      tester.getCenter(find.text('Step 3')).dx,
      moreOrLessEquals(place.center.dx, epsilon: 1),
    );
  });

  testWidgets('steps are evenly far apart, an optional one too', (
    tester,
  ) async {
    Future<List<double>> tops([RefractionWizardStyle? style]) async {
      await tester.pumpWidget(
        themed(RefractionWizard(steps: steps, style: style), width: 700),
      );
      return [
        for (final number in ['1', '2', '3'])
          tester.getCenter(find.text(number)).dy,
      ];
    }

    var places = await tops();
    expect(places[1] - places[0], moreOrLessEquals(68, epsilon: 0.5));
    expect(places[2] - places[1], moreOrLessEquals(68, epsilon: 0.5));
    places = await tops(const RefractionWizardStyle(stepGap: 60));
    expect(places[1] - places[0], moreOrLessEquals(92, epsilon: 0.5));
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final data = RefractionThemeData.light().copyWith(
      componentStyles: const [
        RefractionStepsStyle(indicatorSize: 40),
        RefractionWizardStyle(
          steps: RefractionStepsStyle(titleColor: brand),
          optionalColor: brand,
        ),
      ],
    );
    Color? title() =>
        DefaultTextStyle.of(tester.element(find.text('Account'))).style.color;
    Color? optional() => DefaultTextStyle.of(
      tester.element(find.text('(Optional)')),
    ).style.color;

    await tester.pumpWidget(
      themed(const RefractionWizard(steps: steps), theme: data, width: 700),
    );
    expect(title(), brand);
    expect(optional(), brand);
    // The rail follows the theme's steps.
    expect(
      tester.getSize(find.byType(AnimatedContainer).first),
      const Size(40, 40),
    );

    await tester.pumpWidget(
      themed(
        const RefractionWizard(
          steps: steps,
          style: RefractionWizardStyle(
            steps: RefractionStepsStyle(titleColor: own),
          ),
        ),
        theme: data,
        width: 700,
      ),
    );
    expect(title(), own);
    expect(optional(), brand);

    final plain = RefractionThemeData.light();
    await tester.pumpWidget(
      themed(const RefractionWizard(steps: steps), theme: plain, width: 700),
    );
    expect(title(), plain.colors.foreground);
    expect(optional(), plain.colors.mutedForeground);
  });

  group('RefractionWizard like the web', () {
    const steps = [
      RefractionWizardStep(id: '1', label: 'One'),
      RefractionWizardStep(id: '2', label: 'Two'),
      RefractionWizardStep(id: '3', label: 'Three'),
      RefractionWizardStep(id: '4', label: 'Four'),
    ];

    testWidgets('the buttons are at the bottom of the rail', (tester) async {
      await tester.pumpWidget(
        themed(
          const SingleChildScrollView(
            child: RefractionWizard(steps: steps, child: Text('Short')),
          ),
          width: 700,
        ),
      );
      expect(
        tester.getRect(find.byType(RefractionButton).first).bottom,
        tester.getRect(find.byType(RefractionWizard)).bottom,
      );
      expect(
        tester.getRect(find.byType(RefractionButton).first).top,
        greaterThan(150),
      );
    });

    testWidgets('the steps are a navigation landmark', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(themed(const RefractionWizard(steps: steps)));
      expect(
        tester.semantics.simulatedAccessibilityTraversal().map(
          (node) => node.role,
        ),
        isNotEmpty,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Progress')).role,
        SemanticsRole.navigation,
      );
      semantics.dispose();
    });

    testWidgets('right to left the buttons are read Back, then Next', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        themed(
          const RefractionWizard(steps: steps, defaultStep: 1),
          direction: TextDirection.rtl,
          width: 600,
        ),
      );
      expect(
        tester.semantics
            .simulatedAccessibilityTraversal()
            .map((node) => node.label)
            .where((label) => label == 'Back' || label == 'Next'),
        ['Back', 'Next'],
      );
      semantics.dispose();
    });

    testWidgets('the current step does not fill under the pointer', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(const RefractionWizard(steps: steps, openFinishedSteps: true)),
      );
      final rail = tester.widget<RefractionSteps>(find.byType(RefractionSteps));
      expect(
        rail.style!.of(RefractionStepState.current).hoverIndicatorBackground,
        Colors.transparent,
      );
    });
  });

  testWidgets('the content can ask where the wizard is', (tester) async {
    await tester.pumpWidget(
      themed(
        RefractionWizard(
          steps: const [
            RefractionWizardStep(id: '1', label: 'One'),
            RefractionWizardStep(id: '2', label: 'Two'),
          ],
          child: Builder(
            builder: (context) {
              final wizard = RefractionWizardScope.of(context);
              return Text(
                'at ${wizard.currentIndex} of ${wizard.steps.length}, '
                '${wizard.orientation.name}',
              );
            },
          ),
        ),
      ),
    );
    expect(find.text('at 0 of 2, vertical'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('at 1 of 2, vertical'), findsOneWidget);
  });

  testWidgets('Next can be reached and pressed with the keyboard', (
    tester,
  ) async {
    var changed = -1;
    await tester.pumpWidget(
      themed(
        RefractionWizard(
          steps: const [
            RefractionWizardStep(id: '1', label: 'One'),
            RefractionWizardStep(id: '2', label: 'Two'),
          ],
          onStepChange: (index) => changed = index,
        ),
      ),
    );
    // Back is disabled on the first step, so Next is the first stop.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(changed, 1);
  });
}
