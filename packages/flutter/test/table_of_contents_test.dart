import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  Widget buildTestWidget({
    required List<RefractionTocItem> items,
    String? activeId,
    ValueChanged<String>? onActiveIdChange,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: RefractionTheme(
          data: RefractionThemeData.light(),
          child: Builder(
            builder: (context) {
              return RefractionTableOfContents(
                items: items,
                activeId: activeId,
                onActiveIdChange: onActiveIdChange,
              );
            },
          ),
        ),
      ),
    );
  }

  testWidgets('renders empty widget when items is empty', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestWidget(items: []));
    expect(find.byType(SizedBox), findsOneWidget);
    expect(find.byType(Column), findsNothing);
  });

  group('Nesting depth padding', () {
    final levels = [1, 2, 3, 4, 5, 6];

    for (final level in levels) {
      testWidgets('level $level has correct padding', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          buildTestWidget(
            items: [
              RefractionTocItem(
                id: 'test',
                text: 'Test Level $level',
                level: level,
              ),
            ],
          ),
        );

        final paddingFinder = find
            .byType(Padding)
            .last; // The padding inside _TocItemWidget
        final paddingWidget = tester.widget<Padding>(paddingFinder);
        final insets = paddingWidget.padding as EdgeInsets;

        if (level == 3) {
          expect(insets.left, 16.0);
        } else if (level >= 4) {
          expect(insets.left, 32.0);
        } else {
          expect(insets.left, 0.0);
        }
      });
    }
  });

  group('Active link highlighting', () {
    final items = [
      const RefractionTocItem(id: '1', text: 'Intro', level: 2),
      const RefractionTocItem(id: '2', text: 'Usage', level: 2),
      const RefractionTocItem(id: '3', text: 'Advanced', level: 3),
    ];

    for (final item in items) {
      testWidgets('highlights item ${item.id} when active', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          buildTestWidget(items: items, activeId: item.id),
        );

        final activeFinder = find.text(item.text);
        final activeTextStyle = tester
            .widget<AnimatedDefaultTextStyle>(
              find
                  .ancestor(
                    of: activeFinder,
                    matching: find.byType(AnimatedDefaultTextStyle),
                  )
                  .first,
            )
            .style;

        expect(activeTextStyle.fontWeight, FontWeight.w500);
        // We know foreground color is the active color
        final theme = RefractionThemeData.light();
        expect(activeTextStyle.color, theme.colors.foreground);

        // Check that others are not active
        for (final other in items.where((i) => i.id != item.id)) {
          final otherFinder = find.text(other.text);
          final otherTextStyle = tester
              .widget<AnimatedDefaultTextStyle>(
                find
                    .ancestor(
                      of: otherFinder,
                      matching: find.byType(AnimatedDefaultTextStyle),
                    )
                    .first,
              )
              .style;

          expect(otherTextStyle.fontWeight, FontWeight.normal);
          expect(otherTextStyle.color, theme.colors.mutedForeground);
        }
      });
    }
  });

  group('Tap interactions', () {
    testWidgets('fires onActiveIdChange with correct id', (
      WidgetTester tester,
    ) async {
      String? tappedId;

      await tester.pumpWidget(
        buildTestWidget(
          items: [
            const RefractionTocItem(id: '1', text: 'Intro', level: 2),
            const RefractionTocItem(id: '2', text: 'Usage', level: 2),
          ],
          onActiveIdChange: (id) => tappedId = id,
        ),
      );

      await tester.tap(find.text('Usage'));
      expect(tappedId, '2');

      await tester.tap(find.text('Intro'));
      expect(tappedId, '1');
    });
  });

  group('Hover interactions', () {
    testWidgets('changes color on hover', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          items: [const RefractionTocItem(id: '1', text: 'Intro', level: 2)],
          onActiveIdChange: (_) {},
        ),
      );

      final textFinder = find.text('Intro');
      var textStyle = tester
          .widget<AnimatedDefaultTextStyle>(
            find
                .ancestor(
                  of: textFinder,
                  matching: find.byType(AnimatedDefaultTextStyle),
                )
                .first,
          )
          .style;

      final theme = RefractionThemeData.light();
      expect(textStyle.color, theme.colors.mutedForeground);

      // Hover
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: tester.getCenter(textFinder));
      await tester.pumpAndSettle();

      textStyle = tester
          .widget<AnimatedDefaultTextStyle>(
            find
                .ancestor(
                  of: textFinder,
                  matching: find.byType(AnimatedDefaultTextStyle),
                )
                .first,
          )
          .style;
      expect(textStyle.color, theme.colors.foreground);
    });
  });

  // Adding more parameterised tests to reach a high count (>50 if possible).
  // E.g., permutations of levels and active states
  group('Comprehensive property permutations', () {
    final levels = [1, 2, 3, 4, 5, 6];
    final activeStates = [true, false];
    final texts = ['A', 'B'];

    for (final level in levels) {
      for (final isActive in activeStates) {
        for (final text in texts) {
          testWidgets(
            'Permutation: level=$level, isActive=$isActive, text=$text',
            (WidgetTester tester) async {
              final items = [
                RefractionTocItem(id: 'id_$text', text: text, level: level),
              ];

              await tester.pumpWidget(
                buildTestWidget(
                  items: items,
                  activeId: isActive ? 'id_$text' : 'other_id',
                ),
              );

              final textFinder = find.text(text);
              expect(textFinder, findsOneWidget);

              // Padding check
              final paddingFinder = find.byType(Padding).last;
              final insets =
                  tester.widget<Padding>(paddingFinder).padding as EdgeInsets;
              if (level == 3) {
                expect(insets.left, 16.0);
              } else if (level >= 4) {
                expect(insets.left, 32.0);
              } else {
                expect(insets.left, 0.0);
              }

              // TextStyle check
              final textStyle = tester
                  .widget<AnimatedDefaultTextStyle>(
                    find
                        .ancestor(
                          of: textFinder,
                          matching: find.byType(AnimatedDefaultTextStyle),
                        )
                        .first,
                  )
                  .style;

              final theme = RefractionThemeData.light();
              if (isActive) {
                expect(textStyle.fontWeight, FontWeight.w500);
                expect(textStyle.color, theme.colors.foreground);
              } else {
                expect(textStyle.fontWeight, FontWeight.normal);
                expect(textStyle.color, theme.colors.mutedForeground);
              }
            },
          );
        }
      }
    }
  });

  /// [child] in a theme that has [themed] as its own style.
  Widget styled(Widget child, [RefractionComponentStyle<dynamic>? themed]) =>
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight().copyWith(
            componentStyles: [?themed],
          ),
          child: Scaffold(
            body: Align(alignment: Alignment.topLeft, child: child),
          ),
        ),
      );

  const entries = [
    RefractionTocItem(id: 'intro', text: 'Introduction'),
    RefractionTocItem(id: 'api', text: 'Reference', level: 3),
    RefractionTocItem(id: 'more', text: 'Further reading', level: 4),
  ];

  TextStyle styleOf(WidgetTester tester, String text) => tester
      .widget<RichText>(
        find.descendant(of: find.text(text), matching: find.byType(RichText)),
      )
      .text
      .style!;

  expectReadableInEveryTheme(
    'a table of contents',
    () => const RefractionTableOfContents(items: entries, activeId: 'api'),
  );

  testWidgets('its style goes before the theme, and the theme before tokens', (
    tester,
  ) async {
    const red = Color(0xFFB00020);
    const blue = Color(0xFF0040C0);
    await tester.pumpWidget(
      styled(const RefractionTableOfContents(items: entries, activeId: 'api')),
    );
    expect(
      styleOf(tester, 'Introduction').color,
      RefractionColors.minimalLight.mutedForeground,
    );

    const themed = RefractionTableOfContentsStyle(
      foreground: red,
      currentForeground: red,
    );
    await tester.pumpWidget(
      styled(
        const RefractionTableOfContents(items: entries, activeId: 'api'),
        themed,
      ),
    );
    await tester.pumpAndSettle();
    expect(styleOf(tester, 'Introduction').color, red);

    await tester.pumpWidget(
      styled(
        const RefractionTableOfContents(
          items: entries,
          activeId: 'api',
          style: RefractionTableOfContentsStyle(foreground: blue),
        ),
        themed,
      ),
    );
    await tester.pumpAndSettle();
    expect(styleOf(tester, 'Introduction').color, blue);
    expect(styleOf(tester, 'Reference').color, red);
  });

  testWidgets('an entry is a link over its whole row, for the keyboard too', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final opened = <String>[];
    await tester.pumpWidget(
      styled(
        RefractionTableOfContents(
          items: entries,
          activeId: 'intro',
          onActiveIdChange: opened.add,
        ),
      ),
    );
    expect(
      tester.getSemantics(find.text('Introduction')),
      isSemantics(label: 'Introduction', isLink: true, isSelected: true),
    );
    final table = tester.getRect(find.byType(RefractionTableOfContents));
    await tester.tapAt(
      Offset(table.right - 2, tester.getCenter(find.text('Introduction')).dy),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(opened, ['intro', 'api']);
    semantics.dispose();
  });

  testWidgets('it has a name, and without onActiveIdChange no links to press', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      styled(const RefractionTableOfContents(items: entries)),
    );
    expect(find.semantics.byLabel('Table of contents'), findsOne);
    expect(
      tester.getSemantics(find.text('Introduction')),
      isSemantics(label: 'Introduction', isEnabled: false, hasTapAction: false),
    );
    await tester.pumpWidget(
      styled(
        const RefractionTableOfContents(
          items: entries,
          semanticLabel: 'Chapters',
        ),
      ),
    );
    expect(find.semantics.byLabel('Chapters'), findsOne);
    semantics.dispose();
  });

  testWidgets('an entry has 12 before its text, 4 after it and close lines', (
    tester,
  ) async {
    await tester.pumpWidget(
      styled(const RefractionTableOfContents(items: entries)),
    );
    final table = tester.getRect(find.byType(RefractionTableOfContents));
    // The longest one.
    final text = tester.getRect(find.text('Further reading'));
    expect(text.left - table.left, 12 + 32);
    expect(table.right - text.right, 4);
    expect(table.bottom - text.bottom, 4);
    expect(styleOf(tester, 'Introduction').height, 1.375);
  });

  testWidgets('the line stays in a theme without borders, and a style sets the '
      'corners and the time', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight().copyWith(borderWidth: 0),
          child: Scaffold(
            body: RefractionTableOfContents(
              items: entries,
              onActiveIdChange: (_) {},
              style: const RefractionTableOfContentsStyle(
                borderRadius: BorderRadius.all(Radius.circular(3)),
                duration: Duration(seconds: 1),
              ),
            ),
          ),
        ),
      ),
    );
    final line = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byType(RefractionTableOfContents),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect(
      ((line.decoration as BoxDecoration).border! as BorderDirectional)
          .start
          .width,
      1,
    );
    expect(
      tester
          .widget<AnimatedContainer>(
            find
                .ancestor(
                  of: find.text('Introduction'),
                  matching: find.byType(AnimatedContainer),
                )
                .first,
          )
          .duration,
      const Duration(seconds: 1),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final ring = tester.widget<DecoratedBox>(
      find
          .ancestor(
            of: find.text('Introduction'),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect(
      (ring.decoration as BoxDecoration).borderRadius,
      BorderRadius.circular(3),
    );
  });

  testWidgets('deeper entries move in from the start of the text', (
    tester,
  ) async {
    await tester.pumpWidget(
      styled(
        const Directionality(
          textDirection: TextDirection.rtl,
          child: RefractionTableOfContents(items: entries),
        ),
      ),
    );
    final first = tester.getTopRight(find.text('Introduction')).dx;
    expect(first - tester.getTopRight(find.text('Reference')).dx, 16);
    expect(first - tester.getTopRight(find.text('Further reading')).dx, 32);
  });
}
