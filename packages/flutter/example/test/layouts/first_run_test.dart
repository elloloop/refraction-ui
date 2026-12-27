import 'package:example/layouts/first_run.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    double width = 1280,
    RefractionThemeData? theme,
    FirstRunLayoutState state = FirstRunLayoutState.ready,
    Future<bool> Function()? askPermission,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = Size(width, 1200);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RefractionTheme(
        data: theme ?? RefractionThemeData.light(),
        child: MaterialApp(
          home: FirstRunLayout(state: state, askPermission: askPermission),
        ),
      ),
    );
  }

  Finder button(String text) => find.widgetWithText(RefractionButton, text);

  Future<void> press(WidgetTester tester, Finder button) async {
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  /// The button at the end of a form that is open.
  Finder send(String text) => find.descendant(
    of: find.byType(OverflowBar),
    matching: find.widgetWithText(RefractionButton, text),
  );

  /// The time of a message at the bottom of the screen runs out.
  Future<void> letMessagesGo(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  }

  final themes = {
    'light': RefractionThemeData.light(),
    'dark': RefractionThemeData.dark(),
  };
  for (final MapEntry(key: name, value: theme) in themes.entries) {
    for (final width in [390.0, 768.0, 1280.0]) {
      for (final state in FirstRunLayoutState.values) {
        testWidgets('${state.name} fits $width px in $name', (tester) async {
          await pump(tester, width: width, theme: theme, state: state);
          expect(tester.takeException(), isNull);
          expect(
            find.descendant(
              of: find.byType(RefractionPageHeader),
              matching: find.text('Jobs'),
            ),
            findsOneWidget,
          );
          expect(find.text('Customers'), findsOneWidget);
          expect(find.text('Team'), findsOneWidget);
        });
      }
    }
  }

  testWidgets('starts with everything to do', (tester) async {
    await pump(tester, state: FirstRunLayoutState.empty);
    expect(find.text('0 of 4 done'), findsOneWidget);
    expect(find.text('No jobs yet'), findsOneWidget);
  });

  for (final width in [390.0, 1280.0]) {
    testWidgets('creates the first job at $width px, and the task is done', (
      tester,
    ) async {
      await pump(tester, width: width, state: FirstRunLayoutState.empty);
      // One in the list and one in the empty area: both open the same dialog.
      await press(tester, button('New job').last);
      await press(tester, send('Create job'));
      expect(find.text('Enter what you repair'), findsOneWidget);

      await tester.enterText(
        find.byType(EditableText).first,
        'Folding bike, new chain',
      );
      await tester.pump();
      expect(find.text('Enter what you repair'), findsNothing);
      await press(tester, send('Create job'));

      expect(tester.takeException(), isNull);
      expect(find.text('Folding bike, new chain'), findsOneWidget);
      expect(find.text('No jobs yet'), findsNothing);
      expect(find.text('1 of 4 done'), findsOneWidget);
    });
  }

  testWidgets('shows samples that count for nothing, and takes them away', (
    tester,
  ) async {
    await pump(tester, width: 390, state: FirstRunLayoutState.empty);
    await press(tester, button('Show sample jobs'));
    expect(find.textContaining('Sample · '), findsNWidgets(3));
    expect(find.text('0 of 4 done'), findsOneWidget);

    await press(tester, button('Remove samples'));
    expect(find.text('No jobs yet'), findsOneWidget);
    await press(tester, find.text('Undo'));
    expect(find.textContaining('Sample · '), findsNWidgets(3));
    await letMessagesGo(tester);
  });

  testWidgets('counts the customers before it imports them', (tester) async {
    await pump(tester);
    await press(tester, button('Import'));
    await tester.enterText(
      find.byType(EditableText),
      'Elena Marsh, elena@example.com\nTom Okafor\t020 7946 0018\n',
    );
    await tester.pump();
    expect(find.text('2 customers found'), findsOneWidget);
    await press(tester, send('Import 2 customers'));
    expect(find.text('2 of 4 done'), findsOneWidget);

    await press(tester, find.text('Customers'));
    expect(find.byType(RefractionListItem), findsNWidgets(3));
    await press(tester, find.text('Undo'));
    expect(find.byType(RefractionListItem), findsOneWidget);
    expect(find.text('Ines Park'), findsOneWidget);
    await letMessagesGo(tester);
  });

  testWidgets('invites several people, and names a wrong address', (
    tester,
  ) async {
    await pump(tester);
    await press(tester, find.text('Team'));
    await press(tester, button('Invite people'));
    await tester.enterText(find.byType(EditableText), 'sam@example.com, kit');
    await tester.pump();
    await press(tester, send('Send invitations'));
    expect(
      find.text('Write kit as a full address, like sam@example.com'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byType(EditableText),
      'sam@example.com, kit@example.com',
    );
    await tester.pump();
    await press(tester, send('Send invitations'));
    expect(find.byType(RefractionListItem), findsNWidgets(3));
    await letMessagesGo(tester);
  });

  testWidgets('explains notifications before the system asks', (tester) async {
    var asked = 0;
    await pump(
      tester,
      width: 390,
      askPermission: () async {
        asked++;
        return false;
      },
    );
    await press(tester, button('Turn on'));
    await press(tester, send('Not now'));
    expect(asked, 0);
    expect(find.text('1 of 4 done'), findsOneWidget);

    await press(tester, button('Turn on'));
    await press(tester, send('Turn on notifications'));
    expect(asked, 1);
    expect(
      find.textContaining('Your phone blocks notifications'),
      findsOneWidget,
    );
    await press(tester, send('Email me instead'));
    expect(find.text('2 of 4 done'), findsOneWidget);
    await letMessagesGo(tester);
  });

  testWidgets('hides the list, and brings it back from any area', (
    tester,
  ) async {
    await pump(tester, width: 390);
    await press(tester, button('Hide'));
    expect(find.text('1 of 4 done'), findsNothing);
    await letMessagesGo(tester);

    await press(tester, find.text('Team'));
    await press(tester, button('Finish set-up, 3 left'));
    expect(find.text('1 of 4 done'), findsOneWidget);
  });

  testWidgets('counts nothing while loading', (tester) async {
    await pump(tester, state: FirstRunLayoutState.loading);
    expect(find.textContaining('of 4 done'), findsNothing);
    expect(find.text('No jobs yet'), findsNothing);
  });

  testWidgets('does not take a failure for an empty account', (tester) async {
    await pump(tester, state: FirstRunLayoutState.error);
    expect(find.text('Jobs could not be loaded'), findsOneWidget);
    expect(find.text('No jobs yet'), findsNothing);
    expect(find.textContaining('of 4 done'), findsNothing);

    await press(tester, button('Try again'));
    expect(find.text('1 of 4 done'), findsOneWidget);
  });
}
