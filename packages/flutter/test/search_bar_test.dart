import 'dart:ui' show SemanticsInputType;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/components/search_bar/search_spinner.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/menu_look.dart';

import 'choice_helper.dart';
import 'open_sweep.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

import 'line_icon_find.dart';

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
      expect(findLineIcon(RefractionIcons.search), findsOneWidget);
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

    testWidgets('loading shows a spinner that says so', (
      WidgetTester tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final bar in const [
        RefractionSearchBar(loading: true, loadingLabel: 'Sucht'),
        // ignore: deprecated_member_use_from_same_package
        RefractionSearchBar(isLoading: true, loadingLabel: 'Sucht'),
      ]) {
        await tester.pumpWidget(buildApp(bar));
        expect(find.byType(SearchSpinner), findsOneWidget);
        expect(find.bySemanticsLabel('Sucht'), findsOneWidget);
      }
      handle.dispose();
    });
  });

  testWidgets('a screen reader is told it is a search field', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      buildApp(const RefractionSearchBar(placeholder: 'Search guides')),
    );
    expect(
      tester.getSemantics(find.byType(TextField)),
      isSemantics(isTextField: true, inputType: SemanticsInputType.search),
    );
    handle.dispose();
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
              body: RefractionSearchBar(loading: true, style: style),
            ),
          ),
        ),
      );
      return tester.widget<SearchSpinner>(find.byType(SearchSpinner)).color;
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
  testWidgets('keeps its name once it holds text, and says its list', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light(),
          child: const Scaffold(
            body: RefractionSearchBar(
              placeholder: 'Find a guide',
              recentSearches: ['prisms'],
            ),
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'len');
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.byType(TextField)),
      isSemantics(
        label: 'Find a guide',
        isTextField: true,
        hasExpandedState: true,
        isExpanded: false,
      ),
    );
    semantics.dispose();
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
    final clear = findLineIcon(RefractionIcons.close);
    expect(clear, findsNothing);

    await tester.enterText(find.byType(TextField), 'ref');
    await tester.pump();
    expect(text.text, 'ref');
    // The spinner has its place until the search has begun.
    expect(clear, findsNothing);
    expect(find.byType(SearchSpinner), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 400));
    expect(searches, ['ref']);
    expect(find.byType(SearchSpinner), findsNothing);
    expect(find.bySemanticsLabel('Clear search'), findsOneWidget);
    await tester.tap(clear);
    await tester.pump(const Duration(seconds: 1));
    expect(text.text, isEmpty);
    expect(changes, ['ref', '']);
    expect(searches, ['ref']);
    expect(focus.hasFocus, isTrue);
    expect(clear, findsNothing);

    // From outside it is filled in without a search.
    text.text = 'glass';
    await tester.pump(const Duration(seconds: 1));
    expect(clear, findsOneWidget);
    expect(searches, ['ref']);
    handle.dispose();
  });

  testWidgets('a bar that only filters waits for nothing', (tester) async {
    await tester.pumpWidget(
      themed(RefractionSearchBar(onChanged: (_) {}), width: 300),
    );
    await tester.enterText(find.byType(TextField), 'ref');
    await tester.pump();
    expect(find.byType(SearchSpinner), findsNothing);
    expect(findLineIcon(RefractionIcons.close), findsOneWidget);
  });

  testWidgets('Escape empties it, and what was about to be searched for', (
    tester,
  ) async {
    final changes = <String>[];
    final searches = <String>[];
    var outside = 0;
    await tester.pumpWidget(
      themed(
        CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.escape): () => outside++,
          },
          child: RefractionSearchBar(
            onChanged: changes.add,
            onSearch: searches.add,
          ),
        ),
        width: 300,
      ),
    );
    await tester.enterText(find.byType(TextField), 'ref');
    await press(tester, LogicalKeyboardKey.escape);
    await tester.pump(const Duration(seconds: 1));
    expect(changes, ['ref', '']);
    expect(searches, isEmpty);
    expect(outside, 0);

    // With nothing to empty, it is for what is around it.
    await press(tester, LogicalKeyboardKey.escape);
    expect(outside, 1);
  });

  testWidgets('Enter searches at once, and the typing goes on', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    final searches = <String>[];
    await tester.pumpWidget(
      themed(
        RefractionSearchBar(focusNode: focus, onSearch: searches.add),
        width: 300,
      ),
    );
    await tester.enterText(find.byType(TextField), 'ref');
    await press(tester, LogicalKeyboardKey.enter);
    expect(searches, ['ref']);
    expect(focus.hasFocus, isTrue);
    await tester.pump(const Duration(seconds: 1));
    expect(searches, ['ref']);

    // The key of a phone's keyboard does the same.
    expect(
      tester.widget<TextField>(find.byType(TextField)).textInputAction,
      TextInputAction.search,
    );
    await tester.testTextInput.receiveAction(TextInputAction.search);
    expect(searches, ['ref', 'ref']);
  });

  testWidgets('one that can only be read is filled, and stays as it is', (
    tester,
  ) async {
    final text = TextEditingController(text: 'refund');
    addTearDown(text.dispose);
    await tester.pumpWidget(
      themed(RefractionSearchBar(controller: text, readOnly: true), width: 300),
    );
    expect(
      tester.widget<RefractionInput>(find.byType(RefractionInput)).readOnly,
      isTrue,
    );
    expect(findLineIcon(RefractionIcons.close), findsNothing);
    await tester.tap(find.byType(TextField));
    await press(tester, LogicalKeyboardKey.escape);
    expect(text.text, 'refund');
  });

  testWidgets('a disabled one offers nothing', (tester) async {
    final text = TextEditingController(text: 'refund');
    addTearDown(text.dispose);
    await tester.pumpWidget(
      themed(
        RefractionSearchBar(
          controller: text,
          disabled: true,
          recentSearches: const ['prisms'],
        ),
        width: 300,
      ),
    );
    expect(findLineIcon(RefractionIcons.close), findsNothing);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    text.clear();
    await tester.tap(find.byType(TextField), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('prisms'), findsNothing);
  });

  testWidgets('has the heights of an input', (tester) async {
    final heights = <double>[];
    for (final size in RefractionInputSize.values) {
      await tester.pumpWidget(
        themed(RefractionSearchBar(size: size), width: 300),
      );
      await tester.pumpAndSettle();
      heights.add(tester.getSize(find.byType(RefractionSearchBar)).height);
    }
    expect(heights, [32, 40, 44]);
  });

  testWidgets('its own style wins over the one of an input', (tester) async {
    Future<RefractionInputStyle?> lookIn(
      List<RefractionComponentStyle<dynamic>> styles, {
      RefractionSearchBarStyle? barStyle,
      RefractionInputStyle? style,
    }) async {
      await tester.pumpWidget(
        themed(
          RefractionSearchBar(barStyle: barStyle, style: style),
          theme: RefractionThemeData.light().copyWith(componentStyles: styles),
          width: 300,
        ),
      );
      final input = find.byType(RefractionInput);
      return RefractionInputStyle.resolve(
        tester.element(input),
        tester.widget<RefractionInput>(input).style,
        RefractionInputSize.defaultSize,
      );
    }

    const styles = <RefractionComponentStyle>[
      RefractionInputStyle(
        iconColor: Colors.red,
        height: 50,
        borderWidth: 3,
        borderColor: Colors.red,
      ),
      RefractionSearchBarStyle(
        iconColor: Colors.teal,
        height: 60,
        sizes: {
          RefractionInputSize.defaultSize: RefractionSearchBarStyle(height: 61),
        },
      ),
    ];
    var look = await lookIn(styles);
    expect(look?.iconColor, Colors.teal);
    expect(look?.height, 61);
    expect(look?.borderWidth, 3);

    look = await lookIn(
      styles,
      barStyle: const RefractionSearchBarStyle(iconColor: Colors.pink),
      style: const RefractionInputStyle(
        iconColor: Colors.blue,
        borderColor: Colors.blue,
        sizes: {
          RefractionInputSize.defaultSize: RefractionInputStyle(
            iconColor: Colors.green,
          ),
        },
      ),
    );
    expect(look?.iconColor, Colors.pink);
    expect(look?.borderColor, Colors.blue);
    expect(look?.height, 61);
  });

  group('results', () {
    final pressed = <String>[];
    final searches = <String>[];
    setUp(() {
      pressed.clear();
      searches.clear();
    });

    Widget bar({
      RefractionInputSize size = RefractionInputSize.defaultSize,
      List<String> found = const ['Prisms', 'Lenses', 'Mirrors'],
    }) => RefractionSearchBar(
      size: size,
      onSearch: searches.add,
      results: RefractionSearchResults(
        semanticLabel: 'Guides',
        children: [
          if (found.isNotEmpty) const Text('Guides'),
          for (final name in found)
            RefractionSearchResultItem(
              onPressed: name == 'Lenses' ? null : () => pressed.add(name),
              child: Text(name),
            ),
        ],
      ),
    );
    final field = find.byType(TextField);
    String? active(WidgetTester tester) => [
      for (final row in tester.widgetList<MenuRow>(find.byType(MenuRow)))
        if (row.active) (row.child as Text).data,
    ].singleOrNull;

    testWidgets('open while there is text and a row', (tester) async {
      await tester.pumpWidget(themed(bar(), width: 300));
      await tester.tap(field);
      await tester.pumpAndSettle();
      expect(find.text('Prisms'), findsNothing);
      await tester.enterText(field, 'r');
      await tester.pumpAndSettle();
      expect(find.text('Prisms'), findsOneWidget);
      final below = tester.getRect(find.byType(RefractionSearchBar));
      expect(
        tester.getRect(find.text('Prisms')).top,
        greaterThan(below.bottom),
      );

      await tester.pumpWidget(themed(bar(found: const []), width: 300));
      await tester.pumpAndSettle();
      expect(find.byType(RefractionSearchResults), findsNothing);
    });

    testWidgets(
      'are picked with the keyboard, which passes by a disabled one',
      (tester) async {
        await tester.pumpWidget(themed(bar(), width: 300));
        await tester.enterText(field, 'r');
        await tester.pumpAndSettle();
        searches.clear();
        await press(tester, LogicalKeyboardKey.arrowDown);
        expect(active(tester), 'Prisms');
        await press(tester, LogicalKeyboardKey.arrowDown);
        expect(active(tester), 'Mirrors');
        // Round to the first one.
        await press(tester, LogicalKeyboardKey.arrowDown);
        expect(active(tester), 'Prisms');
        await press(tester, LogicalKeyboardKey.arrowUp);
        expect(active(tester), 'Mirrors');
        await press(tester, LogicalKeyboardKey.enter);
        expect(pressed, ['Mirrors']);
        expect(searches, isEmpty);
        expect(active(tester), isNull);

        // Without a highlight, Enter searches.
        await press(tester, LogicalKeyboardKey.enter);
        expect(searches, ['r']);

        // Other results are on their way, so none of them is picked by mistake.
        await press(tester, LogicalKeyboardKey.arrowDown);
        await tester.enterText(field, 're');
        await tester.pumpAndSettle();
        expect(active(tester), isNull);
      },
    );

    testWidgets('do not lose the keyboard when there are fewer', (
      tester,
    ) async {
      await tester.pumpWidget(themed(bar(), width: 300));
      await tester.enterText(field, 'r');
      await tester.pumpAndSettle();
      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(active(tester), 'Mirrors');
      await tester.pumpWidget(themed(bar(found: const ['Prisms']), width: 300));
      expect(active(tester), isNull);
      await press(tester, LogicalKeyboardKey.enter);
      expect(pressed, isEmpty);
    });

    testWidgets('are pressed, and close with the text', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themed(bar(), width: 300));
      await tester.enterText(field, 'r');
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Guides'), findsWidgets);
      expect(
        tester.getSemantics(find.text('Lenses')),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
      await tester.tap(find.text('Lenses'));
      expect(pressed, isEmpty);
      await tester.tap(find.text('Prisms'));
      expect(pressed, ['Prisms']);

      await press(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Prisms'), findsNothing);
      handle.dispose();
    });

    testWidgets('are as large as the text of a small and a large bar', (
      tester,
    ) async {
      final sizes = <double?>[];
      for (final size in RefractionInputSize.values) {
        await tester.pumpWidget(themed(bar(size: size), width: 300));
        await tester.enterText(field, 'r${size.name}');
        await tester.pumpAndSettle();
        sizes.add(
          DefaultTextStyle.of(
            tester.element(find.text('Prisms')),
          ).style.fontSize,
        );
      }
      expect(sizes, [12, 14, 16]);
    });

    expectReadableWhenOpen('a search bar with results', bar, (tester) async {
      await tester.enterText(field, 'r');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      // The last result, because the first one lies against the heading, and
      // its fill would be taken for the color of the heading's text.
      await press(tester, LogicalKeyboardKey.arrowUp);
    });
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
      await tester.tap(findLineIcon(RefractionIcons.close));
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
