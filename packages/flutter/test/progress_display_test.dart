import 'widget_test_helper.dart';
import 'dart:ui' show SemanticsRole;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  final data = RefractionThemeData.minimalLight();

  Future<void> show(
    WidgetTester tester,
    Widget child, {
    List<RefractionComponentStyle> componentStyles = const [],
  }) => tester.pumpWidget(
    MaterialApp(
      home: RefractionTheme(
        data: data.copyWith(componentStyles: componentStyles),
        child: Scaffold(body: child),
      ),
    ),
  );

  LinearProgressIndicator bar(WidgetTester tester) =>
      tester.widget(find.byType(LinearProgressIndicator));
  CircularProgressIndicator circle(WidgetTester tester) =>
      tester.widget(find.byType(CircularProgressIndicator));

  Finder card(String words) => find
      .ancestor(of: find.text(words), matching: find.byType(Container))
      .first;
  BoxDecoration look(WidgetTester tester, String words) =>
      tester.widget<Container>(card(words)).decoration! as BoxDecoration;

  testWidgets('a bar has its label above it, a circle below it', (
    tester,
  ) async {
    await show(
      tester,
      const RefractionProgressDisplay(max: 1, value: 0.6, label: 'Uploading'),
    );
    expect(bar(tester).value, 0.6);
    expect(
      tester.getBottomLeft(find.text('Uploading')).dy,
      lessThan(tester.getTopLeft(find.byType(LinearProgressIndicator)).dy),
    );

    await show(
      tester,
      const RefractionProgressDisplay(
        max: 1,
        value: 0.45,
        label: 'Processing',
        type: ProgressDisplayType.circular,
      ),
    );
    expect(circle(tester).value, 0.45);
    expect(
      tester.getTopLeft(find.text('Processing')).dy,
      greaterThan(
        tester.getBottomLeft(find.byType(CircularProgressIndicator)).dy,
      ),
    );
  });

  testWidgets('a value out of range is drawn as empty or full', (tester) async {
    for (final (value, drawn) in [(-1.0, 0.0), (3.0, 1.0), (double.nan, 0.0)]) {
      await show(
        tester,
        RefractionProgressDisplay(
          max: 1,
          key: ValueKey('$value'),
          value: value,
        ),
      );
      expect(bar(tester).value, drawn);
    }
  });

  testWidgets('an empty circle has no dot', (tester) async {
    await show(
      tester,
      const RefractionProgressDisplay(
        max: 1,
        value: 0,
        type: ProgressDisplayType.circular,
      ),
    );
    expect(circle(tester).strokeCap, StrokeCap.butt);
  });

  testWidgets('a circle closes only when all is done', (tester) async {
    for (final (value, drawn) in [(0.99, 0.96), (1.0, 1.0)]) {
      await show(
        tester,
        RefractionProgressDisplay(
          max: 1,
          key: ValueKey(value),
          value: value,
          type: ProgressDisplayType.circular,
        ),
      );
      expect(circle(tester).value, drawn);
    }
  });

  testWidgets('a value is a part of max', (tester) async {
    await show(tester, const RefractionProgressDisplay(value: 18, max: 25));
    expect(bar(tester).value, 0.72);
    await show(tester, const RefractionProgressDisplay(value: 18, max: 0));
    await tester.pumpAndSettle();
    expect(bar(tester).value, 0);
  });

  testWidgets('has three sizes, which a style can correct', (tester) async {
    for (final (size, height, diameter) in [
      (ProgressDisplaySize.sm, 4.0, 32.0),
      (ProgressDisplaySize.md, 8.0, 48.0),
      (ProgressDisplaySize.lg, 12.0, 64.0),
    ]) {
      await show(
        tester,
        RefractionProgressDisplay(max: 1, value: 0.5, size: size),
      );
      expect(bar(tester).minHeight, height);
      await show(
        tester,
        RefractionProgressDisplay(
          max: 1,
          value: 0.5,
          size: size,
          type: ProgressDisplayType.circular,
        ),
      );
      expect(
        tester.getSize(find.byType(CircularProgressIndicator)),
        Size.square(diameter),
      );
    }
    await show(
      tester,
      const RefractionProgressDisplay(
        max: 1,
        value: 0.5,
        size: ProgressDisplaySize.lg,
      ),
      componentStyles: const [
        RefractionProgressDisplayStyle(
          height: 3,
          sizes: {
            ProgressDisplaySize.lg: RefractionProgressDisplayStyle(height: 20),
          },
        ),
      ],
    );
    expect(bar(tester).minHeight, 20);
  });

  testWidgets('a new value takes twice as long as a change of state', (
    tester,
  ) async {
    await show(tester, const RefractionProgressDisplay(max: 1, value: 0.4));
    expect(
      tester
          .widget<TweenAnimationBuilder<double>>(
            find.byType(TweenAnimationBuilder<double>),
          )
          .duration,
      const Duration(milliseconds: 300),
    );
  });

  testWidgets('a new value is reached in motion, unless motion is off', (
    tester,
  ) async {
    await show(tester, const RefractionProgressDisplay(max: 1, value: 0));
    await show(tester, const RefractionProgressDisplay(max: 1, value: 1));
    await tester.pump(data.motionDuration ~/ 2);
    expect(bar(tester).value, allOf(greaterThan(0), lessThan(1)));
    await tester.pumpAndSettle();
    expect(bar(tester).value, 1);

    Widget still(double value) => MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: RefractionProgressDisplay(max: 1, value: value),
    );
    await show(tester, still(0));
    await show(tester, still(1));
    await tester.pump();
    expect(bar(tester).value, 1);
  });

  testWidgets('the label and the progress are read as one', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      const RefractionProgressDisplay(max: 1, value: 0.6, label: 'Uploading'),
    );
    expect(
      tester.getSemantics(find.byType(RefractionProgressDisplay)),
      isSemantics(label: 'Uploading', value: '60%'),
    );
    await show(
      tester,
      const RefractionProgressDisplay(
        max: 1,
        value: 0.6,
        semanticLabel: 'Upload',
      ),
    );
    expect(
      tester.getSemantics(find.byType(RefractionProgressDisplay)),
      isSemantics(label: 'Upload', value: '60%'),
    );
    semantics.dispose();
  });

  group('RefractionStatsGrid', () {
    const stats = [
      RefractionStat(
        label: 'Lessons done',
        value: '18',
        color: RefractionStatColor.primary,
      ),
      RefractionStat(label: 'Days in a row', value: '7', icon: Text('*')),
      RefractionStat(label: 'Right answers', value: '94%'),
      RefractionStat(
        label: 'Mistakes that came back after a week',
        value: '3',
        color: RefractionStatColor.destructive,
      ),
    ];

    testWidgets('puts three in a row, and fewer where there is no room', (
      tester,
    ) async {
      Future<int> firstRow(double width) async {
        await show(
          tester,
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: const RefractionStatsGrid(stats: stats),
            ),
          ),
        );
        final top = tester.getTopLeft(card('18')).dy;
        return [
          for (final stat in stats)
            if (tester.getTopLeft(card(stat.value)).dy == top) stat,
        ].length;
      }

      expect(await firstRow(600), 3);
      expect(tester.getSize(card('94%')), tester.getSize(card('18')));
      expect(await firstRow(260), 2);
      expect(await firstRow(120), 1);
    });

    testWidgets('a figure and its label are read as one, without the icon', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await show(tester, const RefractionStatsGrid(stats: stats));
      expect(find.bySemanticsLabel('Progress statistics'), findsOneWidget);
      expect(find.bySemanticsLabel('7\nDays in a row'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('its own style beats the theme, and that the tokens', (
      tester,
    ) async {
      const own = Color(0xFF112233);
      const themed = Color(0xFF445566);
      const themedStyles = [
        RefractionStatsGridStyle(
          colors: {
            RefractionStatColor.defaultColor: RefractionStatsGridStyle(
              background: themed,
              borderColor: themed,
            ),
          },
        ),
      ];
      await show(tester, const RefractionStatsGrid(stats: stats));
      expect(look(tester, '7').color, data.colors.card);

      await show(
        tester,
        const RefractionStatsGrid(stats: stats),
        componentStyles: themedStyles,
      );
      expect(look(tester, '7').color, themed);
      expect(look(tester, '18').color, isNot(themed));

      await show(
        tester,
        const RefractionStatsGrid(
          stats: stats,
          style: RefractionStatsGridStyle(
            colors: {
              RefractionStatColor.defaultColor: RefractionStatsGridStyle(
                background: own,
              ),
            },
          ),
        ),
        componentStyles: themedStyles,
      );
      expect(look(tester, '7').color, own);
      expect((look(tester, '7').border! as Border).top.color, themed);

      // A plain field is for the cards of every color.
      await show(
        tester,
        const RefractionStatsGrid(
          stats: stats,
          style: RefractionStatsGridStyle(background: own),
        ),
        componentStyles: themedStyles,
      );
      expect(look(tester, '7').color, own);
      expect(look(tester, '18').color, own);
    });
  });

  group('RefractionBadgeDisplay', () {
    const badges = [
      RefractionProgressBadge(
        name: 'First week',
        description: 'Learned on seven days in a row',
        icon: Icon(Icons.local_fire_department),
        isUnlocked: true,
      ),
      RefractionProgressBadge(
        name: 'Course done',
        icon: Icon(Icons.emoji_events),
        isUnlocked: false,
      ),
    ];

    testWidgets('a badge still to be earned is faded and says so', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await show(tester, const RefractionBadgeDisplay(badges: badges));
      expect(find.text('Locked'), findsOneWidget);
      expect(
        find.ancestor(
          of: find.byIcon(Icons.emoji_events),
          matching: find.byType(Opacity),
        ),
        findsOneWidget,
      );
      expect(
        find.ancestor(
          of: find.byIcon(Icons.local_fire_department),
          matching: find.byType(Opacity),
        ),
        findsNothing,
      );
      expect(
        find.bySemanticsLabel('First week: Learned on seven days in a row'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Course done (locked)'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('its own style beats the theme, and that the tokens', (
      tester,
    ) async {
      Color? name() =>
          tester.widget<Text>(find.text('First week')).style!.color;
      const own = Color(0xFF112233);
      const themed = Color(0xFF445566);
      const themedStyles = [
        RefractionBadgeDisplayStyle(
          iconSize: 50,
          foreground: themed,
          lockedBackground: themed,
        ),
      ];
      await show(tester, const RefractionBadgeDisplay(badges: badges));
      expect(name(), data.colors.cardForeground);

      await show(
        tester,
        const RefractionBadgeDisplay(badges: badges),
        componentStyles: themedStyles,
      );
      expect(name(), themed);

      await show(
        tester,
        const RefractionBadgeDisplay(
          badges: badges,
          lockedLabel: 'Noch offen',
          style: RefractionBadgeDisplayStyle(foreground: own),
        ),
        componentStyles: themedStyles,
      );
      expect(name(), own);
      expect(find.text('Noch offen'), findsOneWidget);
      expect(look(tester, 'Course done').color, themed);
      expect(look(tester, 'First week').color, data.colors.card);
      expect(
        tester.getSize(find.byIcon(Icons.emoji_events)),
        const Size.square(50),
      );
    });
  });

  testWidgets('a parameter beats the style, then the theme, then the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    const themedStyles = [
      RefractionProgressDisplayStyle(
        color: themed,
        trackColor: themed,
        height: 3,
        labelStyle: TextStyle(color: themed),
      ),
    ];
    TextStyle label() => tester.widget<Text>(find.text('Upload')).style!;

    await show(
      tester,
      const RefractionProgressDisplay(max: 1, value: 0.5, label: 'Upload'),
    );
    expect(bar(tester).valueColor!.value, data.colors.primary);
    expect(bar(tester).minHeight, 8);
    expect(label().color, data.colors.foreground);

    await show(
      tester,
      const RefractionProgressDisplay(max: 1, value: 0.5, label: 'Upload'),
      componentStyles: themedStyles,
    );
    expect(bar(tester).valueColor!.value, themed);
    expect(bar(tester).minHeight, 3);
    expect(label().color, themed);

    await show(
      tester,
      const RefractionProgressDisplay(
        value: 0.5,
        label: 'Upload',
        style: RefractionProgressDisplayStyle(
          color: own,
          labelStyle: TextStyle(fontSize: 20),
        ),
      ),
      componentStyles: themedStyles,
    );
    expect(bar(tester).valueColor!.value, own);
    expect(bar(tester).backgroundColor, themed);
    expect(label().color, themed);
    expect(label().fontSize, 20);

    await show(
      tester,
      const RefractionProgressDisplay(
        max: 1,
        value: 0.5,
        color: Colors.green,
        style: RefractionProgressDisplayStyle(color: own),
      ),
      componentStyles: themedStyles,
    );
    expect(bar(tester).valueColor!.value, Colors.green);
  });

  expectReadableInEveryTheme(
    'progress in each shape',
    () => const Column(
      children: [
        RefractionProgressDisplay(max: 1, value: 0.6, label: 'Uploading'),
        RefractionProgressDisplay(max: 1, value: 0),
        RefractionProgressDisplay(
          max: 1,
          value: 0.45,
          label: 'Processing',
          type: ProgressDisplayType.circular,
        ),
      ],
    ),
  );

  expectReadableInEveryTheme(
    'figures and badges',
    () => Column(
      children: [
        RefractionStatsGrid(
          stats: [
            for (final color in RefractionStatColor.values)
              RefractionStat(label: color.name, value: '18', color: color),
          ],
        ),
        const RefractionBadgeDisplay(
          badges: [
            RefractionProgressBadge(
              name: 'First week',
              icon: Icon(Icons.local_fire_department),
              isUnlocked: true,
            ),
            RefractionProgressBadge(
              name: 'Course done',
              icon: Icon(Icons.emoji_events),
              isUnlocked: false,
            ),
          ],
        ),
      ],
    ),
  );

  testWidgets('max is 100 unless it is given, as on the web', (tester) async {
    await show(tester, const RefractionProgressDisplay(value: 40));
    await tester.pumpAndSettle();
    expect(bar(tester).value, 0.4);
  });

  testWidgets('the line of a circle stays inside its size', (tester) async {
    await show(
      tester,
      const RefractionProgressDisplay(
        value: 40,
        type: ProgressDisplayType.circular,
      ),
    );
    expect(
      circle(tester).strokeAlign,
      CircularProgressIndicator.strokeAlignInside,
    );
  });

  testWidgets('the figures are a named region, badges are read in order', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      const RefractionStatsGrid(
        stats: [RefractionStat(label: 'Users', value: '3')],
      ),
    );
    expect(
      tester.getSemantics(find.byType(RefractionStatsGrid)).role,
      SemanticsRole.region,
    );

    await tester.pumpWidget(
      themed(
        const RefractionBadgeDisplay(
          badges: [
            RefractionProgressBadge(
              name: 'First',
              icon: Text('a'),
              isUnlocked: true,
            ),
            RefractionProgressBadge(
              name: 'Second',
              icon: Text('b'),
              isUnlocked: true,
            ),
          ],
        ),
        direction: TextDirection.rtl,
        width: 400,
      ),
    );
    expect(
      tester.semantics
          .simulatedAccessibilityTraversal()
          .map((node) => node.label)
          .where((label) => label == 'First' || label == 'Second'),
      ['First', 'Second'],
    );
    semantics.dispose();
  });

  testWidgets('a label may be a widget, named by semanticLabel', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      const RefractionProgressDisplay(
        value: 40,
        labelChild: Text('Drawn'),
        semanticLabel: 'Lessons',
      ),
    );
    expect(find.text('Drawn'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(RefractionProgressDisplay)),
      isSemantics(label: 'Lessons', value: '40%'),
    );

    await show(
      tester,
      const RefractionProgressDisplay(value: 40, labelChild: Text('Drawn')),
    );
    expect(
      tester.getSemantics(find.byType(RefractionProgressDisplay)).label,
      'Drawn',
    );
    semantics.dispose();
  });

  testWidgets('the percentage is the value of a bar, not part of its name', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      const RefractionProgressDisplay(value: 72, label: 'Small'),
    );
    expect(
      tester.getSemantics(find.byType(RefractionProgressDisplay)),
      isSemantics(label: 'Small', value: '72%'),
    );
    semantics.dispose();
  });

  testWidgets('under reduced motion a bar is there at once', (tester) async {
    Widget still(double value) => themed(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: RefractionProgressDisplay(value: value),
      ),
    );
    await tester.pumpWidget(still(0));
    await tester.pumpWidget(still(80));
    await tester.pump();
    expect(bar(tester).value, 0.8);
  });
}
