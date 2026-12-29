import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:flutter/services.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets('RefractionTerminal renders terminal lines correctly', (
    WidgetTester tester,
  ) async {
    final lines = [
      const TerminalLine(kind: TerminalLineKind.info, text: 'Starting...'),
      const TerminalLine(kind: TerminalLineKind.command, text: 'echo hello'),
      const TerminalLine(kind: TerminalLineKind.stdout, text: 'hello'),
      const TerminalLine(kind: TerminalLineKind.stderr, text: 'error occurred'),
      const TerminalLine(kind: TerminalLineKind.success, text: 'done'),
    ];

    await tester.pumpWidget(
      buildTestApp(RefractionTerminal(lines: lines, promptSymbol: '❯')),
    );

    expect(find.text('Starting...'), findsOneWidget);
    expect(find.text('hello'), findsOneWidget);
    expect(find.text('error occurred'), findsOneWidget);
    expect(find.text('done'), findsOneWidget);

    // Verify that the command line renders with the prompt symbol inside a RichText
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText().contains('echo hello'),
      ),
      findsOneWidget,
    );
  });

  const run = [
    TerminalLine(kind: TerminalLineKind.command, text: 'tide build'),
    TerminalLine(kind: TerminalLineKind.stdout, text: 'Reading 214 stations'),
    TerminalLine(kind: TerminalLineKind.stdout, text: ''),
    TerminalLine(kind: TerminalLineKind.stderr, text: 'Lerwick: no reading'),
    TerminalLine(kind: TerminalLineKind.success, text: 'Built 213 tables'),
    TerminalLine(kind: TerminalLineKind.command, text: 'tide check'),
    TerminalLine(kind: TerminalLineKind.info, text: 'Done in 2.4 s'),
  ];

  testWidgets('An empty line keeps its height, an empty terminal one line', (
    tester,
  ) async {
    Future<double> height(List<TerminalLine> lines) async {
      await tester.pumpWidget(themed(RefractionTerminal(lines: lines)));
      return tester.getSize(find.byType(RefractionTerminal)).height;
    }

    const blank = TerminalLine(kind: TerminalLineKind.stdout, text: '');
    const word = TerminalLine(kind: TerminalLineKind.stdout, text: 'word');
    expect(await height([word, blank, word]), await height([word, word, word]));
    expect(await height([]), await height([word]));
  });

  testWidgets('Arrow keys scroll what does not fit', (tester) async {
    await tester.pumpWidget(
      themed(
        const RefractionTerminal(
          lines: [...run, ...run, ...run],
          maxHeight: TerminalMaxHeight.sm,
        ),
      ),
    );
    await tester.pump();
    final scroll = tester.widget<SingleChildScrollView>(
      find.byType(SingleChildScrollView),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    expect(scroll.controller!.offset, greaterThan(0));
  });

  testWidgets(
    'A command wraps beside its prompt, from the left on every page',
    (tester) async {
      await tester.pumpWidget(
        themed(
          RefractionTerminal(
            lines: [
              TerminalLine(
                kind: TerminalLineKind.command,
                text: 'tide ${'word ' * 30}',
              ),
            ],
          ),
          direction: TextDirection.rtl,
          width: 300,
        ),
      );
      final prompt = tester.getRect(find.text(r'$ '));
      final command = tester.getRect(find.textContaining('tide'));
      expect(command.height, greaterThan(prompt.height));
      expect(command.left, prompt.right);
      // The outline and the room beside the lines.
      expect(
        prompt.left,
        tester.getRect(find.byType(RefractionTerminal)).left + 17,
      );
    },
  );

  testWidgets('Says the lines that are added', (tester) async {
    Future<void> show(List<TerminalLine> lines) => tester.pumpWidget(
      themed(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(supportsAnnounce: true),
            child: RefractionTerminal(lines: lines),
          ),
        ),
      ),
    );
    await show(run.sublist(0, 2));
    await show(run.sublist(0, 2));
    expect(tester.takeAnnouncements(), isEmpty);
    await show(run.sublist(0, 5));
    expect(
      tester.takeAnnouncements().single.message,
      'Lerwick: no reading\nBuilt 213 tables',
    );
  });

  testWidgets('Has a name for a screen reader', (tester) async {
    await tester.pumpWidget(themed(const RefractionTerminal(lines: run)));
    expect(find.bySemanticsLabel('Terminal output'), findsOneWidget);
    await tester.pumpWidget(
      themed(const RefractionTerminal(lines: run, semanticLabel: 'Build')),
    );
    expect(find.bySemanticsLabel('Build'), findsOneWidget);
  });

  testWidgets('Its style sets the greatest height and the ring', (
    tester,
  ) async {
    const red = Color(0xFFAA0000);
    await tester.pumpWidget(
      themed(
        const RefractionTerminal(
          lines: run,
          style: RefractionTerminalStyle(maxHeight: 100, focusRingColor: red),
        ),
      ),
    );
    await tester.pump();
    expect(tester.getSize(find.byType(RefractionTerminal)).height, 100);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(
      find.byType(RefractionTerminal),
      // The outline, then the ring.
      paints
        ..drrect()
        ..drrect(color: red),
    );
  });

  testWidgets('Fits beside something that does not limit its width', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(const Row(children: [RefractionTerminal(lines: run)])),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Its style beats the style of the theme, which beats the tokens',
    (tester) async {
      Color? fill() =>
          (tester.widget<Container>(find.byType(Container).first).decoration!
                  as BoxDecoration)
              .color;
      TextStyle passed() =>
          tester.widget<Text>(find.text('Built 213 tables')).style!;
      const red = Color(0xFFAA0000);
      const blue = Color(0xFF0000AA);
      final tokens = RefractionThemeData.light();

      await tester.pumpWidget(
        themed(const RefractionTerminal(lines: run), theme: tokens),
      );
      expect(fill(), tokens.colors.card);
      expect(passed().color, tokens.colors.successText);

      final theme = tokens.copyWith(
        componentStyles: const [
          RefractionTerminalStyle(
            background: red,
            borderRadius: BorderRadius.zero,
            successStyle: TextStyle(color: red, fontSize: 18),
          ),
        ],
      );
      await tester.pumpWidget(
        themed(const RefractionTerminal(lines: run), theme: theme),
      );
      expect(fill(), red);
      expect(passed().color, red);

      await tester.pumpWidget(
        themed(
          const RefractionTerminal(
            lines: run,
            style: RefractionTerminalStyle(
              background: blue,
              successStyle: TextStyle(color: blue),
            ),
          ),
          theme: theme,
        ),
      );
      expect(fill(), blue);
      expect(passed().color, blue);
      expect(passed().fontSize, 18);
      expect(tester.takeException(), isNull);
    },
  );

  expectReadableInEveryTheme(
    'A terminal',
    () => Column(
      children: [
        const RefractionTerminal(lines: run),
        RefractionTerminal(
          promptSymbol: '~/almanac ❯',
          lines: [
            TerminalLine(
              kind: TerminalLineKind.command,
              text: 'tide publish --to=https://example.com/${'winter/' * 12}',
            ),
          ],
        ),
      ],
    ),
    size: const Size(360, 700),
  );

  testWidgets('a style can correct one of the heights', (tester) async {
    const style = RefractionTerminalStyle(
      sizes: {TerminalMaxHeight.sm: RefractionTerminalStyle(maxHeight: 60)},
    );
    double height() => tester.getSize(find.byType(RefractionTerminal)).height;
    Widget terminal(TerminalMaxHeight maxHeight) => buildTestApp(
      Align(
        alignment: Alignment.topLeft,
        child: RefractionTerminal(
          maxHeight: maxHeight,
          style: style,
          lines: [
            for (var i = 0; i < 40; i++)
              TerminalLine(kind: TerminalLineKind.stdout, text: 'line $i'),
          ],
        ),
      ),
    );
    await tester.pumpWidget(terminal(TerminalMaxHeight.sm));
    expect(height(), 60);
    await tester.pumpWidget(terminal(TerminalMaxHeight.md));
    expect(height(), 320);
  });

  testWidgets('Tabs stand on columns of four', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionTerminal(
          lines: [TerminalLine(kind: TerminalLineKind.stdout, text: 'ab\tc')],
        ),
      ),
    );
    expect(find.text('ab  c'), findsOneWidget);
  });

  testWidgets('The lines can be selected, and the ring stands outside', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp(const RefractionTerminal(lines: run)));
    expect(find.byType(SelectionArea), findsOneWidget);
    expect(
      find.ancestor(
        of: find.byType(ClipRRect),
        matching: find.byType(RefractionTerminal),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Large text is drawn whole', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2)),
          child: RefractionTerminal(lines: run),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.text('Built 213 tables')).height,
      greaterThan(30),
    );
  });
}
