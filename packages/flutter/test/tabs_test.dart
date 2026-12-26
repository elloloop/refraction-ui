import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

final _light = RefractionThemeData.light();

Widget _app(
  Widget child, {
  RefractionThemeData? data,
  TextDirection? direction,
}) => MaterialApp(
  home: RefractionTheme(
    data: data ?? _light,
    child: Scaffold(
      body: Directionality(
        textDirection: direction ?? TextDirection.ltr,
        child: Center(child: child),
      ),
    ),
  ),
);

Widget _three({RefractionTabsStyle? style, int count = 3}) => RefractionTabs(
  style: style,
  tabs: [for (var i = 1; i <= count; i++) 'Tab $i'],
  children: [for (var i = 1; i <= count; i++) Text('Content $i')],
);

/// The box a tab is drawn in.
BoxDecoration _box(WidgetTester tester, String label) =>
    tester
            .widget<AnimatedContainer>(
              find.ancestor(
                of: find.text(label),
                matching: find.byType(AnimatedContainer),
              ),
            )
            .decoration!
        as BoxDecoration;

Decoration? _ring(WidgetTester tester, String label) => tester
    .widget<AnimatedContainer>(
      find.ancestor(
        of: find.text(label),
        matching: find.byType(AnimatedContainer),
      ),
    )
    .foregroundDecoration;

