import 'package:example/layouts/settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// How long the dialog and the switch take to move.
const _motion = Duration(milliseconds: 400);

void main() {
  late bool offline;
  late int sent;
  late int closed;

  setUp(() {
    offline = false;
    sent = 0;
    closed = 0;
  });

  Future<void> pump(
    WidgetTester tester, {
    double width = 1280,
    double height = 2400,
    RefractionThemeData? theme,
    SettingsLayoutState state = SettingsLayoutState.ready,
    SettingsLayoutRole yourRole = SettingsLayoutRole.owner,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = Size(width, height);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RefractionTheme(
        data: theme ?? RefractionThemeData.light(),
        child: MaterialApp(
          home: SettingsLayout(
            state: state,
            yourRole: yourRole,
            onClose: () => closed++,
            send: () async {
              if (offline) throw Exception('offline');
              sent++;
            },
          ),
        ),
      ),
    );
  }

  /// Taps it and waits for what follows. A loading skeleton never settles, so
  /// this waits for a time and not for the end.
  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.tap(target);
    await tester.pump();
    await tester.pump(_motion);
    await tester.pump(_motion);
  }

  Finder button(String label) => find.widgetWithText(RefractionButton, label);
  Finder inDialog(Finder matching) =>
      find.descendant(of: find.byType(Dialog), matching: matching);
  Finder section(String title) =>
      find.widgetWithText(RefractionListItem, title);

  /// The switch in the row called [label].
  RefractionSwitch switchOf(WidgetTester tester, String label) {
    final row = tester.getRect(find.text(label));
    return tester
        .widgetList<RefractionSwitch>(find.byType(RefractionSwitch))
        .reduce((nearest, each) {
          double away(RefractionSwitch it) =>
              (tester.getCenter(find.byWidget(it)).dy - row.center.dy).abs();
          return away(each) < away(nearest) ? each : nearest;
        });
  }

  final themes = {
    'light': RefractionThemeData.light(),
    'dark': RefractionThemeData.dark(),
  };
  for (final MapEntry(key: name, value: theme) in themes.entries) {
    for (final width in [390.0, 768.0, 1280.0]) {
      for (final state in SettingsLayoutState.values) {
        testWidgets('${state.name} fits $width px in $name', (tester) async {
          await pump(tester, width: width, theme: theme, state: state);
          expect(tester.takeException(), isNull);
          expect(find.text('Settings'), findsOneWidget);
        });
      }

      testWidgets('every section fits $width px in $name', (tester) async {
        await pump(tester, width: width, theme: theme);
        for (final title in [
          'Profile',
          'Preferences',
          'Notifications',
          'General',
          'Members',
          'Permissions',
        ]) {
          await tap(tester, section(title));
          expect(tester.takeException(), isNull, reason: title);
          expect(
            find.descendant(
              of: find.byType(RefractionPageHeader),
              matching: find.text(title),
            ),
            findsOneWidget,
          );
          if (width == 390) await tap(tester, button('Settings'));
        }
      });
    }
  }

  testWidgets('saves typed settings with the button, after a check', (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, section('General'));
    final address = find.byType(RefractionInput).last;

    await tester.enterText(address, 'No spaces allowed');
    await tap(tester, button('Save changes'));
    expect(sent, 0);
    expect(
      find.text('Use 3 to 30 small letters, numbers or hyphens.'),
      findsOneWidget,
    );

    await tester.enterText(address, 'larkfield-studio');
    await tap(tester, button('Save changes'));
    expect(sent, 1);
    expect(find.text('Saved'), findsOneWidget);
  });

  testWidgets('keeps what was typed when it cannot be saved', (tester) async {
    await pump(tester);
    offline = true;
    await tester.enterText(find.byType(RefractionInput).first, 'Ines M.');
    await tap(tester, button('Save changes'));
    expect(
      find.text('Not saved: you are offline. Your text is still here.'),
      findsOneWidget,
    );
    expect(find.text('Ines M.'), findsOneWidget);
  });

  testWidgets('asks before typed text is lost', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(RefractionInput).first, 'Ines M.');

    await tap(tester, section('Members'));
    expect(find.text('Leave without saving?'), findsOneWidget);
    await tap(tester, button('Keep editing'));
    expect(find.text('Ines M.'), findsOneWidget);

    await tap(tester, section('Members'));
    await tap(tester, button('Discard changes'));
    expect(button('Invite people'), findsOneWidget);

    await tap(tester, section('Profile'));
    expect(find.text('Ines Moreau'), findsOneWidget);
  });

  testWidgets('saves a switch at once, and puts it back when that fails', (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, section('Notifications'));
    const label = 'The week is over';
    expect(switchOf(tester, label).value, isFalse);

    // The whole row answers, not only the switch.
    await tap(tester, find.text(label));
    expect(switchOf(tester, label).value, isTrue);
    expect(sent, 1);

    offline = true;
    await tap(tester, find.text(label));
    expect(switchOf(tester, label).value, isTrue);
    expect(
      find.text('Not saved: you are offline. Try again when you are back.'),
      findsOneWidget,
    );
  });

  testWidgets('never changes a setting that is always on', (tester) async {
    await pump(tester);
    await tap(tester, section('Notifications'));
    const label = 'My account is used on a new device';
    await tap(tester, find.text(label));
    expect(switchOf(tester, label).value, isTrue);
    expect(sent, 0);
  });

  testWidgets('asks before a switch signs other people out', (tester) async {
    await pump(tester);
    await tap(tester, section('Permissions'));
    const label = 'Everybody needs two-step sign-in';

    await tap(tester, find.text(label));
    expect(find.textContaining('Owen Hart and Mei Tanaka'), findsOneWidget);
    await tap(tester, inDialog(button('Cancel')));
    expect(switchOf(tester, label).value, isFalse);

    await tap(tester, find.text(label));
    await tap(tester, button('Require two-step sign-in'));
    expect(switchOf(tester, label).value, isTrue);
  });

  testWidgets('invites people, and keeps the dialog when that fails', (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, section('Members'));
    await tap(tester, button('Invite people'));

    await tap(tester, inDialog(button('Invite people')));
    expect(find.text('Enter at least one email address.'), findsOneWidget);

    await tester.enterText(
      inDialog(find.byType(RefractionInput)),
      'ana@larkfield.example, ben@larkfield.example',
    );
    offline = true;
    await tap(tester, inDialog(button('Invite people')));
    expect(find.textContaining('were not sent'), findsOneWidget);

    offline = false;
    await tap(tester, inDialog(button('Invite people')));
    expect(find.byType(Dialog), findsNothing);
    expect(find.text('ana@larkfield.example'), findsOneWidget);
    expect(find.text('ben@larkfield.example'), findsOneWidget);
  });

  testWidgets('removes a person after a question that names them', (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, section('Members'));
    await tap(
      tester,
      find.byWidgetPredicate(
        (widget) =>
            widget is RefractionIconButton &&
            widget.label == 'More actions for Priya Raman',
      ),
    );
    await tap(tester, find.text('Remove person'));
    expect(find.text('Remove Priya Raman?'), findsOneWidget);
    await tap(tester, inDialog(button('Remove person')));
    expect(find.text('Priya Raman'), findsNothing);
  });

  testWidgets('deletes the workspace only when its name is typed', (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, section('General'));
    await tap(tester, button('Delete workspace'));

    await tap(tester, inDialog(button('Delete workspace')));
    expect(
      find.text('This has to be exactly Larkfield Studio.'),
      findsOneWidget,
    );
    expect(sent, 0);

    await tester.enterText(
      inDialog(find.byType(RefractionInput)),
      'Larkfield Studio',
    );
    await tap(tester, inDialog(button('Delete workspace')));
    expect(find.text('Larkfield Studio is deleted'), findsOneWidget);
    await tap(tester, button('Go to your workspaces'));
    expect(closed, 1);
  });

  testWidgets('transfers the workspace, and makes you an admin', (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, section('General'));
    await tap(tester, button('Transfer workspace'));

    await tap(tester, inDialog(button('Transfer workspace')));
    expect(find.text('Choose who becomes the owner.'), findsOneWidget);

    await tap(tester, inDialog(find.byType(RefractionSelect<String>)));
    await tap(tester, find.text('Tomas Lind').last);
    await tap(tester, inDialog(button('Transfer workspace')));
    expect(find.text('Transfer or delete'), findsNothing);
  });

  testWidgets('shows a member only their own settings', (tester) async {
    await pump(tester, yourRole: SettingsLayoutRole.member);
    expect(section('Notifications'), findsOneWidget);
    expect(section('General'), findsNothing);
    expect(section('Members'), findsNothing);
  });

  testWidgets('hides what only the owner may do', (tester) async {
    await pump(tester, yourRole: SettingsLayoutRole.admin);
    await tap(tester, section('General'));
    expect(button('Save changes'), findsOneWidget);
    expect(find.text('Transfer or delete'), findsNothing);
  });

  testWidgets('offers the first invitation once', (tester) async {
    await pump(tester, state: SettingsLayoutState.empty);
    expect(find.text('Nobody else is here yet'), findsOneWidget);
    expect(button('Invite people'), findsOneWidget);
  });

  testWidgets('loads again after an error', (tester) async {
    await pump(tester, state: SettingsLayoutState.error);
    offline = true;
    await tap(tester, button('Try again'));
    expect(find.text('Your settings did not load'), findsOneWidget);
    offline = false;
    await tap(tester, button('Try again'));
    expect(find.text('About you'), findsOneWidget);
  });

  testWidgets('is a list of sections that open on a phone', (tester) async {
    await pump(tester, width: 390, height: 844);
    expect(find.byType(RefractionPageHeader), findsNothing);
    // What a section is set to, without opening it.
    expect(find.text('6 people'), findsOneWidget);

    await tap(tester, section('Members'));
    expect(section('Members'), findsNothing);
    expect(find.text('Tomas Lind'), findsOneWidget);

    // The phone's own Back goes to the list, and not out of the settings.
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(section('Members'), findsOneWidget);
    expect(closed, 0);
  });
}
