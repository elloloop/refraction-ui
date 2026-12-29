import 'dart:ui' show Tristate;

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
      // The panel is named by its tab and holds what is shown.
      final panel = find.semantics.byPredicate(
        (node) => node.role == SemanticsRole.tabPanel,
      );
      expect(panel, findsOne);
      expect(panel.evaluate().single.label, 'Tab 1');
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

    testWidgets('the chosen tab is lighter than its track in every theme', (
      tester,
    ) async {
      for (final MapEntry(key: name, value: data) in themeSweep.entries) {
        await tester.pumpWidget(_app(_three(), data: data));
        await tester.pumpAndSettle();
        expect(
          _box(tester, 'Tab 1').color!.computeLuminance(),
          greaterThan(data.colors.muted.computeLuminance()),
          reason: name,
        );
      }
    });

    testWidgets('in a dark theme the chosen tab follows a track of its own '
        'colour', (tester) async {
      await tester.pumpWidget(
        _app(
          _three(style: const RefractionTabsStyle(background: Colors.black)),
          data: RefractionThemeData.dark(),
        ),
      );
      final fill = _box(tester, 'Tab 1').color!;
      for (final part in [fill.r, fill.g, fill.b]) {
        expect(part, moreOrLessEquals(0.14, epsilon: 0.01));
      }
    });

    testWidgets('selectedIndex holds the choice, and onChanged tells of a new '
        'one', (tester) async {
      final told = <int>[];
      RefractionTabs tabs(int index) => RefractionTabs(
        selectedIndex: index,
        onChanged: told.add,
        tabs: const ['Tab 1', 'Tab 2'],
        children: const [Text('Content 1'), Text('Content 2')],
      );
      await tester.pumpWidget(_app(tabs(0)));
      await tester.tap(find.text('Tab 2'));
      await tester.pumpAndSettle();
      expect(told, [1]);
      expect(find.text('Content 1'), findsOneWidget);

      await tester.pumpWidget(_app(tabs(1)));
      await tester.pumpAndSettle();
      expect(find.text('Content 2'), findsOneWidget);
    });

    testWidgets('it tells of a new choice that it holds itself', (
      tester,
    ) async {
      final told = <int>[];
      await tester.pumpWidget(
        _app(
          RefractionTabs(
            onChanged: told.add,
            tabs: const ['Tab 1', 'Tab 2'],
            children: const [Text('Content 1'), Text('Content 2')],
          ),
        ),
      );
      await tester.tap(find.text('Tab 2'));
      await tester.pumpAndSettle();
      expect(told, [1]);
      expect(find.text('Content 2'), findsOneWidget);
    });

    group('with items', () {
      Widget items({Axis orientation = Axis.horizontal}) =>
          RefractionTabs.items(
            orientation: orientation,
            items: const [
              RefractionTabItem(
                label: 'Tab 1',
                icon: Icon(Icons.person),
                child: Text('Content 1'),
              ),
              RefractionTabItem(
                label: 'Tab 2',
                enabled: false,
                child: Text('Content 2'),
              ),
              RefractionTabItem(label: 'Third tab', child: Text('Content 3')),
            ],
          );

      testWidgets(
        'a disabled tab is faded, takes no press and is passed over',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_app(items()));
          await tester.tap(find.text('Tab 2'));
          await tester.pumpAndSettle();
          expect(find.text('Content 1'), findsOneWidget);
          expect(
            tester.getSemantics(find.text('Tab 2')),
            isSemantics(
              label: 'Tab 2',
              role: SemanticsRole.tab,
              hasEnabledState: true,
              isEnabled: false,
            ),
          );
          expect(
            tester
                .widget<Opacity>(
                  find.ancestor(
                    of: find.text('Tab 2'),
                    matching: find.byType(Opacity),
                  ),
                )
                .opacity,
            _light.disabledOpacity,
          );

          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
          await tester.pumpAndSettle();
          expect(find.text('Content 3'), findsOneWidget);
          handle.dispose();
        },
      );

      testWidgets('an icon stands before the name in its colour', (
        tester,
      ) async {
        await tester.pumpWidget(_app(items()));
        expect(tester.getSize(find.byIcon(Icons.person)).height, 16);
        expect(
          IconTheme.of(tester.element(find.byIcon(Icons.person))).color,
          _light.colors.foreground,
        );
        expect(
          tester.getTopLeft(find.text('Tab 1')).dx -
              tester.getTopRight(find.byIcon(Icons.person)).dx,
          6,
        );
      });

      testWidgets('vertical tabs stand under each other beside the panel, '
          'as wide as the longest', (tester) async {
        await tester.pumpWidget(_app(items(orientation: Axis.vertical)));
        Rect box(String label) => tester.getRect(
          find.ancestor(
            of: find.text(label),
            matching: find.byType(AnimatedContainer),
          ),
        );
        expect(box('Third tab').top, box('Tab 2').bottom + _light.spacingXs);
        expect(box('Tab 1').width, box('Third tab').width);
        expect(
          tester.getTopLeft(find.text('Content 1')).dx,
          greaterThan(box('Tab 1').right),
        );
      });

      testWidgets('the arrow keys go along the tabs only', (tester) async {
        await tester.pumpWidget(_app(items(orientation: Axis.vertical)));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        expect(find.text('Content 1'), findsOneWidget);
        // Outside a browser that arrow may have gone on to the panel.
        await tester.tap(find.text('Tab 1'));
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(find.text('Content 3'), findsOneWidget);

        await tester.pumpWidget(_app(_three()));
        await tester.pumpAndSettle();
        final open = find.textContaining('Content');
        final before = tester.widget<Text>(open).data;
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(tester.widget<Text>(open).data, before);
      });
    });

    testWidgets('its style sets the corners of a tab and the room above the '
        'tabs', (tester) async {
      await tester.pumpWidget(
        _app(
          _three(
            style: RefractionTabsStyle(
              tabBorderRadius: BorderRadius.circular(3),
              verticalPadding: 0,
            ),
          ),
        ),
      );
      expect(_box(tester, 'Tab 1').borderRadius, BorderRadius.circular(3));
      final track = find
          .ancestor(
            of: find.byType(SingleChildScrollView),
            matching: find.byType(Container),
          )
          .first;
      expect(tester.getSize(track).height, 32);
    });

    expectReadableInEveryTheme(
      'a list of tabs beside its panel',
      () => RefractionTabs.items(
        orientation: Axis.vertical,
        items: const [
          RefractionTabItem(label: 'Overview', child: Text('One')),
          RefractionTabItem(label: 'Members', child: Text('Two')),
        ],
      ),
    );

    expectReadableInEveryTheme(
      'a bar of tabs',
      () => RefractionTabs(
        initialIndex: 1,
        tabs: const ['Overview', 'Members', 'Billing'],
        children: const [Text('One'), Text('Two'), Text('Three')],
      ),
    );
  });

  group('RefractionTabs as on the web', () {
    testWidgets('each tab has its own panel state', (tester) async {
      await tester.pumpWidget(
        _app(
          RefractionTabs(
            tabs: const ['One', 'Two'],
            children: const [TextField(), TextField()],
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'typed in one');
      await tester.tap(find.text('Two'));
      await tester.pumpAndSettle();
      expect(find.text('typed in one'), findsNothing);
    });

    testWidgets('Tab goes from the chosen tab to the panel', (tester) async {
      await tester.pumpWidget(_app(_three()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final panel = find.semantics.byPredicate(
        (node) => node.role == SemanticsRole.tabPanel,
      );
      final data = panel.evaluate().single.getSemanticsData();
      expect(data.flagsCollection.isFocused, Tristate.isTrue);
      expect(data.label, 'Tab 1');
    });

    testWidgets('only the tab stop is focusable to a screen reader', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_app(_three()));
      SemanticsData tab(String name) =>
          tester.getSemantics(find.text(name)).getSemanticsData();
      expect(tab('Tab 1').flagsCollection.isFocused, isNot(Tristate.none));
      expect(tab('Tab 2').flagsCollection.isFocused, Tristate.none);
      semantics.dispose();
    });

    testWidgets('starts on the first tab that can be chosen', (tester) async {
      await tester.pumpWidget(
        _app(
          const RefractionTabs.items(
            items: [
              RefractionTabItem(
                label: 'Off',
                enabled: false,
                child: Text('off'),
              ),
              RefractionTabItem(label: 'On', child: Text('on')),
            ],
          ),
        ),
      );
      expect(find.text('on'), findsOneWidget);
    });

    testWidgets('a tab is as wide as its words, padding and outline', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_three()));
      final words = tester.getSize(find.text('Tab 1')).width;
      final tab = tester.getSize(
        find.ancestor(
          of: find.text('Tab 1'),
          matching: find.byType(AnimatedContainer),
        ),
      );
      expect(tab.width, words + 2 * (12 + 1));
    });

    testWidgets('a count stands after the name and is read with it', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          const RefractionTabs.items(
            items: [
              RefractionTabItem(
                label: 'Inbox',
                trailing: Text('3'),
                child: Text('mail'),
              ),
            ],
          ),
        ),
      );
      expect(
        tester.getTopLeft(find.text('3')).dx,
        greaterThan(tester.getTopRight(find.text('Inbox')).dx),
      );
      expect(
        tester.getSemantics(find.text('Inbox')).getSemanticsData().label,
        'Inbox\n3',
      );
      semantics.dispose();
    });
  });

  testWidgets('the panel is as wide as the room there is', (tester) async {
    await tester.pumpWidget(
      _app(RefractionTabs(tabs: const ['One'], children: const [Text('1')])),
    );
    final panel = find
        .ancestor(of: find.text('1'), matching: find.byType(DecoratedBox))
        .first;
    expect(
      tester.getSize(panel).width,
      tester.getSize(find.byType(RefractionTabs)).width,
    );
    expect(tester.getSize(panel).width, greaterThan(100));
  });
}
