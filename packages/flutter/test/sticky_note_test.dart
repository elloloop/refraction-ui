import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets('RefractionStickyNote renders text and author', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionStickyNote(
          text: 'This is a sticky note',
          author: 'Alice',
          color: StickyNoteColor.pink,
        ),
      ),
    );

    // Verify text is displayed
    expect(find.text('This is a sticky note'), findsOneWidget);

    // Verify author is displayed
    expect(find.text('Alice'), findsOneWidget);

    // Verify no text field exists when onTextChange is null
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets(
    'RefractionStickyNote renders editable text field when onTextChange is provided',
    (WidgetTester tester) async {
      String? changedText;

      await tester.pumpWidget(
        buildTestApp(
          RefractionStickyNote(
            text: 'Editable note',
            onTextChange: (val) => changedText = val,
          ),
        ),
      );

      // Verify text field exists
      final textFieldFinder = find.byType(TextField);
      expect(textFieldFinder, findsOneWidget);

      // Enter some text
      await tester.enterText(textFieldFinder, 'Updated text');
      await tester.pump();

      // Verify callback was triggered
      expect(changedText, equals('Updated text'));
    },
  );

  expectReadableInEveryTheme(
    'a sticky note in every color',
    () => Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        for (final color in StickyNoteColor.values) ...[
          RefractionStickyNote(color: color, text: 'Ship it', author: 'Ana'),
          SizedBox(
            width: 180,
            child: RefractionStickyNote(
              color: color,
              text: 'Edit me',
              onTextChange: (_) {},
              author: 'Ana',
            ),
          ),
        ],
      ],
    ),
  );

  testWidgets('keeps the field, and what is in it, as it gains the focus', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(RefractionStickyNote(text: 'Mine', onTextChange: (_) {})),
    );
    final before = tester.state(find.byType(TextField));
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(tester.state(find.byType(TextField)), same(before));
  });

  testWidgets('can be placed on a canvas, with a field or without', (
    tester,
  ) async {
    Offset? moved;
    await tester.pumpWidget(
      buildTestApp(
        Stack(
          children: [
            RefractionStickyNote(
              text: 'A line that is much longer than any note ought to be wide',
              author: 'Ana',
              x: 20,
              y: 30,
              draggable: true,
              onMove: (position) => moved = position,
            ),
            RefractionStickyNote(
              text: 'Editable',
              onTextChange: (_) {},
              x: 300,
              y: 30,
            ),
          ],
        ),
      ),
    );
    final box = tester.getRect(
      find
          .ancestor(of: find.text('Ana'), matching: find.byType(Container))
          .first,
    );
    expect(box.topLeft, const Offset(20, 30));
    expect(box.width, 240);

    await tester.drag(find.text('Ana'), const Offset(40, 0));
    await tester.pumpAndSettle();
    expect(moved!.dx, greaterThan(20));
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    final data = RefractionThemeData.minimalLight().copyWith(
      componentStyles: const [
        RefractionStickyNoteStyle(
          background: themed,
          foreground: themed,
          colors: {
            StickyNoteColor.pink: RefractionStickyNoteStyle(foreground: own),
          },
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: data,
          child: const Scaffold(
            body: Column(
              children: [
                RefractionStickyNote(text: 'Yellow'),
                RefractionStickyNote(text: 'Pink', color: StickyNoteColor.pink),
                RefractionStickyNote(
                  text: 'Own',
                  style: RefractionStickyNoteStyle(foreground: own),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    Color? colorOf(String text) =>
        tester.widget<Text>(find.text(text)).style!.color;
    expect(colorOf('Yellow'), themed);
    expect(colorOf('Pink'), own);
    expect(colorOf('Own'), own);
    final box =
        tester
                .widget<Container>(
                  find
                      .ancestor(
                        of: find.text('Own'),
                        matching: find.byType(Container),
                      )
                      .first,
                )
                .decoration!
            as BoxDecoration;
    expect(box.color, themed);
  });

  testWidgets('its shadow grows while it is dragged', (tester) async {
    const lifted = [BoxShadow(color: Color(0xFF112233), blurRadius: 9)];
    List<BoxShadow>? shadow() =>
        (tester
                    .widget<Container>(
                      find
                          .ancestor(
                            of: find.text('Drag me'),
                            matching: find.byType(Container),
                          )
                          .first,
                    )
                    .decoration!
                as BoxDecoration)
            .boxShadow;
    Future<void> show([RefractionStickyNoteStyle? style]) => tester.pumpWidget(
      buildTestApp(
        Center(
          child: RefractionStickyNote(
            text: 'Drag me',
            draggable: true,
            onMove: (_) {},
            style: style,
          ),
        ),
      ),
    );
    final theme = RefractionThemeData.minimalLight();

    await show();
    expect(shadow(), theme.elevationMd);
    final drag = await tester.startGesture(
      tester.getCenter(find.text('Drag me')),
    );
    await drag.moveBy(const Offset(40, 0));
    await tester.pump();
    expect(shadow(), theme.elevationLg);
    await show(const RefractionStickyNoteStyle(activeShadow: lifted));
    expect(shadow(), lifted);
    await drag.up();
    await tester.pump();
    expect(shadow(), theme.elevationMd);
  });

  testWidgets('names the note and its field for a screen reader', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestApp(RefractionStickyNote(text: 'Mine', onTextChange: (_) {})),
    );
    expect(tester.getSemantics(find.byType(TextField)).label, 'Note');
    await tester.pumpWidget(
      buildTestApp(
        RefractionStickyNote(
          text: 'Mine',
          semanticLabel: 'Risks',
          onTextChange: (_) {},
        ),
      ),
    );
    expect(tester.getSemantics(find.byType(TextField)).label, 'Risks');
    semantics.dispose();
  });

  testWidgets("content of its own has the note's text", (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionStickyNote(
          style: RefractionStickyNoteStyle(
            foreground: Color(0xFF112233),
            textStyle: TextStyle(fontSize: 20),
          ),
          child: Text('Own'),
        ),
      ),
    );
    final style = DefaultTextStyle.of(tester.element(find.text('Own'))).style;
    expect(style.color, const Color(0xFF112233));
    expect(style.fontSize, 20);
  });

  test('the colors follow each other in a circle', () {
    expect(StickyNoteColor.yellow.next, StickyNoteColor.pink);
    expect(StickyNoteColor.values.last.next, StickyNoteColor.values.first);
  });

  testWidgets('a note on a board stays inside its right edge', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const SizedBox(
          width: 300,
          height: 300,
          child: Stack(
            children: [
              RefractionStickyNote(
                x: 140,
                y: 10,
                text: 'A long line of words that would run off the board',
              ),
            ],
          ),
        ),
      ),
    );
    final words = find.textContaining('A long line');
    final board = tester.getRect(find.byType(Stack).last);
    expect(tester.getRect(words).right, lessThanOrEqualTo(board.right));
    expect(
      find.ancestor(of: words, matching: find.byType(SelectionArea)),
      findsOneWidget,
    );
  });
}
