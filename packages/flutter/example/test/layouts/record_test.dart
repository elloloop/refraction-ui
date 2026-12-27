import 'package:example/layouts/record.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _phone = Size(390, 844);
const _desktop = Size(1280, 800);

/// The whole page without scrolling.
const _tall = Size(1280, 1600);

/// Not `pumpAndSettle`: the grey lines of the loading state never come to rest,
/// and it would wait until a snackbar has gone.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

Future<void> _show(
  WidgetTester tester, {
  RecordState state = RecordState.ready,
  Size size = _tall,
  RefractionThemeData? theme,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    RefractionTheme(
      data: theme ?? RefractionThemeData.minimalLight(),
      child: MaterialApp(home: RecordLayout(state: state)),
    ),
  );
  await _settle(tester);
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.tap(target);
  await _settle(tester);
}

Finder _iconButton(String label) => find.byWidgetPredicate(
  (widget) => widget is RefractionIconButton && widget.label == label,
);

Finder _status(String label) => find.descendant(
  of: find.byType(RefractionStatusBadge),
  matching: find.text(label),
);

/// The field of the one fact that is being changed.
final _editor = find.descendant(
  of: find.byType(RefractionInput),
  matching: find.byType(EditableText),
);

final _note = find.descendant(
  of: find.byType(RefractionTextarea),
  matching: find.byType(EditableText),
);

