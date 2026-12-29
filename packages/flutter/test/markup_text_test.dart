import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/filled_text.dart';

import 'widget_test_helper.dart';
import 'theme_sweep.dart';

/// The fill of the mention "@ada".
TextFill mentionFill(WidgetTester tester) => tester
    .widgetList<FilledText>(
      find.ancestor(of: find.text('@ada'), matching: find.byType(FilledText)),
    )
    .expand((text) => text.fills)
    .singleWhere((fill) => fill.start == 0 && fill.end == 4);

void main() {
  RichText line(WidgetTester tester) =>
      tester.widget(find.byType(RichText).first);

  TextStyle? styleOf(WidgetTester tester, String text) {
    TextStyle? style;
    line(tester).text.visitChildren((span) {
      if (span is TextSpan && span.text == text) style = span.style;
      return true;
    });
    return style;
  }

  testWidgets('draws bold words, code and widgets in the line', (tester) async {
    await tester.pumpWidget(
      themed(
        const RefractionMarkupText(
          'Press {key}, choose **Privacy** and run `x`',
          inline: {'key': Icon(Icons.keyboard)},
          style: TextStyle(fontSize: 16),
          strongStyle: TextStyle(color: Colors.red),
        ),
      ),
    );
    expect(find.byIcon(Icons.keyboard), findsOneWidget);
    expect(styleOf(tester, 'Privacy')!.fontWeight, FontWeight.w600);
    expect(styleOf(tester, 'Privacy')!.color, Colors.red);
    expect(styleOf(tester, 'x')!.fontSize, 14);
    expect(styleOf(tester, 'x')!.fontFamily, isNotNull);
  });

  testWidgets('fills the letters of code, wherever they are', (tester) async {
    Future<TextFill> fill([RefractionMarkupTextStyle? style]) async {
      await tester.pumpWidget(
        themed(
          RefractionMarkupText(
            '{key} **then** `run`',
            inline: const {'key': Icon(Icons.keyboard)},
            style: const TextStyle(fontSize: 16),
            markStyle: style,
          ),
        ),
      );
      return tester.widget<FilledText>(find.byType(FilledText)).fills.single;
    }

    final plain = await fill();
    // The widget counts for one letter.
    expect((plain.start, plain.end), (7, 10));
    expect(
      plain.padding,
      const EdgeInsets.symmetric(horizontal: 14 * 0.375, vertical: 14 * 0.125),
    );
    expect(plain.borderRadius, BorderRadius.circular(14 * 0.375));
    expect(
      find.byType(RefractionMarkupText),
      paints..rrect(color: plain.color),
    );

    const red = Color(0xFFAA0000);
    final own = await fill(
      const RefractionMarkupTextStyle(
        codeBackground: red,
        codeBorderRadius: BorderRadius.zero,
        codePadding: EdgeInsetsDirectional.only(start: 3),
      ),
    );
    expect(own.color, red);
    expect(own.borderRadius, BorderRadius.zero);
    expect(own.padding, const EdgeInsets.only(left: 3));
  });

  testWidgets('code takes its room beside it, and the words stay the same', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const RefractionMarkupText('a `c` b', style: TextStyle(fontSize: 16)),
      ),
    );
    final spaces = <double?>[];
    line(tester).text.visitChildren((span) {
      if (span is TextSpan && span.text == ' ') {
        spaces.add(span.style?.letterSpacing);
      }
      return true;
    });
    final around = DefaultTextStyle.of(
      tester.element(find.byType(RefractionMarkupText)),
    ).style.letterSpacing;
    expect(spaces, List.filled(2, (around ?? 0) + 14 * 0.375));
    expect(line(tester).text.toPlainText(), 'a c b');
  });

  testWidgets('reports a token without a widget and draws nothing for it', (
    tester,
  ) async {
    final reports = <String?>[];
    final print = debugPrint;
    debugPrint = (message, {wrapWidth}) => reports.add(message);
    await tester.pumpWidget(themed(const RefractionMarkupText('a{b}c')));
    debugPrint = print;
    expect(reports.single, contains('"{b}" has no widget'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('follows a new text', (tester) async {
    await tester.pumpWidget(themed(const RefractionMarkupText('one')));
    await tester.pumpWidget(themed(const RefractionMarkupText('**two**')));
    expect(find.text('two', findRichText: true), findsOneWidget);
  });

  group('a link', () {
    Widget link(void Function(Uri)? open) => themed(
      RefractionMarkupText(
        'See **www.example.com** now',
        mode: RefractionMarkupMode.message,
        onLinkTap: open,
      ),
    );

    testWidgets('opens by a tap and by the keyboard', (tester) async {
      final opened = <String>[];
      await tester.pumpWidget(link((uri) => opened.add('$uri')));
      await tester.tap(find.text('www.example.com'));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(opened, ['https://www.example.com', 'https://www.example.com']);
    });

    testWidgets('is a link for a screen reader', (tester) async {
      await tester.pumpWidget(link((_) {}));
      expect(
        tester.getSemantics(find.text('www.example.com')),
        isSemantics(
          label: 'www.example.com',
          isLink: true,
          isButton: false,
          hasTapAction: true,
        ),
      );
    });

    testWidgets('is heavier under the pointer', (tester) async {
      await tester.pumpWidget(link((_) {}));
      await hover(tester, find.text('www.example.com'));
      final text = tester.widget<Text>(find.text('www.example.com'));
      expect(text.style!.decorationThickness, 2);
      expect(text.style!.fontWeight, FontWeight.w600);
    });

    testWidgets('is plain text when nothing opens it', (tester) async {
      await tester.pumpWidget(link(null));
      expect(
        find.text('See www.example.com now', findRichText: true),
        findsOneWidget,
      );
    });
  });

  group('a mention', () {
    const ada = RefractionMention(id: 'ada', start: 3, end: 7);

    Widget mention([
      ValueChanged<RefractionMention>? onTap,
      RefractionMarkupTextStyle? style,
    ]) => themed(
      RefractionMarkupText(
        'hi @ada',
        mode: RefractionMarkupMode.message,
        mentions: const [ada],
        onMentionTap: onTap,
        style: const TextStyle(fontSize: 16),
        markStyle: style,
      ),
    );

    testWidgets('has room beside its words, and changes them under the '
        'pointer', (tester) async {
      const red = Color(0xFFAA0000);
      double room() =>
          tester.getSize(find.byType(TweenAnimationBuilder<Color?>)).width -
          tester.getSize(find.text('@ada')).width;
      await tester.pumpWidget(mention((_) {}));
      expect(room(), moreOrLessEquals(8, epsilon: 0.01));
      expect(
        mentionFill(tester).padding,
        const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      );

      await tester.pumpWidget(
        mention(
          (_) {},
          const RefractionMarkupTextStyle(
            mentionHoverStyle: TextStyle(color: red),
            mentionPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          ),
        ),
      );
      expect(room(), moreOrLessEquals(12, epsilon: 0.01));
      TextStyle words() => tester.widget<Text>(find.text('@ada')).style!;
      expect(words().color, isNot(red));
      await hover(tester, find.text('@ada'));
      expect(words().color, red);
    });

    testWidgets('is a button only when a press does something', (tester) async {
      final tapped = <RefractionMention>[];
      await tester.pumpWidget(mention(tapped.add));
      await hover(tester, find.text('@ada'));
      await tester.tap(find.text('@ada'));
      expect(tapped, [ada]);
      expect(
        tester.getSemantics(find.text('@ada')),
        isSemantics(label: '@ada', isButton: true),
      );

      await tester.pumpWidget(mention());
      expect(
        tester.getSemantics(find.text('@ada')),
        isSemantics(isButton: false, hasTapAction: false),
      );
    });
  });

  testWidgets(
    'large text makes a link or a widget as large as the words around it',
    (tester) async {
      Future<double> height(
        double scale,
        String text,
        RefractionMarkupMode mode,
        String drawn,
      ) async {
        await tester.pumpWidget(
          themed(
            MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: RefractionMarkupText(
                text,
                mode: mode,
                inline: const {'key': Text('Esc')},
                onLinkTap: (_) {},
              ),
            ),
          ),
        );
        return tester.getRect(find.text(drawn)).height;
      }

      for (final (text, mode, drawn) in [
        ('https://x.com', RefractionMarkupMode.message, 'https://x.com'),
        ('Press {key}', RefractionMarkupMode.markup, 'Esc'),
      ]) {
        final normal = await height(1, text, mode, drawn);
        expect(
          await height(2, text, mode, drawn),
          moreOrLessEquals(normal * 2, epsilon: 2),
          reason: text,
        );
      }
    },
  );

  group('its parts', () {
    const text = '**Release** by @ada in `main`, see https://example.com';
    const mentions = [RefractionMention(id: 'ada', start: 15, end: 19)];

    Widget message({RefractionMarkupTextStyle? style}) => RefractionMarkupText(
      text,
      mode: RefractionMarkupMode.message,
      mentions: mentions,
      onMentionTap: (_) {},
      onLinkTap: (_) {},
      style: const TextStyle(fontSize: 14, height: 1.5),
      markStyle: style,
    );

    testWidgets('take their style before that of the theme, and that before '
        'the tokens', (tester) async {
      Color? link() =>
          tester.widget<Text>(find.text('https://example.com')).style!.color;
      Color chip() => mentionFill(tester).color;
      const red = Color(0xFFAA0000);
      const blue = Color(0xFF0000AA);
      final tokens = RefractionThemeData.light();

      await tester.pumpWidget(themed(message(), theme: tokens));
      expect(link(), tokens.colors.primaryText);
      expect(chip(), tokens.colors.accent);

      final theme = tokens.copyWith(
        componentStyles: const [
          RefractionMarkupTextStyle(
            linkStyle: TextStyle(color: red),
            mentionBackground: red,
          ),
        ],
      );
      await tester.pumpWidget(themed(message(), theme: theme));
      await tester.pumpAndSettle();
      expect(link(), red);
      expect(chip(), red);

      await tester.pumpWidget(
        themed(
          message(
            style: const RefractionMarkupTextStyle(mentionBackground: blue),
          ),
          theme: theme,
        ),
      );
      await tester.pumpAndSettle();
      expect(link(), red);
      expect(chip(), blue);
    });

    // The fill is as high as the line: that is how the colour behind the words
    // can be measured.
    const filled = RefractionMarkupTextStyle(mentionPadding: EdgeInsets.all(4));

    expectReadableInEveryTheme(
      'A message',
      () => Builder(
        builder: (context) => Column(
          children: [
            message(style: filled),
            ColoredBox(
              color: context.refractionColors.muted,
              child: message(style: filled),
            ),
          ],
        ),
      ),
    );

    for (final MapEntry(key: name, value: data) in themeSweep.entries) {
      testWidgets('a mention is readable under the pointer in $name', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themed(
            Container(
              color: data.colors.background,
              padding: const EdgeInsets.all(8),
              child: message(style: filled),
            ),
            theme: data,
          ),
        );
        await hover(tester, find.text('@ada'));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }
  });

  test('a fill in a text style is the fill of the code', () {
    const red = Color(0xFFAA0000);
    const blue = Color(0xFF0000AA);
    const own = RefractionMarkupTextStyle(
      codeStyle: TextStyle(backgroundColor: red),
    );
    const theme = RefractionMarkupTextStyle(codeBackground: blue);
    expect(own.merge(theme).codeBackground, red);
    expect(theme.merge(own).codeBackground, blue);
  });

  test('focusColor and focusWidth are the old names of the focus ring', () {
    const red = Color(0xFFAA0000);
    const old = RefractionMarkupTextStyle(
      // ignore: deprecated_member_use_from_same_package
      focusColor: red,
      // ignore: deprecated_member_use_from_same_package
      focusWidth: 3,
    );
    expect(old.focusRingColor, red);
    expect(old.focusRingWidth, 3);
  });

  group('as the React one', () {
    testWidgets('markup runs spaces and new lines together', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RefractionTheme(
              data: RefractionThemeData.light(),
              child: const RefractionMarkupText('Two\n   loaves'),
            ),
          ),
        ),
      );
      expect(line(tester).text.toPlainText(), 'Two loaves');
    });

    testWidgets('a link with no callback opens in the browser', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RefractionTheme(
              data: RefractionThemeData.light(),
              child: const RefractionMarkupText('[Docs](https://example.com)'),
            ),
          ),
        ),
      );
      expect(
        find.ancestor(
          of: find.byType(RichText),
          matching: find.byType(SelectionArea),
        ),
        findsWidgets,
      );
    });
  });
}
