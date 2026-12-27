import 'dart:async';

import 'package:example/layouts/form_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

Future<void> _show(
  WidgetTester tester, {
  Size size = const Size(1280, 800),
  RefractionThemeData? theme,
  FormPageLayoutState state = FormPageLayoutState.ready,
  Future<FormPageErrors> Function(FormPageValues values)? onSave,
  VoidCallback? onLeave,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    RefractionTheme(
      data: theme ?? RefractionThemeData.refractionLight(),
      child: MaterialApp(
        home: onSave == null
            ? FormPageLayout(state: state, onLeave: onLeave)
            : FormPageLayout(state: state, onSave: onSave, onLeave: onLeave),
      ),
    ),
  );
  await tester.pump();
}

Finder _field(FormPageField field) => find.descendant(
  of: find.byWidgetPredicate(
    (widget) => widget is RefractionField && widget.label == field.label,
  ),
  matching: find.byType(TextField),
);

Future<void> _enter(
  WidgetTester tester,
  FormPageField field,
  String text,
) async {
  await tester.ensureVisible(_field(field));
  await tester.enterText(_field(field), text);
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, String text) async {
  final target = find.text(text);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

/// The control with the focus is inside [field].
bool _hasFocus(FormPageField field) => FocusManager
    .instance
    .primaryFocus!
    .ancestors
    .any((node) => node.debugLabel == field.name);

Future<FormPageErrors> _accept(FormPageValues _) async => const {};

void main() {
  final themes = {
    'light': RefractionThemeData.refractionLight(),
    'dark': RefractionThemeData.refractionDark(),
  };
  for (final MapEntry(key: name, value: theme) in themes.entries) {
    for (final size in const [
      Size(390, 844),
      Size(768, 1024),
      Size(1280, 800),
    ]) {
      for (final state in FormPageLayoutState.values) {
        testWidgets('${state.name} fits ${size.width.toInt()} in $name', (
          tester,
        ) async {
          await _show(tester, size: size, theme: theme, state: state);

          expect(tester.takeException(), isNull);
          expect(
            find.text(
              state == FormPageLayoutState.empty
                  ? 'New workshop'
                  : 'Edit workshop',
            ),
            findsWidgets,
          );
          expect(
            find.text('Loading the workshop'),
            findsNothing,
            reason: 'it is only read out',
          );
        });
      }
    }
  }

  testWidgets('it saves the changes and says so', (tester) async {
    final saved = <FormPageValues>[];
    final answer = Completer<FormPageErrors>();
    await _show(
      tester,
      onSave: (values) {
        saved.add(values);
        return answer.future;
      },
    );
    expect(find.text('No unsaved changes'), findsOneWidget);

    await _enter(tester, FormPageField.price, '48');
    expect(find.text('1 unsaved change'), findsOneWidget);
    expect(find.text(r'$48 a person'), findsOneWidget);

    await tester.tap(find.text('Save changes'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Saving…'), findsOneWidget);

    answer.complete(const {});
    await tester.pumpAndSettle();
    expect(find.textContaining('Changes saved at'), findsOneWidget);
    expect(saved.single.price, '48');
  });

  testWidgets('a refused save goes to the summary, and that to the field', (
    tester,
  ) async {
    var saves = 0;
    await _show(
      tester,
      onSave: (values) async {
        saves++;
        return const {};
      },
    );
    await _enter(tester, FormPageField.name, '');
    await _enter(tester, FormPageField.places, '3');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(saves, 0);
    expect(find.text('Fix 2 fields to save'), findsOneWidget);
    expect(find.text('2 fields to fix'), findsOneWidget);
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'Error summary');

    // The first is the link, the second is under the field.
    const message = '5 people have booked. Enter 5 or more.';
    expect(find.text(message), findsNWidgets(2));
    await tester.tap(find.text(message).first);
    await tester.pumpAndSettle();
    expect(_hasFocus(FormPageField.places), isTrue);

    await _enter(tester, FormPageField.places, '8');
    expect(find.text('Fix 1 field to save'), findsOneWidget);
    expect(find.text('Places: fixed'), findsOneWidget);

    await _enter(tester, FormPageField.name, 'Bowls');
    expect(find.text('All fixed. Save again.'), findsOneWidget);

    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(saves, 1);
    expect(find.text('All fixed. Save again.'), findsNothing);
  });

  testWidgets('a field is checked when people leave it, not before', (
    tester,
  ) async {
    await _show(tester);
    await _enter(tester, FormPageField.price, 'about 40');
    expect(find.text('Enter an amount like 45 or 45.50'), findsNothing);

    await _enter(tester, FormPageField.places, '12');
    await tester.pumpAndSettle();
    expect(find.text('Enter an amount like 45 or 45.50'), findsOneWidget);
  });

  testWidgets('a smaller room checks the places again', (tester) async {
    await _show(tester);
    await _tap(tester, 'Kiln room, 8 seats');
    expect(
      find.text(
        'Kiln room has 8 seats. Enter 8 or fewer, or choose a larger room.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('what the server refuses is listed too', (tester) async {
    await _show(tester);
    await _tap(tester, 'Courtyard, 20 seats');
    await tester.tap(find.text('Save changes'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('Fix 1 field to save'), findsOneWidget);
    expect(
      find.text('Courtyard is taken on March 13. Choose another room or date.'),
      findsNWidgets(2),
    );
  });

  testWidgets('a failed save keeps everything and can be tried again', (
    tester,
  ) async {
    var isOffline = true;
    await _show(
      tester,
      onSave: (values) async {
        if (isOffline) throw StateError('offline');
        return const {};
      },
    );
    await _enter(tester, FormPageField.price, '48');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('The changes were not saved'), findsOneWidget);
    expect(find.text('48'), findsOneWidget);

    isOffline = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('The changes were not saved'), findsNothing);
    expect(find.textContaining('Changes saved at'), findsOneWidget);
  });

  testWidgets('it asks before unsaved changes are lost', (tester) async {
    var left = 0;
    await _show(tester, onLeave: () => left++);
    await _enter(tester, FormPageField.price, '48');

    await _tap(tester, 'Cancel');
    expect(find.text('Leave without saving?'), findsOneWidget);
    expect(
      find.text('You have 1 unsaved change. It will be lost.'),
      findsOneWidget,
    );
    await _tap(tester, 'Keep editing');
    expect(left, 0);
    expect(find.text('48'), findsOneWidget);

    await _tap(tester, 'Cancel');
    await _tap(tester, 'Discard changes');
    expect(left, 1);
  });

  testWidgets('the back gesture asks too', (tester) async {
    await _show(tester);
    await _enter(tester, FormPageField.price, '48');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Leave without saving?'), findsOneWidget);
  });

  testWidgets('without changes it leaves at once', (tester) async {
    var left = 0;
    await _show(tester, onLeave: () => left++);
    await _tap(tester, 'Cancel');
    expect(find.text('Leave without saving?'), findsNothing);
    expect(left, 1);
  });

  testWidgets('a new workshop starts empty and lists what is missing', (
    tester,
  ) async {
    await _show(tester, state: FormPageLayoutState.empty, onSave: _accept);
    expect(find.text('No name yet'), findsOneWidget);

    await _tap(tester, 'Create workshop');
    expect(find.text('Fix 7 fields to save'), findsOneWidget);

    const missing = {
      FormPageField.name: 'Enter a name for the workshop',
      FormPageField.category: 'Choose a category',
      FormPageField.date: 'Choose a date',
      FormPageField.start: 'Choose a start time',
      FormPageField.room: 'Choose a room',
      FormPageField.places: 'Enter how many places there are',
      FormPageField.price: 'Enter a price, or 0 for a free workshop',
    };
    for (final MapEntry(key: field, value: message) in missing.entries) {
      // The summary is above the fields, so its link is the first.
      final link = find.text(message).first;
      await tester.ensureVisible(link);
      await tester.pumpAndSettle();
      await tester.tap(link);
      await tester.pumpAndSettle();
      expect(_hasFocus(field), isTrue, reason: field.label);
    }
  });
}
