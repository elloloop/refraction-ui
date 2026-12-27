import 'package:example/layouts/board.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _desktop = Size(1280, 800);

/// High enough for every card: a column builds only those on show.
const _tall = Size(1280, 1100);
const _phone = Size(390, 844);

Future<void> _show(
  WidgetTester tester, {
  Size size = _desktop,
  RefractionThemeData? data,
  BoardState state = BoardState.ready,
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
        home: BoardLayout(state: state),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _column(String title) => find.byWidgetPredicate(
  (widget) => widget is RefractionKanbanColumn && widget.def.title == title,
);

Finder _in(String stage, String text) =>
    find.descendant(of: _column(stage), matching: find.text(text));

Finder _menuOf(String title) => find.byWidgetPredicate(
  (widget) => widget is RefractionIconButton && widget.label == 'Move $title',
);

/// The titles in a stage, from the top. Every card has one menu button.
List<String> _titles(WidgetTester tester, String stage) => [
  for (final button in tester.widgetList<RefractionIconButton>(
    find.descendant(
      of: _column(stage),
      matching: find.byType(RefractionIconButton),
    ),
  ))
    button.label.replaceFirst('Move ', ''),
];

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.tap(target);
  await tester.pumpAndSettle();
}

/// Waits for a moved card, and not until the notice about it has gone again.
Future<void> _landed(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _choose(WidgetTester tester, String title, String choice) async {
  await tester.tap(_menuOf(title));
  await _landed(tester);
  // The board may have the same word.
  await tester.tap(
    find.descendant(
      of: find.byType(RefractionDropdownMenu),
      matching: find.text(choice),
    ),
  );
  await _landed(tester);
}

void main() {
  for (final (width, size) in [('phone', _phone), ('desktop', _desktop)]) {
    for (final (mode, data) in [
      ('light', RefractionThemeData.minimalLight()),
      ('dark', RefractionThemeData.minimalDark()),
    ]) {
      testWidgets('shows every state on a $width in $mode', (tester) async {
        for (final (state, text) in [
          (BoardState.ready, 'Rear brake rubs on the rim'),
          (BoardState.loading, null),
          (BoardState.empty, 'No repairs yet'),
          (BoardState.error, 'The board did not load'),
        ]) {
          await _show(tester, size: size, data: data, state: state);
          expect(find.text('Repairs'), findsOneWidget, reason: '$state');
          expect(tester.takeException(), isNull, reason: '$state');
          if (text == null) {
            expect(find.byType(RefractionSkeleton), findsWidgets);
          } else {
            expect(find.text(text), findsOneWidget);
          }
        }
      });
    }
  }

  testWidgets('shows the limit and the room of each stage', (tester) async {
    await _show(tester);

    expect(_in('Repair', 'Full: 3 of 3. Finish one first.'), findsOneWidget);
    expect(_in('Test', 'Limit 2. Room for 2 more.'), findsOneWidget);
    expect(_in('Test', 'Move a finished repair here.'), findsOneWidget);
    expect(_in('Repair', 'Late, due 12 May'), findsOneWidget);
  });

  testWidgets('scrolls the board sideways and not the page', (tester) async {
    await _show(tester, size: const Size(800, 700));
    expect(tester.takeException(), isNull);
    final title = tester.getTopLeft(find.text('Repairs'));
    expect(tester.getTopLeft(_column('Ready')).dx, greaterThan(800));

    await tester.ensureVisible(_column('Ready'));
    await tester.pumpAndSettle();
    expect(tester.getTopRight(_column('Ready')).dx, lessThanOrEqualTo(800));
    expect(tester.getTopLeft(find.text('Repairs')), title);
  });

  testWidgets('adds a repair at the end of a stage', (tester) async {
    await _show(tester);
    await _tap(tester, find.text('New repair'));

    await _tap(tester, find.text('Add'));
    expect(
      find.text('Write what needs doing, such as “New brake pads”.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.descendant(
        of: _column('Waiting'),
        matching: find.byType(EditableText),
      ),
      'New brake pads',
    );
    await _tap(tester, find.text('Add'));
    expect(_titles(tester, 'Waiting').last, 'New brake pads');

    await _tap(tester, find.text('Cancel'));
    expect(find.text('What needs doing?'), findsNothing);
  });

  testWidgets('adds with Enter and leaves with Escape', (tester) async {
    await _show(tester);
    await _tap(tester, find.text('New repair'));
    // Without a tap on the field: it has the focus already.
    tester.testTextInput.enterText('New brake pads');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(_titles(tester, 'Waiting').last, 'New brake pads');

    tester.testTextInput.enterText('New grips');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(_titles(tester, 'Waiting').last, 'New grips');

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('What needs doing?'), findsNothing);
  });

  testWidgets('starts the first repair from an empty board', (tester) async {
    await _show(tester, state: BoardState.empty);
    await _tap(tester, find.text('New repair'));
    expect(_in('Waiting', 'What needs doing?'), findsOneWidget);
  });

  testWidgets('moves a card with its menu, and back', (tester) async {
    await _show(tester, size: _tall);
    await _choose(tester, 'Gears skip under load', 'Test');

    expect(_titles(tester, 'Test'), ['Gears skip under load']);
    expect(find.text('Moved to Test'), findsOneWidget);
    expect(_in('Repair', 'Limit 3. Room for 1 more.'), findsOneWidget);

    await _tap(tester, find.text('Undo'));
    expect(_titles(tester, 'Repair').first, 'Gears skip under load');
    expect(_titles(tester, 'Test'), isEmpty);
  });

  testWidgets('warns about a full stage and lets the card in', (tester) async {
    await _show(tester, size: _tall);
    await _choose(tester, 'Rear brake rubs on the rim', 'Repair (full)');

    expect(
      find.text('Moved to Repair: 4 of 3, over the limit'),
      findsOneWidget,
    );
    expect(_titles(tester, 'Repair').first, 'Rear brake rubs on the rim');
    expect(_in('Repair', 'Over: 4 of 3. Finish one first.'), findsOneWidget);
  });

  testWidgets('changes the order in a stage with the menu', (tester) async {
    await _show(tester, size: _tall);
    await _choose(tester, 'Fit a new motor cable', 'Move up');
    expect(_titles(tester, 'Repair'), [
      'Fit a new motor cable',
      'Gears skip under load',
      'Straighten the fork',
    ]);

    await _choose(tester, 'Gears skip under load', 'Move down');
    expect(_titles(tester, 'Repair').last, 'Gears skip under load');
  });

  testWidgets('moves a card with the mouse', (tester) async {
    await _show(tester);
    final mouse = await tester.startGesture(
      tester.getCenter(find.text('Gears skip under load')),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveBy(const Offset(30, 0));
    await tester.pump();
    // The upper half of the first card: it lands above that one.
    await mouse.moveTo(
      tester.getTopLeft(find.text('Puncture and new tube')) +
          const Offset(20, 2),
    );
    await tester.pump();
    await mouse.up();
    await _landed(tester);

    expect(_titles(tester, 'Ready'), [
      'Gears skip under load',
      'Puncture and new tube',
      'Bleed both brakes',
    ]);
    expect(find.text('Moved to Ready'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('filters the cards and says how many are left', (tester) async {
    await _show(tester, size: _tall);
    await tester.enterText(find.byType(EditableText), 'mountain');
    await tester.pumpAndSettle();
    expect(find.text('2 of 10 repairs'), findsOneWidget);
    expect(_in('Waiting', 'No match in this stage.'), findsOneWidget);

    await tester.enterText(find.byType(EditableText), 'tandem');
    await tester.pumpAndSettle();
    expect(find.text('No repairs match'), findsOneWidget);

    await _tap(tester, find.text('Clear filters').last);
    expect(_titles(tester, 'Waiting'), hasLength(5));
  });

  testWidgets('opens a card beside the board and changes it', (tester) async {
    await _show(tester);
    await _tap(tester, find.text('Straighten the fork'));
    expect(find.text('Customer to approve price'), findsNWidgets(2));

    await tester.enterText(
      find.widgetWithText(RefractionInput, 'Nadia Haddad'),
      'Nadia Farah',
    );
    await _tap(tester, find.text('Close'));
    expect(_in('Repair', 'Orange gravel bike, Nadia Farah'), findsOneWidget);
  });

  testWidgets('shows one stage at a time on a phone', (tester) async {
    await _show(tester, size: _phone);
    expect(find.byType(RefractionKanbanColumn), findsOneWidget);
    expect(_titles(tester, 'Waiting'), isNotEmpty);

    await _tap(tester, find.text('Repair 3'));
    expect(_titles(tester, 'Repair'), hasLength(3));

    await _choose(tester, 'Gears skip under load', 'Test');
    expect(find.text('Repair 2'), findsOneWidget);
    expect(find.text('Test 1'), findsOneWidget);
  });

  testWidgets('loads the board again after an error', (tester) async {
    await _show(tester, state: BoardState.error, size: _tall);
    await _tap(tester, find.text('Try again'));
    expect(_titles(tester, 'Waiting'), hasLength(5));
  });
}
