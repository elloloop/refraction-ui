import 'package:example/layouts/data_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    double width = 1280,
    RefractionThemeData? theme,
    DataListLayoutState state = DataListLayoutState.ready,
    ValueChanged<String>? onOpen,
    ValueChanged<List<String>>? onExport,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = Size(width, 2400);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RefractionTheme(
        data: theme ?? RefractionThemeData.light(),
        child: MaterialApp(
          home: DataListLayout(
            state: state,
            onOpen: onOpen,
            onExport: onExport,
          ),
        ),
      ),
    );
  }

  /// What the first row is for.
  String first(WidgetTester tester) => tester
      .widget<RefractionHighlightText>(
        find.byType(RefractionHighlightText).first,
      )
      .text;

  /// Taps, and gives what opens or closes half a second. Waiting until nothing
  /// moves would also wait until the message at the bottom has gone.
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Finder tick(String label) => find.descendant(
    of: find.byWidgetPredicate(
      (widget) => widget is RefractionFieldControl && widget.label == label,
    ),
    matching: find.byType(RefractionCheckbox),
  );

  Finder iconButton(String label) => find.byWidgetPredicate(
    (widget) => widget is RefractionIconButton && widget.label == label,
  );

  /// Opens the select that shows [shown] and chooses [option] from its list.
  Future<void> choose(WidgetTester tester, String shown, String option) async {
    final select = find.ancestor(
      of: find.text(shown),
      matching: find.byType(RefractionSelect<String>),
    );
    final element = tester.element(select);
    await tap(tester, select);
    await tap(
      tester,
      find.descendant(
        of: find.byElementPredicate((candidate) => candidate == element),
        matching: find.text(option),
      ),
    );
  }

  Future<void> fillNewOrder(WidgetTester tester) async {
    await tester.enterText(
      find.widgetWithText(RefractionInput, 'Desk lamps, 30'),
      'Coat stands, 8',
    );
    await choose(tester, 'Choose a supplier', 'Tidewell Seating');
    await tap(tester, find.text('Choose a day'));
    await tap(
      tester,
      find.descendant(
        of: find.byType(RefractionDatePicker),
        matching: find.text('15'),
      ),
    );
    await tap(tester, find.text('Save draft'));
  }

  /// Lets the message at the bottom of the screen run out.
  Future<void> waitForMessage(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
  }

  final themes = {
    'light': RefractionThemeData.light(),
    'dark': RefractionThemeData.dark(),
  };
  for (final MapEntry(key: name, value: theme) in themes.entries) {
    for (final width in [390.0, 768.0, 1280.0]) {
      for (final state in DataListLayoutState.values) {
        testWidgets('${state.name} fits $width px in $name', (tester) async {
          await pump(tester, width: width, theme: theme, state: state);
          expect(tester.takeException(), isNull);
          expect(
            find.descendant(
              of: find.byType(RefractionPageHeader),
              matching: find.textContaining('Purchase orders'),
            ),
            findsOneWidget,
          );
        });
      }
    }
  }

  testWidgets('counts the whole collection and shows its newest page', (
    tester,
  ) async {
    final opened = <String>[];
    await pump(tester, onOpen: opened.add);
    expect(find.text('Purchase orders 24'), findsOneWidget);
    expect(find.text('1–10 of 24'), findsOneWidget);
    expect(first(tester), 'Meeting room chairs, 24');

    await tap(tester, find.text('Meeting room chairs, 24'));
    expect(opened, ['PO-1048']);
  });

  testWidgets('makes a new order and shows it first', (tester) async {
    await pump(tester);
    await tap(tester, find.text('New order'));
    await tap(tester, find.text('Save draft'));
    expect(find.text('Enter what you are ordering.'), findsOneWidget);
    expect(find.text('Choose a supplier.'), findsOneWidget);
    expect(find.text('Choose the day you need it.'), findsOneWidget);

    await fillNewOrder(tester);
    expect(find.text('PO-1049 saved as a draft'), findsOneWidget);
    expect(find.text('Purchase orders 25'), findsOneWidget);
    expect(first(tester), 'Coat stands, 8');
    await waitForMessage(tester);
  });

  testWidgets('offers the main action once when there is nothing yet', (
    tester,
  ) async {
    await pump(tester, state: DataListLayoutState.empty);
    expect(find.text('No purchase orders yet'), findsOneWidget);
    expect(find.byType(RefractionTable), findsNothing);

    await tap(tester, find.text('New order'));
    await fillNewOrder(tester);
    expect(first(tester), 'Coat stands, 8');
    expect(find.text('1–1 of 1'), findsOneWidget);
    await waitForMessage(tester);
  });

  testWidgets('shows each filter that is on, and takes it away again', (
    tester,
  ) async {
    await pump(tester);
    await choose(tester, 'All statuses', 'Late');
    expect(find.text('1–2 of 2'), findsOneWidget);

    await tap(tester, find.text('Status: Late'));
    expect(find.text('1–10 of 24'), findsOneWidget);
    expect(find.text('Clear filters'), findsNothing);
  });

  testWidgets('tells a search without a match from an empty collection', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(find.byType(RefractionInput), 'zebra');
    await tester.pumpAndSettle();
    expect(find.text('No orders match “zebra”'), findsOneWidget);
    expect(find.text('No purchase orders yet'), findsNothing);

    await tap(tester, find.text('Clear search and filters'));
    expect(find.text('1–10 of 24'), findsOneWidget);
  });

  testWidgets('sorts by a column, and the other way round', (tester) async {
    await pump(tester);
    await tap(tester, find.text('Total'));
    expect(first(tester), 'Reception counter in ash');
    await tap(tester, find.text('Total'));
    expect(first(tester), 'Labels and packing tape');
  });

  testWidgets('goes to the next page', (tester) async {
    await pump(tester);
    await tap(tester, find.text('Next'));
    expect(find.text('11–20 of 24'), findsOneWidget);
    expect(first(tester), 'Coffee and fruit, April');
  });

  testWidgets('approves the selected orders that wait for it, and undoes it', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Awaiting approval'), findsNWidgets(3));

    await tap(tester, tick('Select PO-1048'));
    await tap(tester, tick('Select PO-1046'));
    expect(find.text('2 selected'), findsOneWidget);
    await tap(tester, find.text('Approve 1'));
    expect(find.text('1 order approved'), findsOneWidget);
    expect(find.text('Awaiting approval'), findsNWidgets(2));
    expect(find.text('2 selected'), findsNothing);

    await tap(tester, find.text('Undo'));
    expect(find.text('Awaiting approval'), findsNWidgets(3));
    await waitForMessage(tester);
  });

  testWidgets('selects the page, then every match', (tester) async {
    final exported = <String>[];
    await pump(tester, onExport: exported.addAll);
    await tap(tester, tick('Select all orders on this page'));
    expect(find.text('10 selected'), findsOneWidget);
    await tap(tester, find.text('Select all 24'));
    await tap(tester, find.text('Export 24'));
    expect(exported, hasLength(24));
    await waitForMessage(tester);
  });

  testWidgets('offers on a row only what applies to it', (tester) async {
    await pump(tester);
    await tap(tester, iconButton('Actions for PO-1048'));
    expect(find.text('Approve'), findsOneWidget);
    await tap(tester, find.text('Cancel order'));
    expect(find.text('PO-1048 cancelled'), findsOneWidget);

    await tap(tester, iconButton('Actions for PO-1048'));
    expect(find.text('Duplicate'), findsOneWidget);
    expect(find.text('Approve'), findsNothing);
    expect(find.text('Cancel order'), findsNothing);
    await waitForMessage(tester);
  });

  testWidgets('filters and sorts from a sheet on a phone', (tester) async {
    await pump(tester, width: 390);
    expect(find.byType(RefractionTable), findsNothing);
    expect(find.text('Due 14 Apr'), findsOneWidget);

    await tap(tester, find.text('Filters'));
    await choose(tester, 'All statuses', 'Late');
    await tap(tester, find.text('Show 2 orders'));
    expect(find.text('1–2 of 2'), findsOneWidget);
    expect(find.text('Status: Late'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('loads again after an error', (tester) async {
    await pump(tester, state: DataListLayoutState.error);
    expect(find.text('The orders did not load'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(find.byType(RefractionSkeleton), findsWidgets);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('1–10 of 24'), findsOneWidget);
  });
}
