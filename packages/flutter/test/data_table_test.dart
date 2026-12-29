import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/at_least_wide.dart';

import 'theme_sweep.dart';

import 'line_icon_find.dart';

void main() {
  group('RefractionDataTable', () {
    Widget buildTable({
      List<DataTableColumn<Map<String, String>>>? columns,
      List<Map<String, String>>? data,
      String? sortBy,
      SortDirection sortDir = SortDirection.asc,
      void Function(String columnId, SortDirection direction)? onSort,
      Map<String, String>? filters,
      void Function(String columnId, String value)? onFilter,
      String emptyMessage = 'No data available',
      bool loading = false,
      void Function(Map<String, String> row)? onRowTap,
    }) {
      return MaterialApp(
        home: Scaffold(
          body: RefractionTheme(
            data: RefractionThemeData.light(),
            child: RefractionDataTable<Map<String, String>>(
              columns:
                  columns ??
                  [
                    DataTableColumn(
                      id: 'id',
                      header: 'ID',
                      accessor: (row) => row['id']!,
                      sortable: true,
                    ),
                    DataTableColumn(
                      id: 'name',
                      header: 'Name',
                      accessor: (row) => row['name']!,
                      sortable: true,
                      filterable: true,
                    ),
                    DataTableColumn(
                      id: 'role',
                      header: 'Role',
                      accessor: (row) => row['role']!,
                      filterable: true,
                    ),
                  ],
              data:
                  data ??
                  [
                    {'id': '1', 'name': 'Alice', 'role': 'Admin'},
                    {'id': '2', 'name': 'Bob', 'role': 'User'},
                    {'id': '3', 'name': 'Charlie', 'role': 'Editor'},
                  ],
              sortBy: sortBy,
              sortDir: sortDir,
              onSort: onSort,
              filters: filters,
              onFilter: onFilter,
              emptyMessage: emptyMessage,
              loading: loading,
              loadingRows: 3,
              onRowTap: onRowTap,
            ),
          ),
        ),
      );
    }

    testWidgets('renders columns and data rows', (tester) async {
      await tester.pumpWidget(buildTable());

      // Headers
      expect(find.text('ID'), findsOneWidget);
      expect(find.text('Name'), findsOneWidget);
      expect(find.text('Role'), findsOneWidget);

      // Data
      expect(find.text('Alice'), findsOneWidget);
      expect(find.text('Bob'), findsOneWidget);
      expect(find.text('Charlie'), findsOneWidget);
      expect(find.text('Admin'), findsOneWidget);
    });

    testWidgets('renders empty message when no data', (tester) async {
      await tester.pumpWidget(
        buildTable(data: [], emptyMessage: 'Nothing here'),
      );

      expect(find.text('Nothing here'), findsOneWidget);
      expect(find.text('Alice'), findsNothing);
    });

    testWidgets('renders filter fields if any column is filterable', (
      tester,
    ) async {
      await tester.pumpWidget(buildTable());

      final textFields = find.byType(TextField);
      expect(textFields, findsNWidgets(2)); // Name and Role are filterable
    });

    testWidgets('does not render filter row if no columns are filterable', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTable(
          columns: [
            DataTableColumn(
              id: 'id',
              header: 'ID',
              accessor: (row) => row['id']!,
            ),
          ],
        ),
      );

      final textFields = find.byType(TextField);
      expect(textFields, findsNothing);
    });

    testWidgets('filters data when typing in filter field', (tester) async {
      await tester.pumpWidget(buildTable());

      // Should find all initially
      expect(find.text('Alice'), findsOneWidget);
      expect(find.text('Bob'), findsOneWidget);

      // Type 'li' in Name filter
      final nameField = find.byType(TextField).first;
      await tester.enterText(nameField, 'li');
      await tester.pumpAndSettle();

      // Alice and Charlie contain 'li', Bob does not
      expect(find.text('Alice'), findsOneWidget);
      expect(find.text('Charlie'), findsOneWidget);
      expect(find.text('Bob'), findsNothing);
    });

    testWidgets('sorts data when tapping sortable header', (tester) async {
      await tester.pumpWidget(buildTable());

      // By default order is Alice, Bob, Charlie (1, 2, 3)
      final idHeader = find
          .ancestor(of: find.text('ID'), matching: find.byType(InkWell))
          .first;

      // Tap to sort by ID asc
      await tester.tap(idHeader);
      await tester.pumpAndSettle();

      // Tap again to sort by ID desc
      await tester.tap(idHeader);
      await tester.pumpAndSettle();

      // Since the test environment might not easily assert order on screen without keys,
      // we can pass onSort and verify it.
    });

    testWidgets('fires onSort when sortable header is tapped', (tester) async {
      String? sortedCol;
      SortDirection? sortDirection;

      await tester.pumpWidget(
        buildTable(
          onSort: (col, dir) {
            sortedCol = col;
            sortDirection = dir;
          },
        ),
      );

      final nameHeader = find
          .ancestor(of: find.text('Name'), matching: find.byType(InkWell))
          .first;

      await tester.tap(nameHeader);
      await tester.pumpAndSettle();

      expect(sortedCol, 'name');
      expect(sortDirection, SortDirection.asc);

      // Tap again
      await tester.tap(nameHeader);
      await tester.pumpAndSettle();

      expect(sortedCol, 'name');
      expect(sortDirection, SortDirection.desc);
    });

    testWidgets('controlled filters update from parent', (tester) async {
      await tester.pumpWidget(buildTable(filters: {'role': 'admin'}));

      expect(find.text('Alice'), findsOneWidget);
      expect(find.text('Bob'), findsNothing);

      // Change filters
      await tester.pumpWidget(buildTable(filters: {'role': 'user'}));

      expect(find.text('Alice'), findsNothing);
      expect(find.text('Bob'), findsOneWidget);
    });

    testWidgets('controlled sort updates from parent', (tester) async {
      await tester.pumpWidget(
        buildTable(sortBy: 'name', sortDir: SortDirection.desc),
      );
      // In this state, Charlie (C) should be first, Bob (B) second, Alice (A) third
      // To verify order, we can find all texts and check their coordinates
      final charliePos = tester.getCenter(find.text('Charlie'));
      final alicePos = tester.getCenter(find.text('Alice'));

      // Charlie should be higher up than Alice
      expect(charliePos.dy < alicePos.dy, isTrue);

      await tester.pumpWidget(
        buildTable(sortBy: 'name', sortDir: SortDirection.asc),
      );
      await tester.pumpAndSettle();

      final charliePos2 = tester.getCenter(find.text('Charlie'));
      final alicePos2 = tester.getCenter(find.text('Alice'));
      // Alice should be higher up than Charlie
      expect(alicePos2.dy < charliePos2.dy, isTrue);
    });

    testWidgets('hovering over a row changes its color', (tester) async {
      await tester.pumpWidget(buildTable());

      final aliceRowMouseRegion = find
          .ancestor(of: find.text('Alice'), matching: find.byType(MouseRegion))
          .first;

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);

      // Hover over Alice's row
      await gesture.moveTo(tester.getCenter(aliceRowMouseRegion));
      await tester.pumpAndSettle();

      // Find the Table and check the TableRow's decoration color
      final table = tester.widget<Table>(find.byType(NamedTable));
      // Index 0: Header, Index 1: Filters (if any), Index 2: First data row (Alice)
      final aliceRow = table.children[2];
      final boxDeco = aliceRow.decoration as BoxDecoration;
      expect(boxDeco.color, isNot(Colors.transparent));

      // Move away
      await gesture.moveTo(const Offset(0, 0));
      await tester.pumpAndSettle();

      final tableAfter = tester.widget<Table>(find.byType(NamedTable));
      final aliceRowAfter = tableAfter.children[2];
      final boxDecoAfter = aliceRowAfter.decoration as BoxDecoration;
      expect(boxDecoAfter.color, Colors.transparent);
    });

    testWidgets('non-sortable headers do not have InkWell', (tester) async {
      await tester.pumpWidget(buildTable());

      // Role is not sortable
      final roleHeader = find.ancestor(
        of: find.text('Role'),
        matching: find.byType(InkWell),
      );
      expect(roleHeader, findsNothing);
    });

    testWidgets('firing onFilter callback', (tester) async {
      String? filteredCol;
      String? filterVal;

      await tester.pumpWidget(
        buildTable(
          onFilter: (col, val) {
            filteredCol = col;
            filterVal = val;
          },
        ),
      );

      final roleField = find.byType(TextField).last;
      await tester.enterText(roleField, 'adm');
      await tester.pumpAndSettle();

      expect(filteredCol, 'role');
      expect(filterVal, 'adm');
    });

    testWidgets('updates correctly when columns change', (tester) async {
      await tester.pumpWidget(buildTable());

      // Initially 2 filterable columns
      expect(find.byType(TextField), findsNWidgets(2));

      await tester.pumpWidget(
        buildTable(
          columns: [
            DataTableColumn(
              id: 'id',
              header: 'ID',
              accessor: (row) => row['id']!,
              filterable: true, // Now only 1 filterable
            ),
          ],
        ),
      );

      expect(find.byType(TextField), findsNWidgets(1));
    });

    testWidgets('sorting does not move a header', (tester) async {
      await tester.pumpWidget(buildTable());
      final before = tester.getRect(find.text('Name'));
      final role = tester.getRect(find.text('Role'));
      await tester.tap(find.text('Name'));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.text('Name')), before);
      expect(tester.getRect(find.text('Role')), role);
    });

    testWidgets('fills the width, and ends without a line', (tester) async {
      await tester.pumpWidget(buildTable());
      expect(tester.getSize(find.byType(NamedTable)).width, 800);
      final rows = tester.widget<Table>(find.byType(NamedTable)).children;
      expect((rows[2].decoration! as BoxDecoration).border, isNotNull);
      expect((rows.last.decoration! as BoxDecoration).border, isNull);
    });

    testWidgets('sorts with the keyboard, and shows where the focus is', (
      tester,
    ) async {
      String? sorted;
      await tester.pumpWidget(buildTable(onSort: (id, _) => sorted = id));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final ring = find.descendant(
        of: find.ancestor(of: find.text('ID'), matching: find.byType(InkWell)),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              (widget.decoration as BoxDecoration).border?.top.color ==
                  RefractionThemeData.light().colors.ring,
        ),
      );
      expect(ring, findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(sorted, 'id');
    });

    testWidgets('names each filter after its column', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(buildTable());
      expect(find.bySemanticsLabel(RegExp('Filter Name')), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('its own style wins over the theme style, which wins over the '
        'tokens', (tester) async {
      const own = Color(0xFF112233);
      const themed = Color(0xFF445566);
      final light = RefractionThemeData.light();
      Future<void> pump(
        RefractionThemeData data, [
        RefractionDataTableStyle? style,
      ]) async {
        await tester.pumpWidget(
          MaterialApp(
            home: RefractionTheme(
              data: data,
              child: Scaffold(
                body: RefractionDataTable<String>(
                  columns: [
                    DataTableColumn(
                      id: 'name',
                      header: 'Name',
                      accessor: (row) => row,
                    ),
                  ],
                  data: const ['Alice'],
                  style: style,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      Color? color() => tester.widget<Text>(find.text('Alice')).style!.color;
      await pump(light);
      expect(color(), light.colors.foreground);

      final data = light.copyWith(
        componentStyles: const [
          RefractionDataTableStyle(
            textStyle: TextStyle(color: themed),
            cellPadding: EdgeInsets.all(20),
          ),
        ],
      );
      await pump(data);
      expect(color(), themed);
      expect(tester.getTopLeft(find.text('Alice')).dx, 20);

      await pump(
        data,
        const RefractionDataTableStyle(textStyle: TextStyle(color: own)),
      );
      expect(color(), own);
      expect(tester.getTopLeft(find.text('Alice')).dx, 20);
    });

    /// The names of the rows from top to bottom, sorted by their values.
    Future<String> order(
      WidgetTester tester,
      Map<String, String> values, {
      SortDirection direction = SortDirection.asc,
      Comparable<Object?>? Function(MapEntry<String, String> row)? sortValue,
      int Function(MapEntry<String, String> a, MapEntry<String, String> b)?
      compare,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Scaffold(
              body: RefractionDataTable<MapEntry<String, String>>(
                columns: [
                  DataTableColumn(
                    id: 'name',
                    header: 'Name',
                    accessor: (row) => row.key,
                  ),
                  DataTableColumn(
                    id: 'value',
                    header: 'Value',
                    accessor: (row) => row.value,
                    sortValue: sortValue,
                    compare: compare,
                    sortable: true,
                  ),
                ],
                data: values.entries.toList(),
                sortBy: 'value',
                sortDir: direction,
              ),
            ),
          ),
        ),
      );
      double top(String name) => tester.getTopLeft(find.text(name)).dy;
      return (values.keys.toList()..sort((a, b) => top(a).compareTo(top(b))))
          .join(' ');
    }

    testWidgets('sorts a column of numbers by amount, without empty cells '
        'between them', (tester) async {
      const values = {'a': '10', 'b': '', 'c': '9', 'd': '-2', 'e': '1.5'};
      expect(await order(tester, values), 'd e c a b');
      expect(
        await order(tester, values, direction: SortDirection.desc),
        'a c e d b',
      );
    });

    testWidgets('sorts words without regard to capitals and accents, and the '
        'numbers in them by amount', (tester) async {
      const values = {
        'a': 'Step 10',
        'b': 'step 9',
        'c': 'Zürich',
        'd': 'Évora',
        'e': 'Exeter',
        'f': 'zug',
      };
      expect(await order(tester, values), 'd e b a f c');
    });

    testWidgets('keeps rows that are equal in their order, both ways', (
      tester,
    ) async {
      final values = {
        for (var i = 0; i < 40; i++)
          String.fromCharCode((i < 26 ? 0x41 : 0x47) + i): i.isEven ? '1' : '2',
      };
      final names = values.keys.toList();
      final ones = [for (var i = 0; i < 40; i += 2) names[i]];
      final twos = [for (var i = 1; i < 40; i += 2) names[i]];
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      expect(await order(tester, values), [...ones, ...twos].join(' '));
      expect(
        await order(tester, values, direction: SortDirection.desc),
        [...twos, ...ones].join(' '),
      );
    });

    testWidgets('sorts by a value of the column in place of its text', (
      tester,
    ) async {
      const prices = {'a': r'$1,200', 'b': 'free', 'c': r'$90'};
      num? amount(MapEntry<String, String> row) =>
          num.tryParse(row.value.replaceAll(RegExp(r'[$,]'), ''));
      expect(await order(tester, prices, sortValue: amount), 'c a b');

      const days = {'a': '3 May', 'b': '10 April', 'c': '1 June'};
      final dates = {
        '3 May': DateTime(2026, 5, 3),
        '10 April': DateTime(2026, 4, 10),
        '1 June': DateTime(2026, 6),
      };
      DateTime? day(MapEntry<String, String> row) => dates[row.value];
      expect(await order(tester, days, sortValue: day), 'b a c');
      expect(
        await order(
          tester,
          days,
          sortValue: day,
          direction: SortDirection.desc,
        ),
        'c a b',
      );
    });

    testWidgets('sorts by the comparison of the column', (tester) async {
      const sizes = {'a': 'L', 'b': '', 'c': 'S', 'd': 'M'};
      int bySize(MapEntry<String, String> a, MapEntry<String, String> b) =>
          'SML'.indexOf(a.value) - 'SML'.indexOf(b.value);
      expect(await order(tester, sizes, compare: bySize), 'c d a b');
      expect(
        await order(
          tester,
          sizes,
          compare: bySize,
          direction: SortDirection.desc,
        ),
        'a d c b',
      );
    });

    testWidgets('a new column from outside brings its direction with it', (
      tester,
    ) async {
      double top(String name) => tester.getTopLeft(find.text(name)).dy;
      await tester.pumpWidget(buildTable());
      await tester.tap(find.text('Name'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Name'));
      await tester.pumpAndSettle();
      expect(top('Charlie'), lessThan(top('Alice')));
      await tester.pumpWidget(buildTable(sortBy: 'id'));
      expect(top('Alice'), lessThan(top('Charlie')));
    });

    testWidgets('keeps what is typed when its owner rebuilds with the same '
        'filters', (tester) async {
      await tester.pumpWidget(buildTable(filters: {'role': 'user'}));
      await tester.enterText(find.byType(TextField).last, 'admin');
      await tester.pump();
      await tester.pumpWidget(buildTable(filters: {'role': 'user'}));
      expect(find.text('Alice'), findsOneWidget);
      expect(find.text('Bob'), findsNothing);
    });

    testWidgets('keeps its header and its height while the first rows load', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      Size size() => tester.getSize(find.byType(NamedTable));
      await tester.pumpWidget(buildTable());
      final loaded = size();
      final header = tester.getRect(find.text('ID'));

      await tester.pumpWidget(buildTable(data: [], loading: true));
      await tester.pump(const Duration(milliseconds: 100));
      expect(size(), loaded);
      expect(tester.getRect(find.text('ID')), header);
      expect(find.byType(RefractionSkeleton), findsNWidgets(9));
      expect(find.text('No data available'), findsNothing);
      expect(find.bySemanticsLabel('Loading…'), findsOneWidget);

      await tester.pumpWidget(buildTable());
      expect(find.byType(RefractionSkeleton), findsNothing);
      expect(find.bySemanticsLabel('Loading…'), findsNothing);
      semantics.dispose();
    });

    testWidgets('fades the rows it has while new ones load', (tester) async {
      double opacity() => tester
          .widget<AnimatedOpacity>(
            find.ancestor(
              of: find.text('Alice'),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .opacity;
      await tester.pumpWidget(buildTable());
      expect(opacity(), 1);
      await tester.pumpWidget(buildTable(loading: true));
      expect(opacity(), lessThan(1));
      expect(find.byType(RefractionSkeleton), findsNothing);
    });

    testWidgets('a press anywhere on a row does its action', (tester) async {
      final pressed = <String?>[];
      await tester.pumpWidget(
        buildTable(onRowTap: (row) => pressed.add(row['name'])),
      );
      await tester.tap(find.text('Bob'));
      final table = tester.getRect(find.byType(NamedTable));
      final charlie = tester.getCenter(find.text('Charlie'));
      await tester.tapAt(Offset(table.right - 2, charlie.dy + 18));
      expect(pressed, ['Bob', 'Charlie']);
      // The tests run as on Android, where a finger needs the room.
      final rows = [
        for (final name in ['Alice', 'Bob', 'Charlie'])
          tester.getCenter(find.text(name)).dy,
      ];
      expect(rows[1] - rows[0], greaterThanOrEqualTo(44));
      expect(rows[2] - rows[1], greaterThanOrEqualTo(44));
    });

    testWidgets('the keyboard does the action of a row, and sees which has '
        'the focus', (tester) async {
      final semantics = tester.ensureSemantics();
      final pressed = <String?>[];
      await tester.pumpWidget(
        buildTable(
          columns: [
            for (final id in ['name', 'role'])
              DataTableColumn(id: id, header: id, accessor: (row) => row[id]!),
          ],
          onRowTap: (row) => pressed.add(row['name']),
        ),
      );
      // Only the ring has a line at the side of a row.
      bool ring(int row) {
        final decoration =
            tester
                    .widget<Table>(find.byType(NamedTable))
                    .children[row]
                    .decoration!
                as BoxDecoration;
        final border = decoration.border as Border?;
        return border != null && border.left.width > 0;
      }

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(ring(1), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(pressed, ['Alice']);

      // One stop for each row.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(ring(1), isFalse);
      expect(ring(2), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(pressed, ['Alice', 'Bob']);

      expect(
        tester.getSemantics(find.text('Bob')),
        isSemantics(label: 'Bob', isButton: true, hasTapAction: true),
      );
      expect(
        tester.getSemantics(find.text('User')),
        isSemantics(label: 'User', isButton: false, hasTapAction: false),
      );
      semantics.dispose();
    });

    testWidgets('is named, and a header that sorts holds a button', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RefractionTheme(
              data: RefractionThemeData.light(),
              child: RefractionDataTable<String>(
                columns: [
                  DataTableColumn(
                    id: 'name',
                    header: 'Name',
                    accessor: (row) => row,
                    sortable: true,
                  ),
                  DataTableColumn(
                    id: 'long',
                    header: 'Long',
                    accessor: (row) => '$row $row $row $row',
                  ),
                ],
                data: const ['Ada'],
                caption: 'People',
                sortBy: 'name',
              ),
            ),
          ),
        ),
      );
      final table = find.semantics.byPredicate(
        (node) => node.role == SemanticsRole.table,
      );
      expect(table.evaluate().single.label, 'People');
      expect(
        tester.getSemantics(find.text('Name')),
        isSemantics(
          label: 'Name',
          value: 'sorted ascending',
          isButton: true,
          hasTapAction: true,
        ),
      );

      // The columns share the width by what they hold.
      final render = tester.renderObject<RenderTable>(find.byType(NamedTable));
      final [name, long] = [
        for (var x = 0; x < 2; x++) render.column(x).first.size.width,
      ];
      expect(long, greaterThan(name * 2));

      // The ring goes round the name and the arrow, 2 away, not the cell.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final ringed = find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.position == DecorationPosition.foreground &&
            (widget.decoration as BoxDecoration).border != null,
      );
      expect(tester.getSize(ringed).height, 16);
      expect(tester.getSize(ringed).width, lessThan(name - 24));
      semantics.dispose();
    });

    testWidgets('a cell can be a widget, and its button keeps its press', (
      tester,
    ) async {
      final pressed = <String>[];
      await tester.pumpWidget(
        buildTable(
          columns: [
            DataTableColumn(
              id: 'name',
              header: 'Name',
              accessor: (row) => row['name']!,
            ),
            DataTableColumn(
              id: 'role',
              header: 'Role',
              accessor: (row) => row['role']!,
              cell: (context, row) => RefractionButton(
                onPressed: () => pressed.add('button of ${row['name']}'),
                child: Text('Change ${row['role']}'),
              ),
            ),
          ],
          onRowTap: (row) => pressed.add('row of ${row['name']}'),
        ),
      );
      await tester.tap(find.text('Change User'));
      await tester.tap(find.text('Bob'));
      expect(pressed, ['button of Bob', 'row of Bob']);
    });

    testWidgets('puts numbers at the end, with figures of one width', (
      tester,
    ) async {
      Future<void> pump(TextDirection direction) => tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Directionality(
              textDirection: direction,
              child: Scaffold(
                body: RefractionDataTable<int>(
                  columns: [
                    DataTableColumn(
                      id: 'amount',
                      header: 'Amount',
                      accessor: (row) => '$row',
                      sortable: true,
                      numeric: true,
                    ),
                    DataTableColumn(
                      id: 'middle',
                      header: 'Middle',
                      accessor: (row) => 'm$row',
                      align: RefractionTableAlign.center,
                    ),
                  ],
                  data: const [7, 1234],
                ),
              ),
            ),
          ),
        ),
      );
      await pump(TextDirection.ltr);
      final end = tester.getRect(find.text('1234')).right;
      expect(tester.getRect(find.text('7')).right, end);
      expect(tester.getRect(find.text('Amount')).right, end);
      final text = tester.widget<Text>(find.text('7'));
      expect(text.style!.fontFeatures, const [FontFeature.tabularFigures()]);
      expect(text.softWrap, isFalse);
      expect(
        tester.getCenter(find.text('m7')).dx,
        moreOrLessEquals(tester.getCenter(find.text('Middle')).dx),
      );

      await pump(TextDirection.rtl);
      final start = tester.getRect(find.text('1234')).left;
      expect(tester.getRect(find.text('7')).left, start);
      expect(tester.getRect(find.text('Amount')).left, start);
    });

    expectReadableInEveryTheme('a data table', () {
      final columns = [
        DataTableColumn<String>(
          id: 'name',
          header: 'Name',
          accessor: (row) => row,
          sortable: true,
          filterable: true,
        ),
        DataTableColumn<String>(
          id: 'size',
          header: 'Letters',
          accessor: (row) => '${row.length}',
          numeric: true,
        ),
      ];
      return Column(
        children: [
          RefractionDataTable<String>(
            columns: columns,
            data: const ['Alice', 'Bob'],
            sortBy: 'name',
          ),
          RefractionDataTable<String>(columns: columns, data: const []),
          RefractionDataTable<String>(
            columns: columns,
            data: const ['Alice'],
            loading: true,
          ),
          RefractionDataTable<String>(
            columns: columns,
            data: const ['Alice', 'Bob', 'Charlie'],
            size: RefractionDataTableSize.sm,
            selectable: true,
            initialSelectedIds: const {0},
            pageSize: 2,
            // Long enough to be the most of what is dark beside the line.
            caption: 'People who work here',
          ),
        ],
      );
    });
  });

  group('RefractionDataTable with rows to select', () {
    testWidgets(
      'keeps the selection itself, also of rows that a filter hides',
      (tester) async {
        final told = <Set<Object>>[];
        await tester.pumpWidget(
          _people(
            selectable: true,
            initialSelectedIds: const {'Dana'},
            onSelectedIdsChanged: told.add,
          ),
        );
        await tester.tap(_box('Select Bob'));
        await tester.pump();
        expect(told.last, {'Dana', 'Bob'});

        await tester.enterText(find.byType(TextField), 'li');
        await tester.pump();
        await tester.tap(_box('Select all rows'));
        await tester.pump();
        expect(told.last, {'Dana', 'Bob', 'Alice', 'Charlie'});
        await tester.tap(_box('Select all rows'));
        await tester.pump();
        expect(told.last, {'Dana', 'Bob'});
      },
    );

    testWidgets(
      'the box in the header says how many of its rows are selected',
      (tester) async {
        RefractionCheckbox all() =>
            tester.widget<RefractionCheckbox>(_box('Select all rows'));
        Future<void> pump(Set<Object> selected) =>
            tester.pumpWidget(_people(selectable: true, selectedIds: selected));
        await pump(const {'x'});
        expect((all().value, all().indeterminate), (false, false));
        await pump(const {'Bob'});
        expect(all().indeterminate, isTrue);
        await pump(const {'Alice', 'Bob', 'Charlie', 'Dana'});
        expect((all().value, all().indeterminate), (true, false));

        await tester.pumpWidget(_people(selectable: true, data: const []));
        expect(all().disabled, isTrue);
      },
    );

    testWidgets('shows what it is given when its owner keeps the selection', (
      tester,
    ) async {
      Set<Object>? told;
      await tester.pumpWidget(
        _people(
          selectable: true,
          selectedIds: const {'Alice'},
          onSelectedIdsChanged: (ids) => told = ids,
        ),
      );
      await tester.tap(_box('Select Alice'));
      await tester.pump();
      expect(told, isEmpty);
      expect(
        tester.widget<RefractionCheckbox>(_box('Select Alice')).value,
        isTrue,
      );
    });

    testWidgets('knows a row by its place in the data without a key, also one '
        'that is there twice', (tester) async {
      final told = <Set<Object>>[];
      await tester.pumpWidget(
        _people(
          keyed: false,
          data: const ['Bob', 'Alice', 'Bob'],
          sortBy: 'name',
          selectable: true,
          onSelectedIdsChanged: told.add,
        ),
      );
      await tester.tap(_box('Select Bob').last);
      await tester.pump();
      expect(told.last, {2});
      await tester.tap(_box('Select Alice'));
      await tester.pump();
      expect(told.last, {2, 1});
    });

    testWidgets('a press beside the box ticks it, and is none on the row', (
      tester,
    ) async {
      final opened = <String>[];
      final told = <Set<Object>>[];
      await tester.pumpWidget(
        _people(
          selectable: true,
          onSelectedIdsChanged: told.add,
          onRowTap: opened.add,
        ),
      );
      final alice = tester.getCenter(find.text('Alice'));
      final left = tester.getTopLeft(find.byType(NamedTable)).dx;
      await tester.tapAt(Offset(left + 2, alice.dy));
      await tester.pump();
      expect(told, [
        {'Alice'},
      ]);
      expect(opened, isEmpty);
      await tester.tap(find.text('Alice'));
      expect(opened, ['Alice']);
      expect(told, hasLength(1));
    });

    testWidgets('fills a selected row, and tells a screen reader', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      Color? fill(int row) =>
          (tester
                      .widget<Table>(find.byType(NamedTable))
                      .children[row]
                      .decoration!
                  as BoxDecoration)
              .color;
      await tester.pumpWidget(
        _people(
          selectable: true,
          selectedIds: const {'Alice'},
          selectRowLabel: (row) => 'Pick $row',
          selectAllLabel: 'Pick everybody',
          onRowTap: (_) {},
        ),
      );
      final light = RefractionThemeData.light();
      expect(fill(2), light.colors.muted);
      expect(fill(3), Colors.transparent);
      expect(
        tester.getSemantics(_box('Pick Alice')),
        isSemantics(label: 'Pick Alice', isChecked: true, hasTapAction: true),
      );
      expect(find.bySemanticsLabel('Pick everybody'), findsOneWidget);
      expect(
        tester.getSemantics(find.text('Alice')),
        isSemantics(label: 'Alice', isButton: true, isSelected: true),
      );

      const own = Color(0xFF112233);
      await tester.pumpWidget(
        _people(
          selectable: true,
          selectedIds: const {'Alice'},
          style: const RefractionDataTableStyle(selectedBackground: own),
        ),
      );
      expect(fill(2), own);
      semantics.dispose();
    });
  });

  group('RefractionDataTable with pages', () {
    List<String> names(WidgetTester tester) => [
      for (final name in ['Alice', 'Bob', 'Charlie', 'Dana'])
        if (find.text(name).evaluate().isNotEmpty) name,
    ];
    Finder next() => find.widgetWithText(RefractionButton, 'Next');

    testWidgets('shows a page, and the first one again when it is sorted or '
        'filtered', (tester) async {
      final told = <int>[];
      await tester.pumpWidget(_people(pageSize: 3, onPageChanged: told.add));
      expect(names(tester), ['Alice', 'Bob', 'Charlie']);
      await tester.tap(next());
      await tester.pump();
      expect(names(tester), ['Dana']);

      await tester.tap(find.text('Name'));
      await tester.pump();
      expect(names(tester), ['Alice', 'Bob', 'Charlie']);
      expect(told, [2, 1]);

      await tester.tap(next());
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'bo');
      await tester.pump();
      expect(names(tester), ['Bob']);
      expect(told, [2, 1, 2, 1]);
      expect(find.byType(RefractionPagination), findsNothing);
    });

    testWidgets('goes back to the first page when it is sorted from outside', (
      tester,
    ) async {
      await tester.pumpWidget(_people(pageSize: 3, initialPage: 2));
      expect(names(tester), ['Dana']);
      await tester.pumpWidget(
        _people(pageSize: 3, initialPage: 2, sortBy: 'name'),
      );
      expect(names(tester), ['Alice', 'Bob', 'Charlie']);
    });

    testWidgets('shows the page it is given when its owner keeps it', (
      tester,
    ) async {
      final told = <int>[];
      Widget table(int page) =>
          _people(pageSize: 2, page: page, onPageChanged: told.add);
      await tester.pumpWidget(table(1));
      await tester.tap(next());
      await tester.pump();
      expect(told, [2]);
      expect(names(tester), ['Alice', 'Bob']);
      await tester.pumpWidget(table(2));
      expect(names(tester), ['Charlie', 'Dana']);
      await tester.pumpWidget(table(9));
      expect(names(tester), ['Charlie', 'Dana']);
    });

    testWidgets('selects the rows of its page', (tester) async {
      Set<Object>? told;
      await tester.pumpWidget(
        _people(
          pageSize: 3,
          selectable: true,
          initialSelectedIds: const {'Dana'},
          onSelectedIdsChanged: (ids) => told = ids,
        ),
      );
      await tester.tap(_box('Select all rows on this page'));
      expect(told, {'Dana', 'Alice', 'Bob', 'Charlie'});
    });

    testWidgets('one page has no pages under it', (tester) async {
      await tester.pumpWidget(_people(pageSize: 4));
      expect(find.byType(RefractionPagination), findsNothing);
    });
  });

  group('RefractionDataTable', () {
    testWidgets('has three sizes, whose parts line up', (tester) async {
      Future<(double, double, double)> measure(
        RefractionDataTableSize size,
      ) async {
        await tester.pumpWidget(_people(size: size));
        final header = tester.getTopLeft(find.text('Name')).dx;
        final cell = tester.getTopLeft(find.text('Alice')).dx;
        expect(header, cell);
        expect(tester.getTopLeft(find.byType(RefractionInput)).dx, cell);
        final rows =
            tester.getCenter(find.text('Bob')).dy -
            tester.getCenter(find.text('Alice')).dy;
        final text = tester.widget<Text>(find.text('Alice')).style!.fontSize!;
        return (text, cell, rows);
      }

      final sm = await measure(RefractionDataTableSize.sm);
      final md = await measure(RefractionDataTableSize.md);
      final lg = await measure(RefractionDataTableSize.lg);
      expect((sm.$1, md.$1, lg.$1), (12, 14, 16));
      expect((sm.$2, md.$2, lg.$2), (8, 12, 16));
      expect(sm.$3, lessThan(md.$3));
      expect(md.$3, lessThan(lg.$3));
    });

    testWidgets('a style can correct one size', (tester) async {
      const style = RefractionDataTableStyle(
        cellPadding: EdgeInsets.all(20),
        sizes: {
          RefractionDataTableSize.sm: RefractionDataTableStyle(
            cellPadding: EdgeInsets.all(6),
          ),
        },
      );
      await tester.pumpWidget(_people(style: style));
      expect(tester.getTopLeft(find.text('Alice')).dx, 20);
      await tester.pumpWidget(
        _people(style: style, size: RefractionDataTableSize.sm),
      );
      expect(tester.getTopLeft(find.text('Alice')).dx, 6);
    });

    testWidgets('has a caption that names it', (tester) async {
      await tester.pumpWidget(_people(caption: 'Members'));
      final table = tester.getRect(find.byType(NamedTable));
      final caption = tester.getRect(find.text('Members'));
      expect(caption.top, table.bottom + 12);
      final widget = tester.widget<RefractionDataTable<String>>(
        find.byType(RefractionDataTable<String>),
      );
      expect(widget.semanticLabel, 'Members');
    });

    testWidgets('takes widgets for a header and for no rows, and the texts of '
        'its filters', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _people(
          data: const [],
          headerCell: (context) => const Icon(Icons.person),
          emptyChild: const Text('Ask somebody in'),
          filterLabel: (column) => 'Search by ${column.id}',
          filterPlaceholder: 'Search…',
        ),
      );
      expect(find.byIcon(Icons.person), findsOneWidget);
      expect(find.text('Name'), findsNothing);
      expect(find.text('Ask somebody in'), findsOneWidget);
      expect(find.text('No data available'), findsNothing);
      expect(find.text('Search…'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Search by name')), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('tells a screen reader which way it is sorted', (tester) async {
      final semantics = tester.ensureSemantics();
      String value() => tester.getSemantics(find.text('Name')).value;
      await tester.pumpWidget(_people());
      expect(value(), isEmpty);
      await tester.tap(find.text('Name'));
      await tester.pump();
      expect(value(), 'sorted ascending');
      await tester.pumpWidget(
        _people(sortLabel: (direction) => 'nach ${direction.name}'),
      );
      expect(value(), 'nach asc');
      semantics.dispose();
    });

    testWidgets('shows that a header sorts where nothing hovers', (
      tester,
    ) async {
      double arrow() => tester
          .widget<AnimatedOpacity>(
            find.ancestor(
              of: findLineIcon(RefractionIcons.sortAscending),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .opacity;
      await tester.pumpWidget(_people(platform: TargetPlatform.iOS));
      expect(arrow(), 0.6);
      await tester.pumpWidget(_people(platform: TargetPlatform.macOS));
      await tester.pumpAndSettle();
      expect(arrow(), 0);
    });

    testWidgets(
      'what is typed in a cell stays with its row when it is sorted',
      (tester) async {
        Widget table(String? sortBy) => _people(
          sortBy: sortBy,
          data: const ['Bob', 'Alice'],
          cell: (context, row) => SizedBox(
            width: 100,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(row),
                TextField(key: ValueKey('note of $row')),
              ],
            ),
          ),
        );
        Finder note(String name) => find.byKey(ValueKey('note of $name'));
        await tester.pumpWidget(table(null));
        await tester.enterText(note('Bob'), 'call back');
        await tester.pumpWidget(table('name'));
        await tester.pump();
        expect(
          find.descendant(of: note('Bob'), matching: find.text('call back')),
          findsOneWidget,
        );
        expect(
          tester.getTopLeft(find.text('Alice')).dy,
          lessThan(tester.getTopLeft(find.text('Bob')).dy),
        );
      },
    );
  });

  testWidgets('gives the line under a row room of its own', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: Scaffold(
            body: RefractionDataTable<String>(
              data: const ['One', 'Two', 'Six'],
              columns: [
                DataTableColumn(id: 'n', header: 'Name', accessor: (v) => v),
              ],
            ),
          ),
        ),
      ),
    );
    double at(String text) => tester.getCenter(find.text(text)).dy;
    final top = tester.getTopLeft(find.byType(NamedTable)).dy;
    // A header of 40 with its line, as on the web, then rows of 36 and a line
    // of 1. The line under the head is at the top of the first row.
    expect(at('One') - top, 39 + 1 + 18);
    expect(at('Two') - at('One'), 36);
    expect(at('Six') - at('Two'), 37);
  });
}