void main() {
  group('RefractionTabs Widget Tests', () {
    testWidgets('renders all tabs and initial content', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Scaffold(
              body: RefractionTabs(
                tabs: const ['Tab 1', 'Tab 2', 'Tab 3'],
                children: const [
                  Text('Content 1'),
                  Text('Content 2'),
                  Text('Content 3'),
                ],
              ),
            ),
          ),
        ),
      );

      // Verify all tabs are rendered
      expect(find.text('Tab 1'), findsOneWidget);
      expect(find.text('Tab 2'), findsOneWidget);
      expect(find.text('Tab 3'), findsOneWidget);

      // Verify initial content is visible (index 0)
      expect(find.text('Content 1'), findsOneWidget);
      expect(find.text('Content 2'), findsNothing);
    });

    testWidgets('swaps content when tab is tapped', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Scaffold(
              body: RefractionTabs(
                tabs: const ['Tab 1', 'Tab 2'],
                children: const [Text('Content 1'), Text('Content 2')],
              ),
            ),
          ),
        ),
      );

      // Tap second tab
      await tester.tap(find.text('Tab 2'));
      await tester.pumpAndSettle();

      // Verify content swapped
      expect(find.text('Content 1'), findsNothing);
      expect(find.text('Content 2'), findsOneWidget);
    });

    testWidgets('scrolls horizontally to prevent RenderFlex overflow', (
      WidgetTester tester,
    ) async {
      // Set a very narrow viewport to force overflow if no scroll view exists
      tester.view.physicalSize = const Size(200, 800);
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Scaffold(
              body: RefractionTabs(
                tabs: const [
                  'Very Long Tab Name 1',
                  'Very Long Tab Name 2',
                  'Very Long Tab Name 3',
                ],
                children: const [Text('C1'), Text('C2'), Text('C3')],
              ),
            ),
          ),
        ),
      );

      // If it throws an overflow exception, this test will fail automatically.
      expect(find.byType(SingleChildScrollView), findsOneWidget);

      // Let's scroll to the last tab to prove it works
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(-500, 0),
      );
      await tester.pumpAndSettle();

      expect(
        tester.takeException(),
        isNull,
      ); // Ensures no rendering exceptions like overflow were thrown

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    });
  });
  group('RefractionTabs', () {
    testWidgets('Tab stops at the chosen tab, and the arrow keys, Home and End '
        'change it', (tester) async {
      await tester.pumpWidget(_app(_three()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_ring(tester, 'Tab 1'), isNotNull);
      expect(_ring(tester, 'Tab 2'), isNull);

      for (final (key, shown) in [
        (LogicalKeyboardKey.arrowRight, 'Content 2'),
        (LogicalKeyboardKey.end, 'Content 3'),
        (LogicalKeyboardKey.arrowRight, 'Content 1'),
        (LogicalKeyboardKey.arrowLeft, 'Content 3'),
        (LogicalKeyboardKey.home, 'Content 1'),
      ]) {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
        expect(find.text(shown), findsOneWidget);
      }
      expect(_ring(tester, 'Tab 1'), isNotNull);
    });

    testWidgets('an arrow key goes the way it points from right to left too', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_three(), direction: TextDirection.rtl));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(find.text('Content 2'), findsOneWidget);
    });

    testWidgets('a press shows no focus ring, and the arrow keys go on from '
        'it', (tester) async {
      await tester.pumpWidget(_app(_three()));
      await tester.tap(find.text('Tab 2'), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(_ring(tester, 'Tab 2'), isNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(find.text('Content 3'), findsOneWidget);
      expect(_ring(tester, 'Tab 3'), isNotNull);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('a screen reader hears tabs, the chosen one and the panel', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(_three()));
      expect(
        tester.getSemantics(find.text('Tab 1')),
        isSemantics(
          label: 'Tab 1',
          role: SemanticsRole.tab,
          isSelected: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.text('Tab 2')),
        isSemantics(
          label: 'Tab 2',
          role: SemanticsRole.tab,
          isSelected: false,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.text('Content 1')),
        isSemantics(role: SemanticsRole.tabPanel, label: 'Content 1'),
      );
      handle.dispose();
    });

    testWidgets('no tab moves when another is chosen', (tester) async {
      await tester.pumpWidget(_app(_three()));
      final before = [
        for (var i = 1; i <= 3; i++) tester.getRect(find.text('Tab $i')),
      ];
      await tester.tap(find.text('Tab 2'));
      await tester.pumpAndSettle();
      expect([
        for (var i = 1; i <= 3; i++) tester.getRect(find.text('Tab $i')),
      ], before);
    });

    testWidgets('a tab lights up under the pointer', (tester) async {
      await tester.pumpWidget(_app(_three()));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('Tab 2')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.text('Tab 2')).style!.color,
        _light.colors.foreground,
      );
      expect(_box(tester, 'Tab 2').color!.a, greaterThan(0));
      expect(_box(tester, 'Tab 3').color!.a, 0);
    });

    testWidgets('it goes on to the last tab when the open one is gone', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_three()));
      await tester.tap(find.text('Tab 3'));
      await tester.pumpAndSettle();
      await tester.pumpWidget(_app(_three(count: 2)));
      await tester.pumpAndSettle();
      expect(find.text('Content 2'), findsOneWidget);
    });

    testWidgets('its own style wins over the theme, and the theme over the '
        'tokens', (tester) async {
      Future<(Color?, double)> look(
        List<RefractionComponentStyle<dynamic>> themed, [
        RefractionTabsStyle? own,
      ]) async {
        await tester.pumpWidget(
          _app(
            _three(style: own),
            data: _light.copyWith(componentStyles: themed),
          ),
        );
        await tester.pumpAndSettle();
        return (
          _box(tester, 'Tab 1').color,
          tester
              .getSize(
                find.ancestor(
                  of: find.text('Tab 1'),
                  matching: find.byType(AnimatedContainer),
                ),
              )
              .height,
        );
      }

      expect(await look(const []), (_light.colors.background, 32.0));
      const themed = <RefractionComponentStyle<dynamic>>[
        RefractionTabsStyle(
          selectedBackground: Color(0xFF112233),
          tabHeight: 40,
        ),
      ];
      expect(await look(themed), (const Color(0xFF112233), 40.0));
      expect(
        await look(
          themed,
          const RefractionTabsStyle(selectedBackground: Color(0xFF445566)),
        ),
        (const Color(0xFF445566), 40.0),
      );
    });

    expectReadableInEveryTheme(
      'a bar of tabs',
      () => RefractionTabs(
        initialIndex: 1,
        tabs: const ['Overview', 'Members', 'Billing'],
        children: const [Text('One'), Text('Two'), Text('Three')],
      ),
    );
  });
}
