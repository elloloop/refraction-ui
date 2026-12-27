import 'dart:async';

import 'package:example/layouts/landing_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _email = 'studio@wrenstreet.example';

void main() {
  Future<({List<(String, LandingPagePlan)> started, List<String> opened})> pump(
    WidgetTester tester, {
    double width = 1280,
    RefractionThemeData? theme,
    LandingPageLayoutState state = LandingPageLayoutState.ready,
    Future<void> Function()? answer,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = Size(width, 900);
    // The test font is as wide as it is high, nearly twice a real one.
    tester.platformDispatcher.textScaleFactorTestValue = 0.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final started = <(String, LandingPagePlan)>[];
    final opened = <String>[];
    await tester.pumpWidget(
      RefractionTheme(
        data: theme ?? RefractionThemeData.light(),
        child: MaterialApp(
          home: LandingPageLayout(
            state: state,
            onOpen: opened.add,
            onStart: (email, plan) async {
              started.add((email, plan));
              await answer?.call();
            },
          ),
        ),
      ),
    );
    return (started: started, opened: opened);
  }

  Finder button(String text) => find.widgetWithText(RefractionButton, text);

  /// A long page: what is pressed has to be scrolled to first.
  Future<void> press(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder inBar(Finder finder) =>
      find.descendant(of: find.byType(RefractionNavbar), matching: finder);

  /// The one main button in the form at the top.
  final submit = find
      .descendant(
        of: find.byType(SingleChildScrollView),
        matching: button('Start free'),
      )
      .first;
  final field = find.byType(TextField).first;

  FocusNode focusOf(WidgetTester tester) =>
      tester.widget<TextField>(field).focusNode!;

  final themes = {
    'light': RefractionThemeData.light(),
    'dark': RefractionThemeData.dark(),
  };
  for (final MapEntry(key: name, value: theme) in themes.entries) {
    for (final width in [390.0, 768.0, 1280.0]) {
      for (final state in LandingPageLayoutState.values) {
        testWidgets('${state.name} fits $width px in $name', (tester) async {
          await pump(tester, width: width, theme: theme, state: state);
          expect(tester.takeException(), isNull);
          expect(
            find.text('The firing plan for shared pottery studios'),
            findsOneWidget,
          );
        });
      }
    }
  }

  testWidgets('sends the email and the free plan, then says what comes next', (
    tester,
  ) async {
    final calls = await pump(tester, width: 390);
    await tester.enterText(field, ' $_email ');
    await press(tester, submit);
    expect(calls.started, [(_email, LandingPagePlan.oneKiln)]);
    expect(find.textContaining('We sent a link to $_email'), findsNWidgets(2));
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('asks for an email address that can work', (tester) async {
    final calls = await pump(tester);
    await tester.enterText(field, 'studio');
    await press(tester, submit);
    expect(calls.started, isEmpty);
    expect(find.textContaining('Enter an email address'), findsOneWidget);
    expect(focusOf(tester).hasFocus, isTrue);

    await tester.enterText(field, _email);
    await tester.pump();
    expect(find.textContaining('Enter an email address'), findsNothing);
  });

  testWidgets('takes one press while it is sending', (tester) async {
    final server = Completer<void>();
    final calls = await pump(tester, answer: () => server.future);
    await tester.enterText(field, _email);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    // The button is a spinner now, and the keyboard's own key still works.
    await tester.showKeyboard(field);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(calls.started, hasLength(1));

    server.complete();
    await tester.pumpAndSettle();
    expect(find.text('Check your email'), findsNWidgets(2));
  });

  testWidgets('keeps the email when the server does not answer', (
    tester,
  ) async {
    var tries = 0;
    await pump(
      tester,
      answer: () async {
        tries++;
        if (tries == 1) throw Exception('offline');
      },
    );
    await tester.enterText(field, _email);
    await press(tester, submit);
    expect(find.textContaining('Your studio was not created'), findsOneWidget);
    expect(tester.widget<TextField>(field).controller!.text, _email);

    await press(tester, button('Try again'));
    expect(tries, 2);
    expect(find.text('Check your email'), findsNWidgets(2));
  });

  testWidgets('starts again when the state changes', (tester) async {
    await pump(tester, state: LandingPageLayoutState.error);
    expect(find.textContaining('Your studio was not created'), findsOneWidget);
    expect(tester.widget<TextField>(field).controller!.text, _email);

    await pump(tester);
    expect(find.textContaining('Your studio was not created'), findsNothing);
    expect(tester.widget<TextField>(field).controller!.text, isEmpty);
  });

  testWidgets('changes the address after it was sent', (tester) async {
    await pump(tester);
    await tester.enterText(field, _email);
    await press(tester, submit);
    await press(tester, button('Use another email').first);
    expect(tester.widget<TextField>(field).controller!.text, _email);
  });

  testWidgets('leads from the bar to the form at the top', (tester) async {
    await pump(tester);
    await press(tester, inBar(button('Start free')));
    expect(focusOf(tester).hasFocus, isTrue);
  });

  testWidgets('starts the plan and the price that were chosen', (tester) async {
    final calls = await pump(tester);
    await press(tester, find.text('Yearly, two months free'));
    expect(find.textContaining('£15 a month, billed once'), findsOneWidget);
    await press(tester, button('Try Studio for 30 days'));
    expect(
      find.textContaining('30 days free, then £180 a year'),
      findsNWidgets(2),
    );

    await tester.enterText(field, _email);
    await press(tester, submit);
    expect(calls.started, [(_email, LandingPagePlan.studio)]);
  });

  testWidgets('fills the kiln until it is worth firing', (tester) async {
    await pump(tester, width: 390);
    expect(find.textContaining('59%', findRichText: true), findsWidgets);
    expect(find.text('Filling up'), findsOneWidget);
    for (var index = 0; index < 3; index++) {
      await press(tester, button('Put in').first);
    }
    expect(find.text('Message to Priya'), findsOneWidget);
    expect(find.text('Ready to fire'), findsOneWidget);

    await press(tester, button('Take out').last);
    expect(find.text('Message to Ines'), findsOneWidget);
    expect(find.text('Filling up'), findsOneWidget);
  });

  testWidgets('adds up the bill and the saving', (tester) async {
    await pump(tester);
    expect(find.text('£13.92'), findsOneWidget);
    expect(
      find.textContaining('£33.48 saved that week', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('scrolls to a section, and opens the links that leave', (
    tester,
  ) async {
    final calls = await pump(tester);
    await tester.tap(inBar(find.text('Price')));
    await tester.pumpAndSettle();
    expect(calls.opened, isEmpty);
    expect(
      tester.getTopLeft(find.text('One price for the whole studio')).dy,
      inInclusiveRange(0, 900),
    );

    await tester.tap(inBar(find.text('Sign in')));
    expect(calls.opened, ['/sign-in']);
  });
}
