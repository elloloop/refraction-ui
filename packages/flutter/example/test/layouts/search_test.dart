import 'package:example/layouts/search.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

void main() {
  Future<List<String>> pump(
    WidgetTester tester, {
    double width = 1280,
    RefractionThemeData? theme,
    SearchLayoutState state = SearchLayoutState.ready,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = Size(width, 1800);
    addTearDown(tester.view.reset);
    final opened = <String>[];
    await tester.pumpWidget(
      RefractionTheme(
        data: theme ?? RefractionThemeData.light(),
        child: MaterialApp(
          home: SearchLayout(state: state, onOpen: opened.add),
        ),
      ),
    );
    return opened;
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  Future<void> search(WidgetTester tester, String query) async {
    await tester.enterText(find.byType(TextField), query);
    await tester.pumpAndSettle();
  }

  /// The names of the results on show, from the first row down.
  List<String> results(WidgetTester tester) => [
    for (final row in tester.widgetList<RefractionListItem>(
      find.byType(RefractionListItem),
    ))
      if (row.title case RefractionHighlightText(:final text)) text,
  ];

  String field(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField)).controller!.text;

  final themes = {
    'light': RefractionThemeData.light(),
    'dark': RefractionThemeData.dark(),
  };
  for (final MapEntry(key: name, value: theme) in themes.entries) {
    for (final width in [390.0, 768.0, 1280.0]) {
      for (final state in SearchLayoutState.values) {
        testWidgets('${state.name} fits $width px in $name', (tester) async {
          await pump(tester, width: width, theme: theme, state: state);
          expect(tester.takeException(), isNull);
          expect(
            find.text(
              state == SearchLayoutState.empty
                  ? 'Search'
                  : 'Results for “harbour”',
            ),
            findsOneWidget,
          );
        });
      }
    }
  }

  testWidgets('ranks a match in the name first, and opens a result', (
    tester,
  ) async {
    final opened = await pump(tester);
    expect(find.text('13 results'), findsOneWidget);
    expect(results(tester), hasLength(10));
    expect(results(tester).take(3), [
      'Harbour Street library',
      'Harbour Street site survey',
      'Mina Okafor in Harbour Street library',
    ]);

    await tester.tap(find.byKey(const ValueKey('cost-plan')));
    expect(opened, ['/document/cost-plan']);
  });

  testWidgets('searches while somebody types, words in any order', (
    tester,
  ) async {
    await pump(tester);
    await search(tester, 'PLAN cost');
    expect(find.text('Results for “PLAN cost”'), findsOneWidget);
    expect(results(tester), ['Stage 2 cost plan', 'Ada Ferreira to you']);
  });

  testWidgets('shows the rest', (tester) async {
    await pump(tester);
    await tester.ensureVisible(find.text('Show 3 more'));
    await tap(tester, 'Show 3 more');
    expect(results(tester), hasLength(13));
    expect(find.textContaining(RegExp(r'^Show \d+ more$')), findsNothing);
  });

  testWidgets('counts each kind, shows one of them, and sorts', (tester) async {
    await pump(tester);
    for (final label in ['All 13', 'Documents 5', 'Messages 4', 'People 2']) {
      expect(find.text(label), findsOneWidget);
    }
    await tap(tester, 'Projects 2');
    expect(results(tester), [
      'Harbour Street library',
      'North quay ferry terminal',
    ]);
    expect(find.text('2 of 13 results'), findsOneWidget);

    await tap(tester, 'All 13');
    await tap(tester, 'Best match');
    await tap(tester, 'Name, A to Z');
    expect(results(tester).first, 'Ada Ferreira to you');
  });

  testWidgets('filters from the sheet of a phone', (tester) async {
    await pump(tester, width: 390);
    await tap(tester, 'Filters');
    expect(find.text('Show 13 results'), findsOneWidget);
    await tap(tester, 'Past week');
    await tap(tester, 'Ada Ferreira');
    expect(tester.takeException(), isNull);
    await tap(tester, 'Show 2 results');
    expect(find.text('Past week'), findsNothing);
    expect(results(tester), ['Stage 2 cost plan', 'Ada Ferreira to you']);
    expect(find.text('2 of 13 results'), findsOneWidget);
  });

  testWidgets('offers a search that finds something for a wrong spelling', (
    tester,
  ) async {
    await pump(tester);
    await search(tester, 'harbor');
    expect(find.text('Nothing matches “harbor”'), findsOneWidget);
    await tap(tester, 'harbour, 13 results');
    expect(field(tester), 'harbour');
    expect(find.text('13 results'), findsOneWidget);
  });

  testWidgets('says what holds the matches back', (tester) async {
    await pump(tester);
    await tap(tester, 'Projects 2');
    await search(tester, 'lighting');
    expect(find.text('No projects match “lighting”'), findsOneWidget);
    await tap(tester, 'Show all kinds');
    expect(results(tester), ['Reading room lighting study']);

    await tap(tester, 'Past week');
    expect(find.text('Nothing matches with these filters'), findsOneWidget);
    await tap(tester, 'Clear filters');
    expect(results(tester), ['Reading room lighting study']);

    await search(tester, 'fee proposal');
    expect(
      find.text('Only the archive matches “fee proposal”'),
      findsOneWidget,
    );
    await tap(tester, 'Include archived');
    expect(results(tester), ['Harbour Street fee proposal']);

    await search(tester, 'zeppelin');
    await tap(tester, 'Clear search');
    expect(field(tester), '');
    expect(find.text('Recent searches'), findsOneWidget);
  });

  testWidgets('runs a recent search, and forgets one', (tester) async {
    await pump(tester, state: SearchLayoutState.empty);
    await tester.tap(
      find.bySemanticsLabel('Remove “lighting” from recent searches'),
    );
    await tester.pumpAndSettle();
    expect(find.text('lighting'), findsNothing);

    await tap(tester, 'cost plan');
    expect(find.text('Results for “cost plan”'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Clear search'));
    await tester.pumpAndSettle();
    await tap(tester, 'Clear all');
    expect(find.text('Searches you run show up here.'), findsOneWidget);
  });

  testWidgets('remembers a search on Enter and not while somebody types', (
    tester,
  ) async {
    await pump(tester, state: SearchLayoutState.empty);
    await search(tester, 'crane');
    await search(tester, '');
    expect(find.text('crane'), findsNothing);

    await search(tester, 'crane');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await search(tester, '');
    expect(find.text('crane'), findsOneWidget);
  });

  testWidgets('goes to the field with "/"', (tester) async {
    await pump(tester);
    final focus = tester.widget<TextField>(find.byType(TextField)).focusNode!;
    expect(focus.hasFocus, isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.slash, character: '/');
    await tester.pump();
    expect(focus.hasFocus, isTrue);
  });

  testWidgets('keeps the words and the kinds, without counts, while loading', (
    tester,
  ) async {
    await pump(tester, state: SearchLayoutState.loading);
    expect(field(tester), 'harbour');
    expect(find.text('Searching…'), findsOneWidget);
    expect(find.text('Documents'), findsOneWidget);
    expect(find.byType(RefractionSkeleton), findsNWidgets(24));
    expect(results(tester), isEmpty);
  });

  testWidgets('keeps the words after an error, and tries again', (
    tester,
  ) async {
    await pump(tester, state: SearchLayoutState.error);
    expect(find.text('Results could not be loaded'), findsOneWidget);
    expect(field(tester), 'harbour');
    await tap(tester, 'Try again');
    expect(find.text('13 results'), findsOneWidget);
  });
}
