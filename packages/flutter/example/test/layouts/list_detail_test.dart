import 'package:example/layouts/list_detail.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _first = 'Maya Lindqvist';
const _second = 'Tomás Rivera';
const _last = 'Noah Fischer';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    double width = 1280,
    RefractionThemeData? theme,
    ListDetailLayoutState state = ListDetailLayoutState.ready,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = Size(width, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RefractionTheme(
        data: theme ?? RefractionThemeData.light(),
        child: MaterialApp(home: ListDetailLayout(state: state)),
      ),
    );
  }

  Finder row(String person) => find.widgetWithText(RefractionListItem, person);
  Finder button(String label) => find.byWidgetPredicate(
    (w) => w is RefractionIconButton && w.label == label,
  );
  final reply = find.byType(RefractionTextarea);
  String draft(WidgetTester tester) =>
      tester.widget<RefractionTextarea>(reply).controller!.text;

  /// Who is in the header of the open item, when it is on screen.
  String? openPerson(WidgetTester tester) {
    final headers = tester.widgetList<RefractionPaneHeader>(
      find.byType(RefractionPaneHeader),
    );
    for (final header in headers) {
      final title = (header.title as Text).data;
      if (title != 'Requests' && title != 'Details') return title;
    }
    return null;
  }

  bool isUnread(WidgetTester tester, String person) =>
      tester.widget<RefractionListItem>(row(person)).emphasized;

  final themes = {
    'light': RefractionThemeData.light(),
    'dark': RefractionThemeData.dark(),
  };
  for (final MapEntry(key: name, value: theme) in themes.entries) {
    for (final width in [390.0, 768.0, 1280.0]) {
      for (final state in ListDetailLayoutState.values) {
        testWidgets('${state.name} fits $width px in $name', (tester) async {
          await pump(tester, width: width, theme: theme, state: state);
          expect(tester.takeException(), isNull);
          expect(find.text('Requests'), findsOneWidget);
        });
      }
    }
  }

  testWidgets('opens the first item with its details beside it', (
    tester,
  ) async {
    await pump(tester);
    expect(openPerson(tester), _first);
    expect(tester.widget<RefractionListItem>(row(_first)).selected, isTrue);
    expect(find.text('1 of 6 in To answer'), findsOneWidget);
    expect(find.text('maya.lindqvist@example.com'), findsOneWidget);

    await tester.tap(button('Details beside the request'));
    await tester.pump();
    expect(find.text('maya.lindqvist@example.com'), findsNothing);
  });

  testWidgets('sends the reply and opens the next item', (tester) async {
    await pump(tester);
    await tester.enterText(reply, 'A new shade is on its way.');
    await tester.tap(find.text('Send reply'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Reply sent to $_first'), findsOneWidget);
    expect(row(_first), findsNothing);
    expect(openPerson(tester), _second);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(openPerson(tester), _first);
    expect(draft(tester), 'A new shade is on its way.');
  });

  testWidgets('keeps the notice clear of the reply box on a phone', (
    tester,
  ) async {
    await pump(tester, width: 390);
    await tester.tap(row(_first));
    await tester.pumpAndSettle();
    await tester.enterText(reply, 'A new shade is on its way.');
    await tester.tap(find.text('Send reply'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(
      tester.getBottomLeft(find.text('Undo')).dy,
      lessThan(tester.getTopLeft(find.byType(RefractionField)).dy),
    );
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
  });

  testWidgets('says what is missing in an empty reply', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Send reply'));
    await tester.pump();
    expect(find.text('Write a reply before you send it.'), findsOneWidget);
    expect(openPerson(tester), _first);
  });

  testWidgets('keeps a reply that was begun with its item', (tester) async {
    await pump(tester);
    await tester.enterText(reply, 'Half a sentence');
    await tester.tap(button('Next request'));
    await tester.pump();
    expect(draft(tester), isEmpty);
    expect(find.text('Draft'), findsOneWidget);
    await tester.tap(button('Previous request'));
    await tester.pump();
    expect(draft(tester), 'Half a sentence');
  });

  testWidgets('goes through the items by keyboard', (tester) async {
    await pump(tester);
    await tester.tap(row(_first));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(openPerson(tester), _second);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.pump();
    expect(openPerson(tester), _first);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyJ);
    await tester.pump();
    expect(openPerson(tester), _second);

    // Enter goes into the item, where Escape leads back to its row.
    final inRow = FocusManager.instance.primaryFocus;
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus, isNot(inRow));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus, inRow);
  });

  testWidgets('marks an item as read after a second', (tester) async {
    await pump(tester);
    await tester.tap(row(_second));
    await tester.pump();
    expect(isUnread(tester, _second), isTrue);
    await tester.pump(const Duration(seconds: 1));
    expect(isUnread(tester, _second), isFalse);
    expect(isUnread(tester, _last), isTrue);
  });

  testWidgets('keeps the open item while the list is searched', (tester) async {
    await pump(tester);
    final search = find.byType(RefractionSearchBar);
    await tester.enterText(search, 'sofa');
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(RefractionListItem), findsOneWidget);
    expect(openPerson(tester), _first);

    await tester.enterText(search, 'piano');
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('No requests match “piano”'), findsOneWidget);
    await tester.tap(find.text('Clear search'));
    await tester.pump();
    expect(find.byType(RefractionListItem), findsNWidgets(6));
  });

  testWidgets('comes to an end when every item is closed', (tester) async {
    await pump(tester);
    for (var left = 6; left > 0; left--) {
      await tester.tap(find.text('Close request'));
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
    }
    expect(find.text('You’re all caught up'), findsOneWidget);
    expect(openPerson(tester), isNull);
  });

  testWidgets('loads again after an error', (tester) async {
    await pump(tester, state: ListDetailLayoutState.error);
    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(find.byType(RefractionListItem), findsNWidgets(6));
  });

  testWidgets('shows the list or the item on a phone', (tester) async {
    await pump(tester, width: 390);
    expect(row(_second), findsOneWidget);
    expect(reply, findsNothing);

    await tester.tap(row(_second));
    await tester.pump();
    expect(row(_second), findsNothing);
    expect(openPerson(tester), _second);

    await tester.tap(button('Back to requests'));
    await tester.pump();
    expect(row(_second), findsOneWidget);

    // The back button of the phone does the same.
    await tester.tap(row(_last));
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(row(_last), findsOneWidget);
    expect(reply, findsNothing);
  });

  testWidgets('shows the details in a sheet where there is no room', (
    tester,
  ) async {
    await pump(tester, width: 1024);
    await tester.tap(button('Show details'));
    await tester.pumpAndSettle();
    expect(find.text('maya.lindqvist@example.com'), findsOneWidget);
    expect(find.text('Delivered 12 May'), findsOneWidget);
  });
}
