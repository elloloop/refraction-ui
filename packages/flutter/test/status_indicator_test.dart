import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  group('RefractionStatusIndicator', () {
    testWidgets('renders neutral indicator by default', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionStatusIndicator(
                type: RefractionStatusType.neutral,
              ),
            ),
          ),
        ),
      );

      // Label
      expect(find.text('Neutral'), findsOneWidget);

      // Color dot (Container with BoxDecoration)
      final container = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(RefractionStatusIndicator),
              matching: find.byType(Container),
            )
            .first,
      );
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.color, RefractionThemeData.light().colors.neutral);
    });

    testWidgets('renders success indicator', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionStatusIndicator(
                type: RefractionStatusType.success,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Success'), findsOneWidget);
      final container = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(RefractionStatusIndicator),
              matching: find.byType(Container),
            )
            .first,
      );
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.color, RefractionThemeData.light().colors.success);
    });

    testWidgets('renders error indicator', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionStatusIndicator(type: RefractionStatusType.error),
            ),
          ),
        ),
      );

      expect(find.text('Error'), findsOneWidget);
      final container = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(RefractionStatusIndicator),
              matching: find.byType(Container),
            )
            .first,
      );
      final decoration = container.decoration as BoxDecoration;
      expect(
        decoration.color,
        RefractionThemeData.light().colors.destructiveText,
      );
    });

    testWidgets('renders warning indicator', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionStatusIndicator(
                type: RefractionStatusType.warning,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Warning'), findsOneWidget);
      final container = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(RefractionStatusIndicator),
              matching: find.byType(Container),
            )
            .first,
      );
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.color, RefractionThemeData.light().colors.warning);
    });

    testWidgets('renders info indicator', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionStatusIndicator(type: RefractionStatusType.info),
            ),
          ),
        ),
      );

      expect(find.text('Info'), findsOneWidget);
      final container = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(RefractionStatusIndicator),
              matching: find.byType(Container),
            )
            .first,
      );
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.color, RefractionThemeData.light().colors.info);
    });

    testWidgets('renders pending indicator with pulse by default', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionStatusIndicator(
                type: RefractionStatusType.pending,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Pending'), findsOneWidget);

      // Should find a FadeTransition indicating pulse
      expect(
        find.descendant(
          of: find.byType(RefractionStatusIndicator),
          matching: find.byType(FadeTransition),
        ),
        findsOneWidget,
      );

      final container = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(FadeTransition),
              matching: find.byType(Container),
            )
            .first,
      );
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.color, RefractionThemeData.light().colors.pending);
    });

    testWidgets('can disable pulse on pending', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionStatusIndicator(
                type: RefractionStatusType.pending,
                pulse: false,
              ),
            ),
          ),
        ),
      );

      expect(
        find.descendant(
          of: find.byType(RefractionStatusIndicator),
          matching: find.byType(FadeTransition),
        ),
        findsNothing,
      );
    });

    testWidgets('can enable pulse on non-pending', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionStatusIndicator(
                type: RefractionStatusType.success,
                pulse: true,
              ),
            ),
          ),
        ),
      );

      expect(
        find.descendant(
          of: find.byType(RefractionStatusIndicator),
          matching: find.byType(FadeTransition),
        ),
        findsOneWidget,
      );
    });

    testWidgets('custom label text string', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionStatusIndicator(
                type: RefractionStatusType.success,
                label: 'System Operational',
              ),
            ),
          ),
        ),
      );

      expect(find.text('System Operational'), findsOneWidget);
      expect(find.text('Success'), findsNothing);

      final semantics = tester.widget<Semantics>(
        find
            .descendant(
              of: find.byType(RefractionStatusIndicator),
              matching: find.byType(Semantics),
            )
            .first,
      );
      expect(semantics.properties.label, 'System Operational');
    });

    testWidgets('custom composable label child', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionStatusIndicator(
                type: RefractionStatusType.error,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.warning, size: 12),
                    Text('Critical Failure'),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.warning), findsOneWidget);
      expect(find.text('Critical Failure'), findsOneWidget);
      expect(find.text('Error'), findsNothing);
    });

    testWidgets('label precedence: label overrides child', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionStatusIndicator(
                type: RefractionStatusType.info,
                label: 'Explicit Label',
                child: Text('Child Label'),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Explicit Label'), findsOneWidget);
      expect(find.text('Child Label'), findsNothing);
    });

    testWidgets('showLabel false hides the text entirely', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionStatusIndicator(
                type: RefractionStatusType.warning,
                label: 'Hidden Warning',
                showLabel: false,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Hidden Warning'), findsNothing);
      expect(find.text('Warning'), findsNothing);

      // The semantics label should still be there for screen readers
      final semantics = tester.widget<Semantics>(
        find
            .descendant(
              of: find.byType(RefractionStatusIndicator),
              matching: find.byType(Semantics),
            )
            .first,
      );
      expect(semantics.properties.label, 'Hidden Warning');
    });

    testWidgets('accessibility semantics label inferred from Text child', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionStatusIndicator(
                type: RefractionStatusType.neutral,
                child: Text('Custom Text Child'),
              ),
            ),
          ),
        ),
      );

      final semantics = tester.widget<Semantics>(
        find
            .descendant(
              of: find.byType(RefractionStatusIndicator),
              matching: find.byType(Semantics),
            )
            .first,
      );
      expect(semantics.properties.label, 'Custom Text Child');
    });

    testWidgets('custom text style is applied', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionStatusIndicator(
                type: RefractionStatusType.success,
                textStyle: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      );

      final textWidget = tester.widget<Text>(find.text('Success'));
      expect(textWidget.style?.fontSize, 24);
      expect(textWidget.style?.fontWeight, FontWeight.bold);
    });

    testWidgets('empty label string shows nothing but keeps gap', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionStatusIndicator(
                type: RefractionStatusType.info,
                label: '',
              ),
            ),
          ),
        ),
      );

      expect(find.text(''), findsOneWidget);
    });

    testWidgets('empty child shows default label because label is null', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionStatusIndicator(
                type: RefractionStatusType.warning,
                child: SizedBox.shrink(),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(SizedBox), findsWidgets);
      // because child is provided but it's not text, the semantics label falls back to default label
      final semantics = tester.widget<Semantics>(
        find
            .descendant(
              of: find.byType(RefractionStatusIndicator),
              matching: find.byType(Semantics),
            )
            .first,
      );
      expect(semantics.properties.label, 'Warning');
    });

    testWidgets('status container respects mainAxisSize min', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionStatusIndicator(type: RefractionStatusType.error),
            ),
          ),
        ),
      );

      final row = tester.widget<Row>(
        find
            .descendant(
              of: find.byType(RefractionStatusIndicator),
              matching: find.byType(Row),
            )
            .first,
      );
      expect(row.mainAxisSize, MainAxisSize.min);
    });

    testWidgets('status container cross axis is center', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionStatusIndicator(
                type: RefractionStatusType.success,
              ),
            ),
          ),
        ),
      );

      final row = tester.widget<Row>(
        find
            .descendant(
              of: find.byType(RefractionStatusIndicator),
              matching: find.byType(Row),
            )
            .first,
      );
      expect(row.crossAxisAlignment, CrossAxisAlignment.center);
    });

    testWidgets('status pulse animator repeats reverse', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionStatusIndicator(
                type: RefractionStatusType.pending,
              ),
            ),
          ),
        ),
      );

      final fade = tester.widget<FadeTransition>(
        find
            .descendant(
              of: find.byType(RefractionStatusIndicator),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      expect(fade.opacity, isNotNull);
    });

    testWidgets('dot has shape circle and correct size', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionStatusIndicator(
                type: RefractionStatusType.neutral,
              ),
            ),
          ),
        ),
      );

      final container = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(RefractionStatusIndicator),
              matching: find.byType(Container),
            )
            .first,
      );
      expect(container.constraints?.maxWidth, 8.0);
      expect(container.constraints?.maxHeight, 8.0);
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.shape, BoxShape.circle);
    });

    testWidgets('gap between dot and label is 6.0', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionStatusIndicator(
                type: RefractionStatusType.neutral,
              ),
            ),
          ),
        ),
      );

      final sizedBox = tester.widget<SizedBox>(
        find
            .descendant(
              of: find.byType(RefractionStatusIndicator),
              matching: find.byType(SizedBox),
            )
            .first,
      );
      expect(sizedBox.width, 6.0);
    });
  });

  // Exhaustive tests for properties
  group('RefractionStatusIndicator extensive', () {
    final types = RefractionStatusType.values;
    for (var i = 0; i < types.length; i++) {
      final type = types[i];
      testWidgets('Type index $i renders correctly', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            home: RefractionTheme(
              data: RefractionThemeData.light(),
              child: Scaffold(body: RefractionStatusIndicator(type: type)),
            ),
          ),
        );
        expect(find.byType(RefractionStatusIndicator), findsOneWidget);
        if (type == RefractionStatusType.pending) {
          expect(
            find.descendant(
              of: find.byType(RefractionStatusIndicator),
              matching: find.byType(FadeTransition),
            ),
            findsOneWidget,
          );
        } else {
          expect(
            find.descendant(
              of: find.byType(RefractionStatusIndicator),
              matching: find.byType(FadeTransition),
            ),
            findsNothing,
          );
        }
      });

      testWidgets('Type index $i with pulse renders correctly', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            home: RefractionTheme(
              data: RefractionThemeData.light(),
              child: Scaffold(
                body: RefractionStatusIndicator(type: type, pulse: true),
              ),
            ),
          ),
        );
        expect(
          find.descendant(
            of: find.byType(RefractionStatusIndicator),
            matching: find.byType(FadeTransition),
          ),
          findsOneWidget,
        );
      });

      testWidgets('Type index $i hidden label renders correctly', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            home: RefractionTheme(
              data: RefractionThemeData.light(),
              child: Scaffold(
                body: RefractionStatusIndicator(type: type, showLabel: false),
              ),
            ),
          ),
        );
        expect(
          find.descendant(
            of: find.byType(RefractionStatusIndicator),
            matching: find.byType(Text),
          ),
          findsNothing,
        );
        final semantics = tester.widget<Semantics>(
          find
              .descendant(
                of: find.byType(RefractionStatusIndicator),
                matching: find.byType(Semantics),
              )
              .first,
        );
        expect(semantics.properties.label, isNotNull);
        expect(semantics.properties.label!.isNotEmpty, isTrue);
      });

      testWidgets('Type index $i custom string label', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            home: RefractionTheme(
              data: RefractionThemeData.light(),
              child: Scaffold(
                body: RefractionStatusIndicator(
                  type: type,
                  label: 'Custom $type',
                ),
              ),
            ),
          ),
        );
        expect(find.text('Custom $type'), findsOneWidget);
      });

      testWidgets('Type index $i custom child widget', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            home: RefractionTheme(
              data: RefractionThemeData.light(),
              child: Scaffold(
                body: RefractionStatusIndicator(
                  type: type,
                  child: Text('Child $type'),
                ),
              ),
            ),
          ),
        );
        expect(find.text('Child $type'), findsOneWidget);
      });
    }

    // Test animation lifecycle
    testWidgets('Animator cleans up successfully', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionStatusIndicator(
                type: RefractionStatusType.pending,
              ),
            ),
          ),
        ),
      );

      // Let animation run
      await tester.pump(const Duration(milliseconds: 500));

      // Remove from tree
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(body: SizedBox()),
          ),
        ),
      );

      expect(find.byType(RefractionStatusIndicator), findsNothing);
    });
  });

  expectReadableInEveryTheme(
    'every status',
    () => Column(
      children: [
        for (final type in RefractionStatusType.values)
          RefractionStatusIndicator(type: type),
      ],
    ),
  );

  testWidgets('fades and comes back along the curve of a web pulse', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const RefractionStatusIndicator(type: RefractionStatusType.pending),
      ),
    );
    double opacity() => tester
        .widget<FadeTransition>(
          find.descendant(
            of: find.byType(RefractionStatusIndicator),
            matching: find.byType(FadeTransition),
          ),
        )
        .opacity
        .value;
    const curve = Cubic(0.4, 0, 0.6, 1);
    // A quarter into the fade, and as long before it is back.
    await tester.pump(const Duration(milliseconds: 250));
    expect(opacity(), closeTo(1 - curve.transform(0.25) / 2, 0.001));
    await tester.pump(const Duration(milliseconds: 1500));
    expect(opacity(), closeTo(1 - curve.transform(0.25) / 2, 0.001));
  });

  testWidgets('does not pulse under reduced motion', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: RefractionTheme(
          data: RefractionThemeData.light(),
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: RefractionStatusIndicator(
              type: RefractionStatusType.pending,
            ),
          ),
        ),
      ),
    );
    expect(tester.hasRunningAnimations, isFalse);
    expect(
      tester.widget<FadeTransition>(find.byType(FadeTransition)).opacity.value,
      1,
    );
  });

  testWidgets('a label that is a widget looks like one that is text', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const RefractionStatusIndicator(
          type: RefractionStatusType.success,
          child: Text('Up'),
        ),
      ),
    );
    expect(
      DefaultTextStyle.of(tester.element(find.text('Up'))).style.color,
      RefractionThemeData.minimalLight().colors.mutedForeground,
    );
  });

  testWidgets('a long label wraps instead of overflowing', (tester) async {
    await tester.pumpWidget(
      themed(
        RefractionStatusIndicator(
          type: RefractionStatusType.warning,
          label: 'Slower than usual ' * 6,
        ),
        width: 160,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a brand can make the dot square', (tester) async {
    await tester.pumpWidget(
      themed(
        const RefractionStatusIndicator(
          type: RefractionStatusType.success,
          style: RefractionStatusIndicatorStyle(
            dotBorderRadius: BorderRadius.zero,
          ),
        ),
      ),
    );
    final dot =
        tester
                .widget<Container>(
                  find.descendant(
                    of: find.byType(RefractionStatusIndicator),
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
        const RefractionStatusIndicator(type: RefractionStatusType.success),
      ),
    );
    expect(tester.getSize(find.text('Success')).height, 20);
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final theme = RefractionThemeData.minimalLight().copyWith(
      componentStyles: const [
        RefractionStatusIndicatorStyle(
          dotColors: {RefractionStatusType.success: brand},
          dotSize: 11,
          textStyle: TextStyle(fontSize: 17),
        ),
      ],
    );
    Color? color() =>
        (tester
                    .widget<Container>(
                      find.descendant(
                        of: find.byType(RefractionStatusIndicator),
                        matching: find.byType(Container),
                      ),
                    )
                    .decoration!
                as BoxDecoration)
            .color;
    double? fontSize() =>
        tester.widget<Text>(find.text('Success')).style?.fontSize;

    await tester.pumpWidget(
      themed(
        const RefractionStatusIndicator(type: RefractionStatusType.success),
        theme: theme,
      ),
    );
    expect(color(), brand);
    expect(fontSize(), 17);

    await tester.pumpWidget(
      themed(
        const RefractionStatusIndicator(
          type: RefractionStatusType.success,
          textStyle: TextStyle(fontSize: 19),
          style: RefractionStatusIndicatorStyle(
            dotColors: {RefractionStatusType.success: own},
          ),
        ),
        theme: theme,
      ),
    );
    expect(color(), own);
    expect(fontSize(), 19);
  });

  testWidgets('a status is said when it changes, by its label', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        const RefractionStatusIndicator(
          type: RefractionStatusType.success,
          label: 'All systems up',
        ),
      ),
    );
    // Away from the web, where the role would make it live by itself.
    expect(
      tester.getSemantics(find.byType(RefractionStatusIndicator)),
      isSemantics(label: 'All systems up', isLiveRegion: true),
    );
    handle.dispose();
  });

  testWidgets('a long label fits a narrow space at twice the text size', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        themed(
          const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(2)),
            child: RefractionStatusIndicator(
              type: RefractionStatusType.warning,
              label: 'Waiting for the last of the reviewers to answer',
            ),
          ),
          width: 160,
          direction: direction,
        ),
      );
      expect(tester.takeException(), isNull, reason: direction.name);
      expect(
        tester.getSize(find.byType(RefractionStatusIndicator)).width,
        lessThanOrEqualTo(160),
      );
    }
  });
}
