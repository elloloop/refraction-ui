import 'package:example/layouts/app_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _desktop = Size(1280, 800);
const _phone = Size(390, 844);

Future<void> _show(
  WidgetTester tester, {
  Size size = _desktop,
  RefractionThemeData? data,
  AppFrameState state = AppFrameState.ready,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final theme = data ?? RefractionThemeData.minimalLight();
  await tester.pumpWidget(
    RefractionTheme(
      data: theme,
      child: MaterialApp(
        // Or the placeholders of the loading state never come to rest.
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: AppFrameLayout(state: state),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _inHeader(String text) => find.descendant(
  of: find.byType(RefractionPageHeader),
  matching: find.text(text),
);

Finder _row(String text) => find.descendant(
  of: find.byType(RefractionListItem),
  matching: find.text(text),
);

Finder _navItem(String label) => find.byWidgetPredicate(
  (widget) => widget is RefractionNavItem && widget.label == label,
);

Finder _iconButton(String label) => find.byWidgetPredicate(
  (widget) => widget is RefractionIconButton && widget.label == label,
);

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  for (final (width, size) in [('phone', _phone), ('desktop', _desktop)]) {
    for (final (mode, data) in [
      ('light', RefractionThemeData.minimalLight()),
      ('dark', RefractionThemeData.minimalDark()),
    ]) {
      for (final state in AppFrameState.values) {
        testWidgets('${state.name} fits a $width in $mode', (tester) async {
          await _show(tester, size: size, data: data, state: state);
          expect(tester.takeException(), isNull);
          expect(_inHeader('Jobs'), findsOneWidget);
        });
      }
    }
  }

  testWidgets('the main action adds a job', (tester) async {
    await _show(tester);
    await _tap(tester, _inHeader('New job'));

    await _tap(tester, find.text('Save'));
    expect(find.text('Fill this in to save.'), findsOneWidget);

    await tester.enterText(find.byType(EditableText), 'Replace kitchen tap');
    await _tap(tester, find.text('Save'));
    expect(find.text('Save'), findsNothing);
    expect(_row('Replace kitchen tap'), findsOneWidget);
    expect(_row('Added just now'), findsOneWidget);
  });

  testWidgets('the main action works on a phone', (tester) async {
    await _show(tester, size: _phone);
    await _tap(tester, _inHeader('New job'));
    expect(tester.takeException(), isNull);
    await tester.enterText(find.byType(EditableText), 'Replace kitchen tap');
    await _tap(tester, find.text('Save'));
    expect(_row('Replace kitchen tap'), findsOneWidget);
  });

  testWidgets('the sidebar switches the area', (tester) async {
    await _show(tester);
    await _tap(tester, _navItem('Customers'));
    expect(_inHeader('Customers'), findsOneWidget);
    expect(_row('Linden House'), findsOneWidget);
    expect(_row('Boiler service'), findsNothing);
    expect(
      tester.widget<RefractionNavItem>(_navItem('Customers')).selected,
      isTrue,
    );
  });

  testWidgets('on a phone the bottom bar holds every area', (tester) async {
    await _show(tester, size: _phone);
    final bar = find.byType(RefractionBottomNav);
    expect(tester.widget<RefractionBottomNav>(bar).tabs, hasLength(5));
    expect(find.byType(RefractionNavItem), findsNothing);

    await _tap(tester, find.descendant(of: bar, matching: find.text('Parts')));
    expect(_inHeader('Parts'), findsOneWidget);
    expect(_row('Kitchen tap, chrome'), findsOneWidget);
  });

  testWidgets('on a phone settings is in the account menu', (tester) async {
    await _show(tester, size: _phone);
    await _tap(tester, find.text('AC'));
    await _tap(tester, find.text('Settings'));
    expect(_inHeader('Settings'), findsOneWidget);
    expect(_row('Members'), findsOneWidget);
  });

  testWidgets('a tablet starts with a rail, which opens', (tester) async {
    await _show(tester, size: const Size(900, 1100));
    double sidebar() => tester
        .widget<RefractionAppShell>(find.byType(RefractionAppShell))
        .leftSidebarWidth;
    expect(sidebar(), 64);
    expect(tester.takeException(), isNull);

    await _tap(tester, _iconButton('Expand sidebar'));
    expect(sidebar(), 256);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the search leads to an entry of another area', (tester) async {
    await _show(tester);
    await _tap(tester, find.text('Search or jump to…').first);
    await tester.enterText(find.byType(EditableText), 'shelf b4');
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(_inHeader('Parts'), findsOneWidget);
    expect(
      tester
          .widgetList<RefractionListItem>(find.byType(RefractionListItem))
          .where((row) => row.selected),
      hasLength(1),
    );
  });

  testWidgets('a notification opens its area and closes the list', (
    tester,
  ) async {
    await _show(tester);
    await _tap(tester, _iconButton('Notifications, 2 unread'));
    await _tap(tester, find.text('Invoice 0231 is overdue'));
    expect(_inHeader('Invoices'), findsOneWidget);
    expect(find.text('Mark all read'), findsNothing);
    expect(_iconButton('Notifications, 1 unread'), findsOneWidget);
  });

  testWidgets('another workspace shows its own entries', (tester) async {
    await _show(tester);
    await _tap(tester, find.text('Maple Row Repairs'));
    await _tap(tester, find.text('Oak Lane Lettings'));
    expect(_row('Change of locks'), findsOneWidget);
    expect(_row('Boiler service'), findsNothing);
  });

  testWidgets('signing out leaves the frame', (tester) async {
    await _show(tester);
    await _tap(tester, find.text('AC'));
    await _tap(tester, find.text('Sign out'));
    expect(find.byType(RefractionAppShell), findsNothing);
    expect(find.text('You are signed out'), findsOneWidget);
  });

  testWidgets('an empty area offers its action once, and it works', (
    tester,
  ) async {
    await _show(tester, state: AppFrameState.empty);
    expect(find.text('No jobs yet'), findsOneWidget);
    await _tap(tester, find.text('New job'));
    await tester.enterText(find.byType(EditableText), 'Replace kitchen tap');
    await _tap(tester, find.text('Save'));
    expect(_row('Replace kitchen tap'), findsOneWidget);
  });

  testWidgets('an error offers to load again', (tester) async {
    await _show(tester, state: AppFrameState.error);
    expect(find.text('Jobs could not be loaded'), findsOneWidget);
    await _tap(tester, find.text('Try again'));
    expect(_row('Boiler service'), findsOneWidget);
  });
}
