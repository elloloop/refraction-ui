import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/selectable_words.dart';

// Words a person can select and copy, as those of a web page.

Widget app(Widget child, {bool area = false}) => MaterialApp(
  home: RefractionTheme(
    data: RefractionThemeData.minimalLight(),
    child: Scaffold(
      body: area
          ? SelectionArea(
              child: Align(alignment: Alignment.topLeft, child: child),
            )
          : Align(alignment: Alignment.topLeft, child: child),
    ),
  ),
);

/// What the last copy put on the clipboard.
String? copied;

/// Drags a mouse from before the first letter of [from] to after the last of
/// [to], and copies with the keyboard.
Future<void> selectAndCopy(WidgetTester tester, String from, String to) async {
  // Words in parts of their own are known to the area some frames later.
  await tester.pumpAndSettle();
  final gesture = await tester.startGesture(
    tester.getTopLeft(find.text(from)) + const Offset(1, 2),
    kind: PointerDeviceKind.mouse,
  );
  await tester.pump();
  await gesture.moveTo(
    tester.getBottomRight(find.text(to)) - const Offset(1, 2),
  );
  await tester.pump();
  await gesture.up();
  await tester.pump();
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pump();
}

void main() {
  setUp(() => copied = null);

  void listenToClipboard(WidgetTester tester) {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
  }

  testWidgets('copies lines on lines of their own', (tester) async {
    listenToClipboard(tester);
    await tester.pumpWidget(
      app(
        const SelectableWords(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text('first line'), Text('second line')],
          ),
        ),
      ),
    );
    await selectAndCopy(tester, 'first line', 'second line');
    expect(copied, 'first line\nsecond line');
  });

  testWidgets('copies words side by side with a space between', (tester) async {
    listenToClipboard(tester);
    await tester.pumpWidget(
      app(
        const SelectableWords(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [Text('Ada'), SizedBox(width: 8), Text('10:42')],
          ),
        ),
      ),
    );
    await selectAndCopy(tester, 'Ada', '10:42');
    expect(copied, 'Ada 10:42');
  });

  testWidgets('copies the rows of a list on lines of their own', (
    tester,
  ) async {
    listenToClipboard(tester);
    await tester.pumpWidget(
      app(
        SizedBox(
          height: 200,
          child: SelectableWords(
            child: ListView(
              children: const [
                SelectableLine(child: Text('one')),
                SelectableLine(child: Text('two')),
                SelectableLine(child: Text('three')),
              ],
            ),
          ),
        ),
      ),
    );
    await selectAndCopy(tester, 'one', 'three');
    expect(copied, 'one\ntwo\nthree');
  });

  testWidgets('leaves decoration out', (tester) async {
    listenToClipboard(tester);
    await tester.pumpWidget(
      app(
        const SelectableWords(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('above'),
              UnselectableWords(child: Text('Copy')),
              Text('below'),
            ],
          ),
        ),
      ),
    );
    await selectAndCopy(tester, 'above', 'below');
    expect(copied, 'above\nbelow');
  });

  testWidgets('stays unselectable where a part inside asks to be selected', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(const UnselectableWords(child: SelectableWords(child: Text('no')))),
    );
    expect(find.byType(SelectionArea), findsNothing);
  });

  testWidgets("adds no area inside the app's own", (tester) async {
    listenToClipboard(tester);
    await tester.pumpWidget(
      app(
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('the app'),
            SelectableWords(child: Text('the component')),
          ],
        ),
        area: true,
      ),
    );
    expect(find.byType(SelectionArea), findsOneWidget);
    await selectAndCopy(tester, 'the app', 'the component');
    expect(copied, 'the appthe component');
  });

  testWidgets('leaves presses, holds and scrolling to what is inside', (
    tester,
  ) async {
    var presses = 0;
    var holds = 0;
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      app(
        SizedBox(
          height: 120,
          child: SelectableWords(
            child: ListView(
              controller: scroll,
              children: [
                GestureDetector(
                  onTap: () => presses++,
                  onLongPress: () => holds++,
                  child: const Text('press me'),
                ),
                for (var i = 0; i < 20; i++) Text('row $i'),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('press me'));
    await tester.longPress(find.text('press me'));
    expect((presses, holds), (1, 1));
    await tester.drag(find.text('row 2'), const Offset(0, -60));
    await tester.pumpAndSettle();
    expect(scroll.offset, greaterThan(0));
  });

  testWidgets('selects a word that a finger holds', (tester) async {
    await tester.pumpWidget(app(const SelectableWords(child: Text('held'))));
    // Words in a part of their own are known to the area a frame later.
    await tester.pumpAndSettle();
    await tester.longPress(find.text('held'));
    await tester.pumpAndSettle();
    expect(find.text('Copy'), findsOneWidget);
  });

  testWidgets('is no tab stop of its own', (tester) async {
    await tester.pumpWidget(app(const SelectableWords(child: Text('words'))));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(
      FocusManager.instance.primaryFocus,
      isNot(isA<SelectionFocusNode>()),
    );
  });

  testWidgets("washes selected words in the theme's primary colour", (
    tester,
  ) async {
    await tester.pumpWidget(app(const SelectableWords(child: Text('words'))));
    final primary = RefractionThemeData.minimalLight().colors.primary;
    expect(
      tester.widget<RichText>(find.byType(RichText)).selectionColor,
      primary.withValues(alpha: 0.2),
    );
  });

  testWidgets('takes another wash for a surface of that colour', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const SelectableWords(color: Color(0x4DFFFFFF), child: Text('words')),
      ),
    );
    expect(
      tester.widget<RichText>(find.byType(RichText)).selectionColor,
      const Color(0x4DFFFFFF),
    );
  });

  testWidgets('shows the words where there is no overlay for a menu', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: SelectableWords(child: Text('bare')),
      ),
    );
    expect(find.text('bare'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('words in a row that opens leave it its press', (tester) async {
    var opened = 0;
    await tester.pumpWidget(
      app(
        RefractionListItem(
          onTap: () => opened++,
          title: const RefractionHighlightText('Harbour', terms: ['har']),
        ),
      ),
    );
    await tester.tap(find.byType(RefractionHighlightText));
    expect(opened, 1);
    expect(find.byType(SelectionArea), findsNothing);
  });

  testWidgets('a detector around the whole screen changes nothing', (
    tester,
  ) async {
    await tester.pumpWidget(
      GestureDetector(
        onTap: () {},
        child: app(
          const RefractionHighlightText('Harbour', terms: ['har']),
        ),
      ),
    );
    expect(find.byType(SelectionArea), findsOneWidget);
  });
}
