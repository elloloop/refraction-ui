import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/at_least_wide.dart';

import 'theme_sweep.dart';

void main() {
  const columns = [
    RefractionTableColumn(label: 'Name'),
    RefractionTableColumn(
      label: 'Score',
      numeric: true,
      align: RefractionTableAlign.end,
    ),
  ];
  const rows = [
    RefractionTableRow(cells: [Text('Ada Lovelace'), Text('98')]),
    RefractionTableRow(cells: [Text('Alan Turing'), Text('87')]),
  ];

  Widget app(
    Widget child, {
    TextDirection direction = TextDirection.ltr,
    double width = 400,
    double textScale = 1,
  }) => MaterialApp(
    home: RefractionTheme(
      data: RefractionThemeData.minimalLight(),
      child: Directionality(
        textDirection: direction,
        child: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: Scaffold(
              body: SingleChildScrollView(
                child: Center(
                  child: SizedBox(width: width, child: child),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  final table = find.byType(RefractionTable);

  testWidgets('fills the width and aligns each column', (tester) async {
    await tester.pumpWidget(
      app(const RefractionTable(columns: columns, rows: rows)),
    );
    expect(tester.getSize(find.byType(NamedTable)).width, 400);
    final box = tester.getRect(table);
    expect(tester.getRect(find.text('Name')).left, box.left + 12);
    expect(tester.getRect(find.text('98')).right, box.right - 12);
  });

  testWidgets('mirrors in right-to-left', (tester) async {
    await tester.pumpWidget(
      app(
        const RefractionTable(columns: columns, rows: rows),
        direction: TextDirection.rtl,
      ),
    );
    final box = tester.getRect(table);
    expect(tester.getRect(find.text('Name')).right, box.right - 12);
    expect(tester.getRect(find.text('98')).left, box.left + 12);
  });

  testWidgets('has tighter cells and capital headers on request', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(const RefractionTable(columns: columns, rows: rows)),
    );
    final tall = tester.getSize(find.byType(NamedTable)).height;
    await tester.pumpWidget(
      app(
        const RefractionTable(
          columns: columns,
          rows: rows,
          density: RefractionTableDensity.compact,
          headTone: RefractionTableHeadTone.eyebrow,
          caption: 'Scores',
        ),
      ),
    );
    expect(tester.getSize(find.byType(NamedTable)).height, lessThan(tall));
    expect(find.text('NAME'), findsOneWidget);
    expect(find.text('Scores'), findsOneWidget);
  });

  testWidgets('holds controls that work, and a header of its own', (
    tester,
  ) async {
    var presses = 0;
    await tester.pumpWidget(
      app(
        RefractionTable(
          columns: const [
            RefractionTableColumn(label: 'Pick', header: Icon(Icons.check)),
          ],
          rows: [
            RefractionTableRow(
              key: const ValueKey(1),
              cells: [
                TextButton(
                  onPressed: () => presses++,
                  child: const Text('Open'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    expect(presses, 1);
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.text('Pick'), findsNothing);
  });

  testWidgets('wraps text before it scrolls', (tester) async {
    await tester.pumpWidget(
      app(
        const RefractionTable(
          columns: [RefractionTableColumn(label: 'Note')],
          rows: [
            RefractionTableRow(
              cells: [Text('a long note that needs more than one line here')],
            ),
          ],
        ),
        width: 160,
      ),
    );
    expect(tester.getSize(find.byType(NamedTable)).width, 160);
    expect(tester.takeException(), isNull);
  });

  testWidgets('scrolls with the arrow keys when it cannot fit', (tester) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        app(
          const RefractionTable(columns: columns, rows: rows),
          direction: direction,
          width: 120,
          textScale: 2,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final scroll = tester.state<ScrollableState>(
        find.descendant(of: table, matching: find.byType(Scrollable)),
      );
      expect(scroll.position.maxScrollExtent, greaterThan(0));
      if (FocusManager.instance.primaryFocus?.debugLabel !=
          'KeyboardScrollRegion') {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      final rtl = direction == TextDirection.rtl;
      scroll.position.jumpTo(0);
      await tester.sendKeyEvent(
        rtl ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight,
      );
      expect(scroll.position.pixels, 40);
      await tester.sendKeyEvent(
        rtl ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft,
      );
      expect(scroll.position.pixels, 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    }
  });

  testWidgets('its ring is the theme\'s, or the colour of a style', (
    tester,
  ) async {
    Future<Border?> ring([RefractionTableStyle? style]) async {
      await tester.pumpWidget(
        app(
          RefractionTable(columns: columns, rows: rows, style: style),
          width: 120,
          textScale: 2,
        ),
      );
      await tester.pumpAndSettle();
      if (FocusManager.instance.primaryFocus?.debugLabel !=
          'KeyboardScrollRegion') {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: table,
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is DecoratedBox &&
                    widget.position == DecorationPosition.foreground,
              ),
            )
            .first,
      );
      return (box.decoration as BoxDecoration).border as Border?;
    }

    final theme = RefractionThemeData.minimalLight();
    expect((await ring())!.top.color, theme.colors.ring);
    expect((await ring())!.top.width, theme.focusRingWidth);
    const own = Color(0xFF112233);
    expect(
      (await ring(const RefractionTableStyle(focusRingColor: own)))!.top.color,
      own,
    );
  });

  testWidgets('does not take focus when everything fits', (tester) async {
    await tester.pumpWidget(
      app(const RefractionTable(columns: columns, rows: rows)),
    );
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(
      FocusManager.instance.primaryFocus?.debugLabel,
      isNot('KeyboardScrollRegion'),
    );
  });

  testWidgets('fits a fixed table to the width', (tester) async {
    await tester.pumpWidget(
      app(
        const RefractionTable(
          fixed: true,
          columns: [
            RefractionTableColumn(label: 'a', width: FixedColumnWidth(60)),
            RefractionTableColumn(label: 'b'),
          ],
          rows: [
            RefractionTableRow(
              cells: [Text('x'), Text('yyyyyyyyyyyyyyyyyyyy')],
            ),
          ],
        ),
        width: 160,
      ),
    );
    expect(tester.getSize(find.byType(NamedTable)).width, 160);
    expect(
      find.descendant(of: table, matching: find.byType(Scrollable)),
      findsNothing,
    );
  });

  testWidgets('is a named table of headers and cells', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      app(
        const RefractionTable(
          columns: columns,
          rows: rows,
          headTone: RefractionTableHeadTone.eyebrow,
          semanticLabel: 'Scores',
        ),
      ),
    );
    // The table, and the region that takes the focus while it can scroll.
    expect(find.semantics.byLabel('Scores'), findsWidgets);
    Iterable<SemanticsNode> withRole(SemanticsRole role) =>
        find.semantics.byPredicate((node) => node.role == role).evaluate();
    expect(withRole(SemanticsRole.table), hasLength(1));
    expect(withRole(SemanticsRole.row), hasLength(3));
    expect(withRole(SemanticsRole.columnHeader), hasLength(2));
    expect(find.semantics.byLabel('Name'), findsOne);
    expect(find.semantics.byLabel('Ada Lovelace'), findsOne);
    semantics.dispose();
  });

  testWidgets('a table without a name is called nothing', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      app(const RefractionTable(columns: columns, rows: rows)),
    );
    expect(find.semantics.byLabel('Table'), findsNothing);
    final table = find.semantics.byPredicate(
      (node) => node.role == SemanticsRole.table,
    );
    expect(table.evaluate().single.label, isEmpty);
    semantics.dispose();
  });

  testWidgets('names the table itself by its caption', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final fixed in [false, true]) {
      await tester.pumpWidget(
        app(
          RefractionTable(
            columns: columns,
            rows: rows,
            fixed: fixed,
            caption: 'Balances',
          ),
        ),
      );
      final named = find.semantics.byPredicate(
        (node) => node.role == SemanticsRole.table,
      );
      expect(named.evaluate().single.label, 'Balances');
      // Nothing around the table takes the name too: it is said once.
      expect(
        find.semantics.byPredicate(
          (node) =>
              node.label == 'Balances' && node.role != SemanticsRole.table,
        ),
        findsOne,
      );
    }
    semantics.dispose();
  });

  testWidgets('shares the width in proportion to what columns hold', (
    tester,
  ) async {
    const long = [
      RefractionTableRow(cells: [Text('mmmm mmmm mmmm mmmm mmmm'), Text('mm')]),
    ];
    Future<List<double>> widths(double width) async {
      await tester.pumpWidget(
        app(
          const RefractionTable(columns: columns, rows: long),
          width: width,
        ),
      );
      final render = tester.renderObject<RenderTable>(find.byType(NamedTable));
      return [for (var x = 0; x < 2; x++) render.column(x).last.size.width];
    }

    // What each column holds on one line, and at the least.
    await widths(600);
    final cells = tester.renderObject<RenderTable>(find.byType(NamedTable));
    double widest(int x, double Function(RenderBox) of) =>
        cells.column(x).map(of).reduce(math.max);
    final most = [
      for (var x = 0; x < 2; x++)
        widest(x, (c) => c.getMaxIntrinsicWidth(double.infinity)),
    ];
    final least = [
      for (var x = 0; x < 2; x++)
        widest(x, (c) => c.getMinIntrinsicWidth(double.infinity)),
    ];

    final wide = await widths(600);
    expect(wide[0], moreOrLessEquals(600 * most[0] / (most[0] + most[1])));

    final between = (most[0] + most[1] + least[0] + least[1]) / 2;
    final narrow = await widths(between);
    expect(narrow[0], moreOrLessEquals((most[0] + least[0]) / 2));
    expect(narrow[1], moreOrLessEquals((most[1] + least[1]) / 2));
  });

  testWidgets('presses a row', (tester) async {
    var pressed = 0;
    await tester.pumpWidget(
      app(
        RefractionTable(
          columns: columns,
          rows: [
            RefractionTableRow(
              cells: const [Text('Ada'), Text('98')],
              onTap: () => pressed++,
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('98'));
    expect(pressed, 1);
  });

  testWidgets('sets text on the lines and spacing of the web', (tester) async {
    await tester.pumpWidget(
      app(
        const RefractionTable(
          columns: columns,
          rows: rows,
          headTone: RefractionTableHeadTone.eyebrow,
        ),
      ),
    );
    expect(tester.getSize(find.text('98')).height, 20);
    final head = DefaultTextStyle.of(tester.element(find.text('NAME'))).style;
    expect(head.letterSpacing, moreOrLessEquals(0.55));
    expect(head.fontSize! * head.height!, moreOrLessEquals(44 / 3));
  });

  testWidgets('fills a row that is selected, and says so', (tester) async {
    final semantics = tester.ensureSemantics();
    final colors = RefractionThemeData.minimalLight().colors;
    Future<List<BoxDecoration?>> show(
      Set<String> chosen, {
      RefractionTableStyle? style,
    }) async {
      await tester.pumpWidget(
        app(
          RefractionTable(
            columns: columns,
            rows: [
              for (final (name, score) in [('Ada', '98'), ('Alan', '87')])
                RefractionTableRow(
                  key: ValueKey(name),
                  selected: chosen.contains(name),
                  cells: [
                    Checkbox(value: chosen.contains(name), onChanged: (_) {}),
                    Text(score),
                  ],
                ),
            ],
            style: style,
          ),
        ),
      );
      final [_, ada, alan] = tester
          .widget<Table>(find.byType(NamedTable))
          .children;
      return [
        ada.decoration as BoxDecoration?,
        alan.decoration as BoxDecoration?,
      ];
    }

    var [ada, alan] = await show({});
    expect(ada!.color, isNull);
    expect(alan, isNull);
    expect(tester.getSemantics(find.text('87')), isSemantics(label: '87'));
    final box = tester.state(find.byType(Checkbox).last);

    [ada, alan] = await show({'Alan'});
    expect(ada!.color, isNull);
    expect(alan!.color, colors.muted);
    // The last row has no line below it, selected or not.
    expect(alan.border, isNull);
    expect(
      tester.getSemantics(find.text('87')),
      isSemantics(label: '87', value: 'Selected'),
    );
    // The box that selects it is still the same one, so it keeps its focus.
    expect(tester.state(find.byType(Checkbox).last), same(box));

    const own = Color(0xFF112233);
    [ada, alan] = await show({
      'Ada',
    }, style: const RefractionTableStyle(selectedBackground: own));
    expect(ada!.color, own);
    expect(ada.border, isNotNull);
    expect(alan, isNull);
    semantics.dispose();
  });

  testWidgets('takes new widths and rows', (tester) async {
    await tester.pumpWidget(
      app(const RefractionTable(columns: columns, rows: rows)),
    );
    await tester.pumpWidget(
      app(const RefractionTable(columns: columns, rows: []), width: 300),
    );
    expect(tester.getSize(find.byType(NamedTable)).width, 300);
    expect(find.text('Ada Lovelace'), findsNothing);
  });

  testWidgets('its own style wins over the theme style, which wins over the '
      'tokens', (tester) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    final light = RefractionThemeData.minimalLight();
    Future<BoxDecoration> head(
      RefractionThemeData data, {
      RefractionTableStyle? style,
      RefractionTableDensity density = RefractionTableDensity.standard,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: data,
            child: Scaffold(
              body: RefractionTable(
                columns: columns,
                rows: rows,
                density: density,
                style: style,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester
              .widget<Table>(find.byType(NamedTable))
              .children
              .first
              .decoration!
          as BoxDecoration;
    }

    expect((await head(light)).color, light.colors.surfaceSubtle);
    expect(
      tester.widget<Table>(find.byType(NamedTable)).children.last.decoration,
      isNull,
    );

    final data = light.copyWith(
      componentStyles: const [
        RefractionTableStyle(
          headBackground: themed,
          borderWidth: 3,
          cellPadding: EdgeInsets.all(20),
          densities: {
            RefractionTableDensity.compact: RefractionTableStyle(
              cellPadding: EdgeInsets.all(2),
            ),
          },
        ),
      ],
    );
    expect((await head(data)).color, themed);
    expect(tester.getTopLeft(find.text('Ada Lovelace')).dx, 20);
    await head(data, density: RefractionTableDensity.compact);
    expect(tester.getTopLeft(find.text('Ada Lovelace')).dx, 2);

    final box = await head(
      data,
      style: const RefractionTableStyle(headBackground: own),
    );
    expect(box.color, own);
    // The line under the head is at the top of the first row.
    final first =
        tester.widget<Table>(find.byType(NamedTable)).children[1].decoration!
            as BoxDecoration;
    expect(first.border!.top.width, 3);
  });

  testWidgets('the caption is in the middle, or where a style puts it', (
    tester,
  ) async {
    Future<TextAlign?> align(
      RefractionThemeData data, [
      RefractionTableStyle? style,
    ]) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: data,
            child: Scaffold(
              body: RefractionTable(
                columns: columns,
                rows: rows,
                caption: 'Scores',
                style: style,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.widget<Text>(find.text('Scores')).textAlign;
    }

    final data = RefractionThemeData.light();
    expect(await align(data), TextAlign.center);
    final branded = data.copyWith(
      componentStyles: const [
        RefractionTableStyle(captionAlign: RefractionTableAlign.start),
      ],
    );
    expect(await align(branded), TextAlign.start);
    expect(
      await align(
        branded,
        const RefractionTableStyle(captionAlign: RefractionTableAlign.end),
      ),
      TextAlign.end,
    );
  });

  expectReadableInEveryTheme(
    'a table',
    () => const Column(
      children: [
        RefractionTable(columns: columns, rows: rows, caption: 'Scores'),
        SizedBox(height: 24),
        RefractionTable(
          columns: columns,
          rows: rows,
          density: RefractionTableDensity.compact,
          headTone: RefractionTableHeadTone.eyebrow,
        ),
        SizedBox(height: 24),
        RefractionTable(
          columns: columns,
          rows: [
            RefractionTableRow(
              selected: true,
              cells: [Text('Grace Hopper'), Text('91')],
            ),
          ],
        ),
      ],
    ),
  );

  testWidgets('gives the line under a row room of its own', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: const Scaffold(
            body: RefractionTable(
              columns: [RefractionTableColumn(label: 'Name')],
              rows: [
                RefractionTableRow(cells: [Text('One')]),
                RefractionTableRow(cells: [Text('Two')]),
                RefractionTableRow(cells: [Text('Three')]),
              ],
            ),
          ),
        ),
      ),
    );
    double at(String text) => tester.getCenter(find.text(text)).dy;
    final top = tester.getTopLeft(find.byType(RefractionTable)).dy;
    // A header of 36, then rows of 40 and a line of 1. The line under the head
    // is at the top of the first row.
    expect(at('One') - top, 36 + 1 + 20);
    expect(at('Two') - at('One'), 40);
    expect(at('Three') - at('Two'), 41);
  });

  testWidgets('a head with no rows keeps its line under it', (tester) async {
    await tester.pumpWidget(
      app(const RefractionTable(columns: columns, rows: [])),
    );
    final head =
        tester
                .widget<Table>(find.byType(NamedTable))
                .children
                .single
                .decoration!
            as BoxDecoration;
    expect(head.border!.bottom.width, greaterThan(0));
    expect(tester.getSize(find.byType(NamedTable)).height, 36 + 1);
  });
}
