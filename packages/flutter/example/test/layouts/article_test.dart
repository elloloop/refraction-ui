import 'package:example/layouts/article.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

void main() {
  const title = 'Receive events with webhooks';

  Future<List<String>> pump(
    WidgetTester tester, {
    double width = 1280,
    RefractionThemeData? theme,
    ArticleLayoutState state = ArticleLayoutState.ready,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = Size(width, 844);
    addTearDown(tester.view.reset);
    final opened = <String>[];
    await tester.pumpWidget(
      RefractionTheme(
        data: theme ?? RefractionThemeData.light(),
        child: MaterialApp(
          home: ArticleLayout(state: state, onOpen: opened.add),
        ),
      ),
    );
    return opened;
  }

  /// Brings it into view, however far down the article it is, and presses it.
  Future<void> press(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  /// The heading over a section, not a link to it.
  Finder heading(String text) => find.descendant(
    of: find.byWidgetPredicate(
      (widget) =>
          widget is Semantics && (widget.properties.headingLevel ?? 0) > 1,
    ),
    matching: find.text(text),
  );

  String? reading(WidgetTester tester) => tester
      .widget<RefractionTableOfContents>(find.byType(RefractionTableOfContents))
      .activeId;

  final themes = {
    'light': RefractionThemeData.light(),
    'dark': RefractionThemeData.dark(),
  };
  for (final MapEntry(key: name, value: theme) in themes.entries) {
    for (final width in [390.0, 768.0, 1280.0]) {
      for (final state in ArticleLayoutState.values) {
        testWidgets('${state.name} fits $width px in $name', (tester) async {
          await pump(tester, width: width, theme: theme, state: state);
          expect(tester.takeException(), isNull);
          expect(
            find.byWidgetPredicate(
              (widget) =>
                  widget is Semantics && widget.properties.headingLevel == 1,
            ),
            findsOneWidget,
          );
        });
      }
    }
  }

  testWidgets('goes to the heading chosen in the contents, and marks it', (
    tester,
  ) async {
    await pump(tester);
    expect(reading(tester), isNull);

    await tester.tap(
      find.descendant(
        of: find.byType(RefractionTableOfContents),
        matching: find.text('Verify the signature'),
      ),
    );
    await tester.pumpAndSettle();
    expect(reading(tester), 'verify');
    expect(
      tester.getTopLeft(heading('Verify the signature')).dy,
      inInclusiveRange(56, 200),
    );
  });

  testWidgets('marks the last heading at the end of the page', (tester) async {
    await pump(tester);
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -20000),
    );
    await tester.pumpAndSettle();
    expect(reading(tester), 'go-live');
  });

  testWidgets('opens the pages before and after', (tester) async {
    final opened = await pump(tester, width: 390);
    await press(tester, find.text('Refund a payment'));
    await press(tester, find.text('Match payouts to orders'));
    expect(opened, ['/payments/refund', '/payments/payouts']);
  });

  testWidgets('says thanks when the page was helpful', (tester) async {
    await pump(tester);
    await press(tester, find.text('Yes'));
    expect(find.text('Thank you. We read every answer.'), findsOneWidget);
    expect(find.text('Yes'), findsNothing);
  });

  testWidgets('asks what was missing when it was not', (tester) async {
    await pump(tester, width: 390);
    await press(tester, find.text('No'));
    expect(find.text('What was missing or wrong?'), findsOneWidget);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isTrue,
    );

    await press(tester, find.text('Send'));
    expect(find.text('Thank you. We read every answer.'), findsOneWidget);
    expect(find.byType(RefractionTextarea), findsNothing);
  });

  testWidgets('copies the code', (tester) async {
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await pump(tester);
    await press(tester, find.text('Copy').first);
    expect(copied.single, startsWith("import express from 'express'"));
    // Until the button says "Copy" again.
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('finds headings and pages', (tester) async {
    final opened = await pump(tester, width: 390);
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'signature');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Verify the signature').last);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(heading('Verify the signature')).dy,
      inInclusiveRange(56, 200),
    );

    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'requests account');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rate limits'));
    await tester.pumpAndSettle();
    expect(opened, ['/reference/limits']);
  });

  testWidgets('folds the navigation into a sheet on a phone', (tester) async {
    final opened = await pump(tester, width: 390);
    expect(find.byType(RefractionSidebar), findsNothing);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await press(tester, find.text('Rate limits'));
    expect(opened, ['/reference/limits']);
    expect(find.text('Rate limits'), findsNothing);
  });

  testWidgets('folds the contents into a sheet on a phone', (tester) async {
    await pump(tester, width: 390);
    expect(find.byType(RefractionTableOfContents), findsNothing);

    await tester.tap(find.text('On this page'));
    await tester.pumpAndSettle();
    await press(
      tester,
      find.descendant(
        of: find.byType(RefractionTableOfContents),
        matching: find.text('Retries and order'),
      ),
    );
    expect(find.byType(RefractionTableOfContents), findsNothing);
    expect(
      tester.getTopLeft(heading('Retries and order')).dy,
      inInclusiveRange(56, 200),
    );
  });

  testWidgets('keeps the title and the navigation while the text loads', (
    tester,
  ) async {
    await pump(tester, state: ArticleLayoutState.loading);
    // In the navigation, and over the text.
    expect(find.text(title), findsNWidgets(2));
    expect(find.byType(RefractionTableOfContents), findsNothing);
  });

  testWidgets('offers the search and other pages when there is no such page', (
    tester,
  ) async {
    final opened = await pump(
      tester,
      width: 390,
      state: ArticleLayoutState.empty,
    );
    await press(tester, find.text('Quickstart'));
    expect(opened, ['/start/quickstart']);

    await press(tester, find.text('Search for it'));
    await tester.enterText(find.byType(EditableText), 'signature');
    await tester.pumpAndSettle();
    // The headings of an article that is not there are not among the results.
    expect(find.text('Verify the signature'), findsNothing);
  });

  testWidgets('loads the text again after an error', (tester) async {
    await pump(tester, state: ArticleLayoutState.error);
    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(find.byType(RefractionSkeletonText), findsWidgets);

    await tester.pump(const Duration(seconds: 1));
    expect(heading('Before you start'), findsOneWidget);
  });
}
