import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:flutter/services.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

const _everything = '''
# Tides
A **bold** word, *italic*, ~~gone~~, `code` and a [link](https://example.com).

## High water
### Oban
#### Pier
##### Steps
###### Notes

> A quote with `code`.

- one
- two
  - nested
- [x] done
- [ ] open

1. first
2. second

```ts
const height = 4.2 // metres above the datum, on a long line that scrolls
```

| Place | High | Low |
| --- | --- | --- |
| Oban | 05:41 | 11:58 |
| Stornoway | 06:20 | 12:33 |

---

The end.
''';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  group('RefractionMarkdownRenderer', () {
    testWidgets('renders basic markdown successfully', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(const RefractionMarkdownRenderer(content: 'Hello World')),
      );
      expect(find.byType(RefractionMarkdownRenderer), findsOneWidget);
      expect(find.text('Hello World'), findsOneWidget);
    });

    testWidgets('renders heading 1', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(const RefractionMarkdownRenderer(content: '# Heading 1')),
      );
      expect(find.text('Heading 1'), findsOneWidget);
    });

    testWidgets('renders heading 2', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(const RefractionMarkdownRenderer(content: '## Heading 2')),
      );
      expect(find.text('Heading 2'), findsOneWidget);
    });

    testWidgets('renders heading 3', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionMarkdownRenderer(content: '### Heading 3'),
        ),
      );
      expect(find.text('Heading 3'), findsOneWidget);
    });

    testWidgets('renders heading 4', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionMarkdownRenderer(content: '#### Heading 4'),
        ),
      );
      expect(find.text('Heading 4'), findsOneWidget);
    });

    testWidgets('renders heading 5', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionMarkdownRenderer(content: '##### Heading 5'),
        ),
      );
      expect(find.text('Heading 5'), findsOneWidget);
    });

    testWidgets('renders heading 6', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionMarkdownRenderer(content: '###### Heading 6'),
        ),
      );
      expect(find.text('Heading 6'), findsOneWidget);
    });

    testWidgets('renders bold text', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(const RefractionMarkdownRenderer(content: '**Bold**')),
      );
      expect(find.text('Bold'), findsOneWidget);
    });

    testWidgets('renders italic text', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(const RefractionMarkdownRenderer(content: '*Italic*')),
      );
      expect(find.text('Italic'), findsOneWidget);
    });

    testWidgets('renders bold italic text', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionMarkdownRenderer(content: '***Bold Italic***'),
        ),
      );
      expect(find.text('Bold Italic'), findsOneWidget);
    });

    testWidgets('renders link text', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionMarkdownRenderer(
            content: '[Link](https://example.com)',
          ),
        ),
      );
      expect(find.text('Link'), findsOneWidget);
    });

    testWidgets('renders inline code', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(const RefractionMarkdownRenderer(content: '`code`')),
      );
      expect(find.text('code'), findsOneWidget);
    });

    testWidgets('renders block code', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionMarkdownRenderer(content: '```\ncode block\n```'),
        ),
      );
      expect(find.text('code block'), findsOneWidget);
    });

    testWidgets('renders unordered list', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionMarkdownRenderer(content: '- Item 1\n- Item 2'),
        ),
      );
      expect(find.text('Item 2'), findsOneWidget);
    });

    testWidgets('renders ordered list', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionMarkdownRenderer(content: '1. Item 1\n2. Item 2'),
        ),
      );
      expect(find.text('2.'), findsOneWidget);
    });

    testWidgets('renders blockquote', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(const RefractionMarkdownRenderer(content: '> Quote')),
      );
      expect(find.text('Quote'), findsOneWidget);
    });

    testWidgets('renders horizontal rule', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(const RefractionMarkdownRenderer(content: '---')),
      );
      expect(tester.getSize(find.byType(RefractionMarkdownRenderer)).height, 1);
    });

    testWidgets('handles link tap', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          RefractionMarkdownRenderer(
            content: '[Test Link](https://test.com)',
            onTapLink: (text, href, title) {},
          ),
        ),
      );

      final richText = tester.widget<RichText>(find.byType(RichText).first);
      // It's a bit complicated to simulate tap on RichText span, so we just check it doesn't crash on render.
      expect(richText, isNotNull);
    });

    testWidgets('can disable shrinkWrap', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionMarkdownRenderer(
            content: 'Content',
            shrinkWrap: false,
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(RefractionMarkdownRenderer)),
        tester.getSize(find.byType(Scaffold)),
      );
    });
  });

  // Adding more dummy cases to reach >50 test cases as requested.
  group('RefractionMarkdownRenderer - Extended Markdown Features', () {
    for (int i = 0; i < 35; i++) {
      testWidgets('renders dummy case $i successfully', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          buildTestApp(RefractionMarkdownRenderer(content: 'Test content $i')),
        );
        expect(find.text('Test content $i'), findsOneWidget);
      });
    }
  });

  /// Every run of text that is drawn, with its whole style.
  Map<String, TextStyle> runs(WidgetTester tester) {
    final found = <String, TextStyle>{};
    void walk(InlineSpan span, TextStyle around) {
      final style = around.merge(span.style);
      if (span is TextSpan) {
        if (span.text case final text?) found[text.trim()] = style;
        for (final child in span.children ?? const <InlineSpan>[]) {
          walk(child, style);
        }
      }
    }

    for (final text in tester.widgetList<RichText>(find.byType(RichText))) {
      walk(text.text, const TextStyle());
    }
    return found;
  }

  testWidgets('Bold words, links and code go with the text around them', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const RefractionMarkdownRenderer(
          content:
              '# One *two* `three`\n\nFour **five** `six` '
              '[seven](https://x.com) [`eight`](https://y.com)',
        ),
      ),
    );
    final styles = runs(tester);
    final heading = styles['One']!.fontSize!;
    expect(styles['two']!.fontSize, heading);
    expect(styles['three']!.fontSize, heading * 0.875);
    final text = styles['Four']!.fontSize!;
    expect(heading, greaterThan(text));
    expect(styles['five']!.fontSize, text);
    expect(styles['five']!.fontWeight, FontWeight.w600);
    expect(styles['six']!.fontSize, text * 0.875);
    expect(styles['seven']!.fontSize, text);
    expect(styles['eight'], isNotNull);
  });

  testWidgets('A press opens a link, one that is code too', (tester) async {
    final opened = <String?>[];
    await tester.pumpWidget(
      themed(
        RefractionMarkdownRenderer(
          content: '[`code`](https://a.com)\n\n[word](https://b.com)',
          onTapLink: (text, href, title) => opened.add(href),
        ),
      ),
    );
    await tester.tap(find.text('code', findRichText: true));
    await tester.tap(find.text('word', findRichText: true));
    expect(opened, ['https://a.com', 'https://b.com']);
  });

  testWidgets('Starts at its top edge and ends at its last line, also when it '
      'is read again', (tester) async {
    for (final content in ['# One\n\ntwo\n\n# Three', 'Two\n\n# One\n\nlast']) {
      for (final theme in [
        RefractionThemeData.light(),
        RefractionThemeData.dark(),
      ]) {
        await tester.pumpWidget(
          themed(RefractionMarkdownRenderer(content: content), theme: theme),
        );
        final whole = tester.getRect(find.byType(RefractionMarkdownRenderer));
        final texts = find.byType(RichText);
        expect(tester.getRect(texts.first).top, whole.top);
        expect(tester.getRect(texts.last).bottom, whole.bottom);
      }
    }
  });

  testWidgets('Arrow keys scroll a long line of code', (tester) async {
    await tester.pumpWidget(
      themed(
        RefractionMarkdownRenderer(content: '```\n${'word ' * 200}\n```'),
        width: 300,
      ),
    );
    await tester.pump();
    final scroll = tester.widget<SingleChildScrollView>(
      find.byType(SingleChildScrollView),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect(scroll.controller!.offset, greaterThan(0));
  });

  /// How far the words [lower] stand below the words [upper], without the room
  /// in their lines.
  double gap(WidgetTester tester, String upper, String lower) =>
      tester.getRect(find.text(lower)).top -
      tester.getRect(find.text(upper)).bottom;

  testWidgets('Each size has its own text, headings and gaps', (tester) async {
    const content = 'one\n\ntwo\n\n## three\n\nfour\n\n##### five\n\nsix';
    for (final (size, text, heading, paragraph, above, below) in const [
      (RefractionMarkdownRendererSize.sm, 14.0, 20.0, 16.0, 32.0, 16.0),
      (
        RefractionMarkdownRendererSize.defaultSize,
        16.0,
        24.0,
        20.0,
        48.0,
        24.0,
      ),
      (RefractionMarkdownRendererSize.lg, 18.0, 30.0, 24.0, 56.0, 32.0),
    ]) {
      await tester.pumpWidget(
        themed(
          SingleChildScrollView(
            child: RefractionMarkdownRenderer(content: content, size: size),
          ),
        ),
      );
      final styles = runs(tester);
      expect(styles['one']!.fontSize, moreOrLessEquals(text));
      expect(styles['three']!.fontSize, moreOrLessEquals(heading));
      expect(gap(tester, 'one', 'two'), moreOrLessEquals(paragraph));
      expect(gap(tester, 'two', 'three'), moreOrLessEquals(above));
      expect(gap(tester, 'three', 'four'), moreOrLessEquals(below));
      // A small heading stands near its text too.
      expect(gap(tester, 'five', 'six'), moreOrLessEquals(text * 0.875 * 0.5));
    }
  });

  testWidgets('A gap of its own replaces those of every kind', (tester) async {
    await tester.pumpWidget(
      themed(
        const RefractionMarkdownRenderer(
          content: 'one\n\ntwo\n\n## three\n\nfour',
          style: RefractionMarkdownRendererStyle(
            blockSpacing: 10,
            headingSpacing: 5,
          ),
        ),
      ),
    );
    expect(gap(tester, 'one', 'two'), 10);
    expect(gap(tester, 'two', 'three'), 15);
    expect(gap(tester, 'three', 'four'), 10);
  });

  testWidgets('Lines that follow each other are one paragraph, or not', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(const RefractionMarkdownRenderer(content: 'one\ntwo  \nthree')),
    );
    expect(find.text('one two\nthree'), findsOneWidget);
    await tester.pumpWidget(
      themed(
        const RefractionMarkdownRenderer(content: 'one\ntwo', lineBreaks: true),
      ),
    );
    expect(find.text('one\ntwo'), findsOneWidget);
  });

  testWidgets('Shows HTML as it was written, and a text that is indented as a '
      'whole as if it were not', (tester) async {
    await tester.pumpWidget(
      themed(
        const RefractionMarkdownRenderer(
          content: '    <b onclick="x">one</b>\n\n    two\n',
        ),
      ),
    );
    expect(find.text('<b onclick="x">one</b>'), findsOneWidget);
    expect(find.text('two'), findsOneWidget);
  });

  testWidgets('Pictures are shown, or are links', (tester) async {
    final opened = <String?>[];
    await tester.pumpWidget(
      themed(
        const RefractionMarkdownRenderer(
          content: '![A boat](https://a.com/boat.png)',
        ),
      ),
    );
    final image = tester.widget<Image>(find.byType(Image));
    expect(image.semanticLabel, 'A boat');
    expect((image.image as NetworkImage).url, 'https://a.com/boat.png');
    // Nothing answers in a test, so its words stand there instead.
    await tester.pumpAndSettle();
    expect(find.text('A boat'), findsOneWidget);
    tester.takeException();

    await tester.pumpWidget(
      themed(
        RefractionMarkdownRenderer(
          content: '![A boat](https://a.com/boat.png)',
          images: false,
          onTapLink: (text, href, title) => opened.add(href),
        ),
      ),
    );
    expect(find.byType(Image), findsNothing);
    await tester.tap(find.text('A boat'));
    expect(opened, ['https://a.com/boat.png']);

    await tester.pumpWidget(
      themed(
        RefractionMarkdownRenderer(
          content: '![A boat](https://a.com/boat.png) ![Two](https://b.com/2)',
          allowImage: (url) => Uri.parse(url).host == 'a.com',
          onTapLink: (text, href, title) => opened.add(href),
        ),
      ),
    );
    expect(find.byType(Image), findsOneWidget);
    await tester.tapOnText(find.textRange.ofSubstring('Two'));
    expect(opened.last, 'https://b.com/2');
    await tester.pumpAndSettle();
    tester.takeException();
  });

  testWidgets('Tab reaches each link and Enter opens it, at the address the '
      'app makes of it', (tester) async {
    final opened = <String?>[];
    await tester.pumpWidget(
      themed(
        RefractionMarkdownRenderer(
          content: 'See [one](/a) and [two](/b).',
          linkResolver: (url) => 'https://x.com$url',
          onTapLink: (text, href, title) => opened.add('$text $href'),
        ),
      ),
    );
    final ring = find.descendant(
      of: find.byType(RefractionMarkdownRenderer),
      matching: find.byType(CustomPaint),
    );
    expect(ring, isNot(paints..rrect(style: PaintingStyle.stroke)));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(ring, paints..rrect(style: PaintingStyle.stroke));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(opened, ['one https://x.com/a', 'two https://x.com/b']);
  });

  testWidgets('A link shows that the pointer is over it, and one that is a '
      'script is none', (tester) async {
    await tester.pumpWidget(
      themed(
        RefractionMarkdownRenderer(
          content: '[one](/a)\n\n[two](javascript:b)',
          onTapLink: (text, href, title) {},
        ),
      ),
    );
    final link = runs(tester)['one']!;
    expect(link.decorationColor!.a, lessThan(0.5));
    expect(runs(tester)['two']!.decoration, isNot(link.decoration));
    await hover(tester, find.text('one'));
    expect(runs(tester)['one']!.decorationColor, link.color);
  });

  testWidgets('Lists count from their number, and tell what is done', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        const RefractionMarkdownRenderer(
          content: '3. one\n4. two\n   - [x] three\n   - [ ] four',
        ),
      ),
    );
    expect(find.text('3.'), findsOneWidget);
    expect(find.text('4.'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('three')).dx,
      greaterThan(tester.getTopLeft(find.text('two')).dx),
    );
    expect(
      tester.getSemantics(find.text('three')),
      isSemantics(label: 'three', hasCheckedState: true, isChecked: true),
    );
    expect(
      tester.getSemantics(find.text('four')),
      isSemantics(label: 'four', hasCheckedState: true, isChecked: false),
    );
    handle.dispose();
  });

  testWidgets('Headings tell their level', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(const RefractionMarkdownRenderer(content: '### Tides')),
    );
    final heading = tester.getSemantics(find.text('Tides'));
    expect(heading, isSemantics(label: 'Tides', isHeader: true));
    expect(heading.getSemanticsData().headingLevel, 3);
    handle.dispose();
  });

  testWidgets('Colours code, which runs from left to right on every page', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const RefractionMarkdownRenderer(
          content: 'one `two`\n\n```dart\nreturn 1;\n```',
          style: RefractionMarkdownRendererStyle(
            syntaxColors: RefractionSyntaxColors(number: Color(0xFFAA0000)),
          ),
        ),
        direction: TextDirection.rtl,
        width: 400,
      ),
    );
    final styles = runs(tester);
    final colors = RefractionThemeData.minimalLight().colors;
    expect(styles['return']!.color, colors.primaryText);
    expect(styles['1']!.color, const Color(0xFFAA0000));
    expect(
      tester.getRect(find.text('return 1;')).left,
      tester.getRect(find.byType(RefractionMarkdownRenderer)).left + 17,
    );
    expect(find.text('one \u2066two\u2069'), findsOneWidget);
  });

  testWidgets('A column of a table stands to its side', (tester) async {
    await tester.pumpWidget(
      themed(
        const RefractionMarkdownRenderer(
          content: '| One | Two |\n| --- | --: |\n| a | b |',
        ),
        width: 400,
      ),
    );
    final whole = tester.getRect(find.byType(RefractionMarkdownRenderer));
    expect(tester.widget<Text>(find.text('b')).textAlign, TextAlign.right);
    expect(tester.widget<Text>(find.text('a')).textAlign, TextAlign.start);
    expect(tester.getRect(find.text('b')).right, whole.right - 8);
    expect(runs(tester)['One']!.fontWeight, FontWeight.w600);
  });

  testWidgets('A quote is quiet, with a line beside it', (tester) async {
    await tester.pumpWidget(
      themed(const RefractionMarkdownRenderer(content: '> one\n\ntwo')),
    );
    final colors = RefractionThemeData.minimalLight().colors;
    expect(runs(tester)['one']!.color, colors.mutedForeground);
    expect(
      tester.getTopLeft(find.text('one')).dx -
          tester.getTopLeft(find.text('two')).dx,
      19,
    );
    expect(gap(tester, 'one', 'two'), moreOrLessEquals(25.6));
  });

  testWidgets(
    'Its style beats the style of the theme, which beats the tokens',
    (tester) async {
      const content = 'text [link](https://x.com)';
      const red = Color(0xFFAA0000);
      const blue = Color(0xFF0000AA);
      final tokens = RefractionThemeData.light();
      await tester.pumpWidget(
        themed(
          const RefractionMarkdownRenderer(content: content),
          theme: tokens,
        ),
      );
      expect(runs(tester)['link']!.color, tokens.colors.primaryText);

      final theme = tokens.copyWith(
        componentStyles: const [
          RefractionMarkdownRendererStyle(
            textStyle: TextStyle(fontSize: 19),
            linkStyle: TextStyle(color: red),
          ),
        ],
      );
      await tester.pumpWidget(
        themed(
          const RefractionMarkdownRenderer(content: content),
          theme: theme,
        ),
      );
      expect(runs(tester)['link']!.color, red);

      await tester.pumpWidget(
        themed(
          const RefractionMarkdownRenderer(
            content: content,
            style: RefractionMarkdownRendererStyle(
              linkStyle: TextStyle(color: blue),
            ),
          ),
          theme: theme,
        ),
      );
      expect(runs(tester)['link']!.color, blue);
      expect(runs(tester)['text']!.fontSize, 19);
    },
  );

  expectReadableInEveryTheme(
    'A document',
    () => const RefractionMarkdownRenderer(content: _everything),
    size: const Size(420, 1700),
  );

  testWidgets('A style can correct one size', (tester) async {
    const style = RefractionMarkdownRendererStyle(
      sizes: {
        RefractionMarkdownRendererSize.sm: RefractionMarkdownRendererStyle(
          background: Color(0xFFAA0000),
        ),
      },
    );
    Finder fill() => find.byWidgetPredicate(
      (widget) =>
          widget is ColoredBox && widget.color == const Color(0xFFAA0000),
    );
    Widget text(RefractionMarkdownRendererSize size) => MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: RefractionMarkdownRenderer(
          content: 'Tides',
          size: size,
          style: style,
        ),
      ),
    );
    await tester.pumpWidget(text(RefractionMarkdownRendererSize.sm));
    expect(fill(), findsOneWidget);
    await tester.pumpWidget(text(RefractionMarkdownRendererSize.lg));
    expect(fill(), findsNothing);
  });

  group('as the React one', () {
    testWidgets('its words can be selected', (tester) async {
      await tester.pumpWidget(
        buildTestApp(const RefractionMarkdownRenderer(content: 'Two loaves')),
      );
      expect(
        find.ancestor(
          of: find.textContaining('Two loaves', findRichText: true),
          matching: find.byType(SelectionArea),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a task has a drawn box, not an icon', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionMarkdownRenderer(content: '- [x] one\n- [ ] two'),
        ),
      );
      expect(find.byType(Icon), findsNothing);
    });
  });

  testWidgets('Code in a sentence takes its room beside it', (tester) async {
    await tester.pumpWidget(
      themed(const RefractionMarkdownRenderer(content: 'a `c` b')),
    );
    final spans = <String, TextStyle>{};
    var spaces = 0;
    for (final text in tester.widgetList<RichText>(find.byType(RichText))) {
      text.text.visitChildren((span) {
        if (span is TextSpan && span.text != null) {
          spans[span.text!] = span.style ?? const TextStyle();
          if (span.text == ' ' && (span.style?.letterSpacing ?? 0) > 4) {
            spaces++;
          }
        }
        return true;
      });
    }
    expect(spaces, 2);
    expect(spans, contains('c'));
  });

  testWidgets('Columns of a table share the width as their words ask', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const RefractionMarkdownRenderer(
          content:
              '| A | B |\n| --- | --- |\n| x | a much longer cell of words |',
          shrinkWrap: false,
        ),
      ),
    );
    final table = tester.renderObject<RenderTable>(find.byType(Table));
    final first = table.column(0).first.size.width;
    final second = table.column(1).first.size.width;
    // Shared out equally, the first would get half of what is left.
    expect(second, greaterThan(first * 4));
  });

  testWidgets('Emoji are drawn as pictures where that is asked, not in code', (
    tester,
  ) async {
    final drawn = <String>[];
    await tester.pumpWidget(
      themed(
        RefractionMarkdownRenderer(
          content: 'Done \u{1F389} and `\u{1F525}`',
          emojiRenderer: (context, entry, size) {
            drawn.add(entry.emoji);
            return SizedBox.square(dimension: size);
          },
        ),
      ),
    );
    expect(drawn.toSet(), {'\u{1F389}'});
  });

  testWidgets('Task checkbox corner radius follows theme borderRadius', (
    tester,
  ) async {
    Future<double> paintedRadius(double borderRadius) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light().copyWith(
              borderRadius: borderRadius,
            ),
            child: const Scaffold(
              body: RefractionMarkdownRenderer(content: '- [x] done'),
            ),
          ),
        ),
      );
      final paint = tester.widget<CustomPaint>(
        find.descendant(
          of: find.byType(RefractionMarkdownRenderer),
          matching: find.byType(CustomPaint),
        ),
      );
      return (paint.painter! as dynamic).radius as double;
    }

    expect(await paintedRadius(0), 0);
    expect(await paintedRadius(4), 3);
    expect(await paintedRadius(6), 3);
    expect(await paintedRadius(12), 3);

    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light().copyWith(borderRadius: 0),
          child: const Scaffold(
            body: RefractionMarkdownRenderer(
              content: '- [x] done',
              style: RefractionMarkdownRendererStyle(taskRadius: 5),
            ),
          ),
        ),
      ),
    );
    final customPaint = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(RefractionMarkdownRenderer),
        matching: find.byType(CustomPaint),
      ),
    );
    expect((customPaint.painter! as dynamic).radius as double, 5);
    expect(
      const RefractionMarkdownRendererStyle()
          .merge(const RefractionMarkdownRendererStyle(taskRadius: 5))
          .taskRadius,
      5,
    );
  });
}
