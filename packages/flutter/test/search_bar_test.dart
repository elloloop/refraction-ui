import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/menu_look.dart';

import 'choice_helper.dart';
import 'open_sweep.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  Widget buildApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(body: child),
      ),
    );
  }

  group('RefractionSearchBar', () {
    testWidgets('renders the placeholder', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionSearchBar(placeholder: 'Search docs...')),
      );

      expect(find.text('Search docs...'), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('onChanged fires immediately per keystroke', (
      WidgetTester tester,
    ) async {
      final changes = <String>[];
      await tester.pumpWidget(
        buildApp(RefractionSearchBar(onChanged: changes.add)),
      );

      await tester.enterText(find.byType(TextField), 'ref');
      expect(changes, ['ref']);
    });

    testWidgets('onSearch fires once after the debounce elapses', (
      WidgetTester tester,
    ) async {
      final searches = <String>[];
      await tester.pumpWidget(
        buildApp(
          RefractionSearchBar(
            debounceDuration: const Duration(milliseconds: 300),
            onSearch: searches.add,
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'r');
      // A second keystroke inside the window resets the pending timer.
      await tester.pump(const Duration(milliseconds: 150));
      await tester.enterText(find.byType(TextField), 'ref');
      await tester.pump(const Duration(milliseconds: 299));
      expect(searches, isEmpty);

      await tester.pump(const Duration(milliseconds: 2));
      expect(searches, ['ref']);
    });

    testWidgets('isLoading shows a progress indicator suffix', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(const RefractionSearchBar(isLoading: true)),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });

  expectReadableInEveryTheme(
    'a search bar',
    () => const RefractionSearchBar(placeholder: 'Search guides'),
  );

  testWidgets('its own style wins over the theme\'s, and that over tokens', (
    tester,
  ) async {
    final light = RefractionThemeData.light();
    Future<Color?> spinnerIn(
      RefractionThemeData data, [
      RefractionInputStyle? style,
    ]) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: data,
            child: Scaffold(
              body: RefractionSearchBar(isLoading: true, style: style),
            ),
          ),
        ),
      );
      return tester
          .widget<CircularProgressIndicator>(
            find.byType(CircularProgressIndicator),
          )
          .color;
    }

    expect(await spinnerIn(light), light.colors.mutedForeground);

    final themed = light.copyWith(
      componentStyles: const [RefractionInputStyle(iconColor: Colors.teal)],
    );
    expect(await spinnerIn(themed), Colors.teal);
    expect(
      await spinnerIn(
        themed,
        const RefractionInputStyle(iconColor: Colors.pink),
      ),
      Colors.pink,
    );
  });
  testWidgets('a button empties it, and the typing goes on', (tester) async {
    final handle = tester.ensureSemantics();
    final text = TextEditingController();
    final focus = FocusNode();
    addTearDown(text.dispose);
    addTearDown(focus.dispose);
    final changes = <String>[];
    final searches = <String>[];
    await tester.pumpWidget(
      themed(
        RefractionSearchBar(
          controller: text,
          focusNode: focus,
          onChanged: changes.add,
          onSearch: searches.add,
        ),
        width: 300,
      ),
    );
    final clear = find.byIcon(Icons.close);
    expect(clear, findsNothing);

    await tester.enterText(find.byType(TextField), 'ref');
    await tester.pump();
    expect(text.text, 'ref');
    expect(find.bySemanticsLabel('Clear search'), findsOneWidget);
    await tester.tap(clear);
    await tester.pump(const Duration(seconds: 1));
    expect(text.text, isEmpty);
    expect(changes, ['ref', '']);
    // What was about to be searched for is gone too.
    expect(searches, isEmpty);
    expect(focus.hasFocus, isTrue);
    expect(clear, findsNothing);

    // From outside it is filled in without a search.
    text.text = 'glass';
    await tester.pump(const Duration(seconds: 1));
    expect(clear, findsOneWidget);
    expect(searches, isEmpty);
    handle.dispose();
  });

  group('recent searches', () {
    final searches = <String>[];
    setUp(searches.clear);

    Widget bar() => RefractionSearchBar(
      recentSearches: const ['prisms', 'lenses', 'mirrors'],
      onSearch: searches.add,
    );
    final heading = find.text('Recent searches');
    final field = find.byType(TextField);
    String? active(WidgetTester tester) => [
      for (final row in tester.widgetList<MenuRow>(find.byType(MenuRow)))
        if (row.active) (row.child as Text).data,
    ].singleOrNull;

    testWidgets('open in the empty bar, and a press searches again', (
      tester,
    ) async {
      await tester.pumpWidget(themed(bar(), width: 300));
      expect(heading, findsNothing);
      await tester.tap(field);
      await tester.pumpAndSettle();
      expect(heading, findsOneWidget);

      await tester.enterText(field, 'l');
      await tester.pumpAndSettle();
      expect(heading, findsNothing);
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(heading, findsOneWidget);

      searches.clear();
      await tester.tap(find.text('lenses'));
      await tester.pumpAndSettle();
      expect(searches, ['lenses']);
      expect(tester.widget<TextField>(field).controller!.text, 'lenses');
      expect(heading, findsNothing);
    });

    testWidgets('are picked with the keyboard alone', (tester) async {
      await tester.pumpWidget(
        themed(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(supportsAnnounce: true),
              child: bar(),
            ),
          ),
          width: 300,
        ),
      );
      await press(tester, LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(heading, findsOneWidget);
      expect(active(tester), isNull);

      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(active(tester), 'prisms');
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(active(tester), 'lenses');
      // The focus stays in the text, so a screen reader has to be told.
      expect(
        [for (final said in tester.takeAnnouncements()) said.message],
        ['prisms', 'lenses'],
      );

      await press(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(heading, findsNothing);
      await press(tester, LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(active(tester), 'mirrors');
      await press(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(searches, ['mirrors']);
      expect(heading, findsNothing);
    });

    testWidgets('go when something else is pressed', (tester) async {
      await tester.pumpWidget(themed(bar(), width: 300));
      await tester.tap(field);
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(heading, findsNothing);
    });

    expectReadableWhenOpen('a search bar with recent searches', bar, (
      tester,
    ) async {
      await tester.tap(field);
      await tester.pump();
      await tester.pump();
      await press(tester, LogicalKeyboardKey.arrowDown);
    });
  });
}
