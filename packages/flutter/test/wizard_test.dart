import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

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
    expect(find.byIcon(Icons.check), findsNWidgets(2));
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
    Color? optional() =>
        tester.widget<Text>(find.text('(Optional)')).style?.color;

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
}