void main() {
  for (final (width, size) in [('phone', _phone), ('desktop', _desktop)]) {
    for (final (mode, theme) in [
      ('light', RefractionThemeData.minimalLight()),
      ('dark', RefractionThemeData.minimalDark()),
    ]) {
      for (final state in RecordState.values) {
        testWidgets('${state.name} fits a $width in $mode', (tester) async {
          await _show(tester, state: state, size: size, theme: theme);
          expect(tester.takeException(), isNull);
          expect(
            find.descendant(
              of: find.byType(RefractionPageHeader),
              matching: find.text('Order 10482'),
            ),
            findsOneWidget,
          );
        });
      }
    }
  }

  testWidgets('the main action takes the order to its next step', (
    tester,
  ) async {
    await _show(tester);
    expect(_status('To pack'), findsOneWidget);

    await _tap(tester, find.text('Mark as packed'));
    expect(_status('Packed'), findsOneWidget);
    expect(find.text('You marked the order as packed'), findsOneWidget);

    await _tap(tester, find.text('Mark as shipped'));
    expect(_status('Shipped'), findsOneWidget);
    expect(find.textContaining('Mark as'), findsNothing);
    // Nothing of a shipped order can be changed.
    expect(find.byType(RefractionDatePicker), findsNothing);
    await _tap(tester, find.text('PO-7714'));
    expect(_editor, findsNothing);
  });

  testWidgets('a step can be undone, and what changed since stays', (
    tester,
  ) async {
    await _show(tester);
    await _tap(tester, find.text('Mark as packed'));
    await tester.enterText(_note, 'Call before delivery');
    await _tap(tester, find.text('Add note'));
    await _tap(tester, find.text('Undo'));

    expect(_status('To pack'), findsOneWidget);
    expect(find.text('You marked the order as packed'), findsNothing);
    expect(find.text('Call before delivery'), findsOneWidget);
  });

  testWidgets('a choice from the menu of a fact saves it', (tester) async {
    await _show(tester);
    expect(find.text(r'$259.86'), findsNWidgets(2));

    await _tap(tester, find.text('Standard'));
    await _tap(tester, find.text('Express'));
    expect(find.text(r'$275.86'), findsNWidgets(2));
    expect(find.text('You changed delivery'), findsOneWidget);
    expect(find.text('From Standard to Express'), findsOneWidget);
  });

  testWidgets('a day in the calendar of a fact saves it', (tester) async {
    await _show(tester);
    await _tap(tester, find.text('May 8, 2026'));
    await _tap(tester, find.text('15'));
    expect(find.text('May 15, 2026'), findsOneWidget);
    expect(find.text('From May 8, 2026 to May 15, 2026'), findsOneWidget);
  });

  testWidgets('Enter, Save and leaving the field save a fact', (tester) async {
    await _show(tester);
    await _tap(tester, find.text('PO-7714'));
    await tester.enterText(_editor, 'PO-8800');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await _settle(tester);
    expect(_editor, findsNothing);
    expect(find.text('From PO-7714 to PO-8800'), findsOneWidget);

    await _tap(tester, find.text('PO-8800'));
    await tester.enterText(_editor, '');
    await _tap(tester, find.text('Save'));
    expect(_editor, findsNothing);
    expect(find.text('Add a reference'), findsOneWidget);
    expect(find.text('From PO-8800 to nothing'), findsOneWidget);

    await _tap(tester, find.text('Add a note for the driver'));
    await tester.enterText(_editor, 'Ring twice');
    await _tap(tester, find.text('Practice manager'));
    expect(_editor, findsNothing);
    expect(find.text('Ring twice'), findsOneWidget);
  });

  testWidgets('Escape and Cancel put the old value back', (tester) async {
    await _show(tester);
    for (final cancel in [
      () => tester.sendKeyEvent(LogicalKeyboardKey.escape),
      () => tester.tap(find.text('Cancel')),
    ]) {
      await _tap(tester, find.text('PO-7714'));
      await tester.enterText(_editor, 'PO-8800');
      await cancel();
      await _settle(tester);
      expect(_editor, findsNothing);
      expect(find.text('PO-7714'), findsOneWidget);
      expect(find.text('You changed customer reference'), findsNothing);
    }
  });

  testWidgets('a note is added to the history, an empty one is not', (
    tester,
  ) async {
    await _show(tester);
    await _tap(tester, find.text('Add note'));
    expect(find.text('Write the note first.'), findsOneWidget);
    expect(find.text('You added a note'), findsNothing);

    await tester.enterText(_note, 'Call before delivery');
    await _tap(tester, find.text('Add note'));
    expect(find.text('You added a note'), findsOneWidget);
    expect(find.text('Call before delivery'), findsOneWidget);
  });

  testWidgets('canceling the order asks first', (tester) async {
    await _show(tester);
    await _tap(tester, _iconButton('More actions'));
    await _tap(tester, find.text('Cancel order…'));
    expect(find.text('Cancel order 10482?'), findsOneWidget);
    await _tap(tester, find.text('Keep order'));
    expect(_status('To pack'), findsOneWidget);

    await _tap(tester, _iconButton('More actions'));
    await _tap(tester, find.text('Cancel order…'));
    await _tap(tester, find.text('Cancel order'));
    expect(_status('Canceled'), findsOneWidget);
    expect(find.text('Mark as packed'), findsNothing);
  });

  testWidgets('loading shows the labels without the values', (tester) async {
    await _show(tester, state: RecordState.loading);
    expect(find.text('Ship by'), findsOneWidget);
    expect(find.text('Activity'), findsOneWidget);
    expect(find.byType(RefractionSkeleton), findsWidgets);
    expect(find.text('Mark as packed'), findsNothing);
  });

  testWidgets('an empty order offers to add items', (tester) async {
    await _show(tester, state: RecordState.empty);
    expect(_status('Draft'), findsOneWidget);
    expect(find.text('No items yet'), findsOneWidget);

    await _tap(tester, find.text('Add items'));
    expect(_status('To pack'), findsOneWidget);
    expect(find.text('Digital thermometer'), findsOneWidget);
    expect(find.text('Mark as packed'), findsOneWidget);
  });

  testWidgets('an order that did not load can be tried again', (tester) async {
    await _show(tester, state: RecordState.error);
    expect(find.text('This order could not be loaded'), findsOneWidget);
    expect(find.text('Mark as packed'), findsNothing);

    await _tap(tester, find.text('Try again'));
    expect(find.text('This order could not be loaded'), findsNothing);
    expect(find.text('Mark as packed'), findsOneWidget);
  });
}