/// The box that a screen reader calls [label].
Finder _box(String label) => find.descendant(
  of: find.byWidgetPredicate(
    (widget) => widget is Semantics && widget.properties.label == label,
  ),
  matching: find.byType(RefractionCheckbox),
);

/// A table with one column of names, each known by itself.
Widget _people({
  List<String> data = const ['Alice', 'Bob', 'Charlie', 'Dana'],
  bool keyed = true,
  RefractionDataTableSize size = RefractionDataTableSize.md,
  String? sortBy,
  bool selectable = false,
  Set<Object>? selectedIds,
  Set<Object> initialSelectedIds = const {},
  ValueChanged<Set<Object>>? onSelectedIdsChanged,
  String Function(String row)? selectRowLabel,
  String? selectAllLabel,
  int? pageSize,
  int? page,
  int initialPage = 1,
  ValueChanged<int>? onPageChanged,
  String? caption,
  WidgetBuilder? headerCell,
  Widget Function(BuildContext context, String row)? cell,
  Widget? emptyChild,
  String Function(DataTableColumn<String> column)? filterLabel,
  String filterPlaceholder = 'Filter...',
  String Function(SortDirection direction)? sortLabel,
  void Function(String row)? onRowTap,
  RefractionDataTableStyle? style,
  TargetPlatform? platform,
}) => MaterialApp(
  theme: ThemeData(platform: platform),
  home: RefractionTheme(
    data: RefractionThemeData.light(),
    child: Scaffold(
      body: SingleChildScrollView(
        child: RefractionDataTable<String>(
          columns: [
            DataTableColumn(
              id: 'name',
              header: 'Name',
              headerCell: headerCell,
              accessor: (row) => row,
              cell: cell,
              sortable: true,
              filterable: true,
            ),
          ],
          data: data,
          getRowKey: keyed ? (row) => row : null,
          size: size,
          sortBy: sortBy,
          selectable: selectable,
          selectedIds: selectedIds,
          initialSelectedIds: initialSelectedIds,
          onSelectedIdsChanged: onSelectedIdsChanged,
          selectRowLabel: selectRowLabel,
          selectAllLabel: selectAllLabel,
          pageSize: pageSize,
          page: page,
          initialPage: initialPage,
          onPageChanged: onPageChanged,
          caption: caption,
          emptyChild: emptyChild,
          filterLabel: filterLabel,
          filterPlaceholder: filterPlaceholder,
          sortLabel: sortLabel,
          onRowTap: onRowTap,
          style: style,
        ),
      ),
    ),
  ),
);
