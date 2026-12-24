import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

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
    expect(tester.getSize(find.byType(Table)).width, 400);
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
    final tall = tester.getSize(find.byType(Table)).height;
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
    expect(tester.getSize(find.byType(Table)).height, lessThan(tall));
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
    expect(tester.getSize(find.byType(Table)).width, 160);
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
      expect(scroll.position.pixels, 48);
      await tester.sendKeyEvent(
        rtl ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft,
      );
      expect(scroll.position.pixels, 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    }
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
    expect(tester.getSize(find.byType(Table)).width, 160);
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
    expect(find.semantics.byLabel('Scores'), findsOne);
    Iterable<SemanticsNode> withRole(SemanticsRole role) =>
        find.semantics.byPredicate((node) => node.role == role).evaluate();
    expect(withRole(SemanticsRole.table), hasLength(1));
    expect(withRole(SemanticsRole.row), hasLength(3));
    expect(withRole(SemanticsRole.columnHeader), hasLength(2));
    expect(find.semantics.byLabel('Name'), findsOne);
    expect(find.semantics.byLabel('Ada Lovelace'), findsOne);
    semantics.dispose();
  });

  testWidgets('takes new widths and rows', (tester) async {
    await tester.pumpWidget(
      app(const RefractionTable(columns: columns, rows: rows)),
    );
    await tester.pumpWidget(
      app(const RefractionTable(columns: columns, rows: []), width: 300),
    );
    expect(tester.getSize(find.byType(Table)).width, 300);
    expect(find.text('Ada Lovelace'), findsNothing);
  });
}
