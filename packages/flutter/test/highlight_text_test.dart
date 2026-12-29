import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/highlight_matcher.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  /// What is marked in [text].
  List<String> marked(
    String text,
    List<String> terms, {
    HighlightMatcher matcher = const HighlightMatcher(),
    List<MatchSpan> ranges = const [],
  }) => [
    for (final span in matcher.find(text, terms: terms, ranges: ranges))
      text.substring(span.start, span.end),
  ];

  group('finds', () {
    const exactCase = HighlightMatcher(caseSensitive: true);
    const exactMarks = HighlightMatcher(diacriticSensitive: true);
    const words = HighlightMatcher(wholeWord: true);

    for (final (name, text, terms, matcher, expected) in [
      ('nothing in no text', '', ['a'], null, <String>[]),
      ('nothing for blank terms', 'a b', ['', '  '], null, <String>[]),
      ('nothing for a term of marks', 'cafe', ['\u0301'], null, <String>[]),
      ('nothing for a longer term', 'ab', ['abc'], null, <String>[]),
      ('every place', 'cat, Cat', ['cat'], null, ['cat', 'Cat']),
      ('places that overlap as one', 'banana', ['ana'], null, ['anana']),
      ('terms that touch as one', 'abc', ['a', 'b'], null, ['ab']),
      ('a term being typed', 'the new one', ['new '], null, ['new']),
      ('a phrase', 'new york, new', ['new york'], null, ['new york']),
      ('a term literally', 'a.b axb', ['a.b'], null, ['a.b']),
      ('the exact case', 'Cat cat', ['cat'], exactCase, ['cat']),
      ('Greek in any case', 'ΑΘΗΝΑ', ['αθηνα'], null, ['ΑΘΗΝΑ']),
      (
        'accents',
        'Crème brûlée',
        ['creme', 'brulee'],
        null,
        ['Crème', 'brûlée'],
      ),
      ('plain letters by accents', 'creme', ['crème'], null, ['creme']),
      ('loose marks', 'cafe\u0301 au', ['cafe'], null, ['cafe\u0301']),
      ('stacked marks', 'Tiếng Việt', ['viet'], null, ['Việt']),
      ('the exact accent', 'é e', ['e'], exactMarks, ['e']),
      ('no part of a letter', 'e\u0301 e', ['e'], exactMarks, ['e']),
      ('one letter in two forms', 'é', ['e\u0301'], exactMarks, ['é']),
      ('an emoji', 'a 🎉 b', ['🎉'], null, ['🎉']),
      ('a whole emoji by its base', 'hi 👍🏽 ok', ['👍'], null, ['👍🏽']),
      ('Hangul', '한국어 가', ['한국', '가'], null, ['한국', '가']),
      ('whole words', 'cat concat cat_x (cat)', ['cat'], words, ['cat', 'cat']),
      ('accents as letters', 'été t', ['t'], words, ['t']),
    ]) {
      test(name, () {
        expect(
          marked(text, terms, matcher: matcher ?? const HighlightMatcher()),
          expected,
        );
      });
    }

    test('the ranges it is given, whole and inside the text', () {
      expect(
        marked(
          'ab👍🏽cd',
          ['d'],
          ranges: [
            (start: 3, end: 4),
            (start: -5, end: 1),
            (start: 8, end: 99),
            (start: 2, end: 2),
            (start: 50, end: 60),
          ],
        ),
        ['a', '👍🏽', 'd'],
      );
    });
  });

  test('splits what was typed into words', () {
    expect(RefractionHighlightText.splitQuery('  new  york\t'), [
      'new',
      'york',
    ]);
    expect(RefractionHighlightText.splitQuery('  '), isEmpty);
  });

  group('draws', () {
    Widget app(
      RefractionHighlightText text, {
      RefractionHighlightTextStyle? look,
      double? width,
    }) => MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight().copyWith(
          componentStyles: [?look],
        ),
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: width, child: text),
        ),
      ),
    );

    /// The text of each span, and whether it is marked.
    List<(String, bool)> spans(WidgetTester tester) {
      final root = tester.widget<Text>(find.byType(Text)).textSpan! as TextSpan;
      return [
        for (final span in root.children!.cast<TextSpan>())
          if (span.text!.isNotEmpty) (span.text!, span.style != null),
      ];
    }

    testWidgets('the marks, and again when the search changes', (tester) async {
      await tester.pumpWidget(
        app(const RefractionHighlightText('Crème brûlée', terms: ['creme'])),
      );
      expect(spans(tester), [('Crème', true), (' brûlée', false)]);

      await tester.pumpWidget(
        app(const RefractionHighlightText('Crème brûlée', terms: ['brul'])),
      );
      expect(spans(tester), [('Crème ', false), ('brûl', true), ('ée', false)]);

      await tester.pumpWidget(
        app(
          const RefractionHighlightText(
            'Crème brûlée',
            ranges: [TextRange(start: 0, end: 1)],
          ),
        ),
      );
      expect(spans(tester), [('C', true), ('rème brûlée', false)]);
    });

    testWidgets('the marks again when an option changes', (tester) async {
      const text = 'cat concat';
      await tester.pumpWidget(
        app(const RefractionHighlightText(text, terms: ['cat'])),
      );
      expect(spans(tester), [('cat', true), (' con', false), ('cat', true)]);
      await tester.pumpWidget(
        app(
          const RefractionHighlightText(text, terms: ['cat'], wholeWord: true),
        ),
      );
      expect(spans(tester), [('cat', true), (' concat', false)]);
    });

    testWidgets('what a person typed as one phrase', (tester) async {
      await tester.pumpWidget(
        app(
          const RefractionHighlightText('new York, New York', query: 'new y'),
        ),
      );
      expect(spans(tester), [
        ('new Y', true),
        ('ork, ', false),
        ('New Y', true),
        ('ork', false),
      ]);
      await tester.pumpWidget(
        app(
          const RefractionHighlightText(
            'new York, New York',
            query: 'new york',
            terms: [','],
          ),
        ),
      );
      expect(spans(tester), [
        ('new York,', true),
        (' ', false),
        ('New York', true),
      ]);
    });

    testWidgets('a fill around the letters of each line it is on', (
      tester,
    ) async {
      final fills = <RRect>[];
      Future<void> draw({RefractionHighlightTextStyle? look}) async {
        fills.clear();
        await tester.pumpWidget(
          app(
            const RefractionHighlightText(
              'aaaa bbbb',
              query: 'aaaa bbbb',
              style: TextStyle(fontSize: 20, height: 2),
            ),
            look: look,
            width: 100,
          ),
        );
        expect(
          find.byType(RefractionHighlightText),
          paints..everything((method, arguments) {
            if (method == #drawRRect) fills.add(arguments.first as RRect);
            return true;
          }),
        );
      }

      await draw();
      expect(fills, hasLength(2));
      for (final fill in fills) {
        // Its letters are 20 high in a line of 40.
        expect(fill.height, moreOrLessEquals(23, epsilon: 0.1));
        expect(fill.width, moreOrLessEquals(82, epsilon: 0.1));
        expect(fill.tlRadiusX, 3.75);
      }

      await draw(
        look: RefractionHighlightTextStyle(
          borderRadius: BorderRadius.circular(8),
          spread: 3,
        ),
      );
      expect(fills.first.height, moreOrLessEquals(27, epsilon: 0.1));
      expect(fills.first.tlRadiusX, 8);
    });

    testWidgets('a mark in colour and weight, read as one text', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        app(
          const RefractionHighlightText(
            'Crème brûlée',
            terms: ['creme'],
            markStyle: TextStyle(fontStyle: FontStyle.italic),
          ),
        ),
      );
      final root = tester.widget<Text>(find.byType(Text)).textSpan! as TextSpan;
      final style = root.children![1].style!;
      expect(
        find.byType(RefractionHighlightText),
        paints..rrect(color: RefractionThemeData.minimalLight().colors.warning),
      );
      expect(
        style.color,
        RefractionThemeData.minimalLight().colors.warningForeground,
      );
      expect(style.fontWeight, FontWeight.w600);
      expect(style.fontStyle, FontStyle.italic);
      expect(find.bySemanticsLabel('Crème brûlée'), findsOneWidget);
      semantics.dispose();
    });
  });

  testWidgets(
    'its style beats the style of the theme, which beats the tokens',
    (tester) async {
      TextStyle mark(WidgetTester tester) =>
          ((tester.widget<Text>(find.byType(Text)).textSpan! as TextSpan)
                      .children![1]
                  as TextSpan)
              .style!;
      const red = Color(0xFFAA0000);
      const blue = Color(0xFF0000AA);
      final tokens = RefractionThemeData.light();
      await tester.pumpWidget(
        themed(
          const RefractionHighlightText('a b', terms: ['b']),
          theme: tokens,
        ),
      );
      expect(mark(tester).color, tokens.colors.warningForeground);

      final theme = tokens.copyWith(
        componentStyles: const [
          RefractionHighlightTextStyle(
            background: red,
            markStyle: TextStyle(color: Colors.white),
          ),
        ],
      );
      await tester.pumpWidget(
        themed(
          const RefractionHighlightText('a b', terms: ['b']),
          theme: theme,
        ),
      );
      expect(find.byType(RefractionHighlightText), paints..rrect(color: red));

      await tester.pumpWidget(
        themed(
          const RefractionHighlightText(
            'a b',
            terms: ['b'],
            markStyle: TextStyle(backgroundColor: blue),
          ),
          theme: theme,
        ),
      );
      expect(find.byType(RefractionHighlightText), paints..rrect(color: blue));
      expect(mark(tester).color, Colors.white);
      expect(mark(tester).fontWeight, FontWeight.w600);
    },
  );

  expectReadableInEveryTheme(
    'A mark',
    // The whole text is the mark, its line is higher than its letters and the
    // fill as high as the line: that is how the colour behind it can be measured.
    () => const RefractionHighlightText(
      'harbour',
      query: 'harbour',
      style: TextStyle(fontSize: 14, height: 1.5),
      look: RefractionHighlightTextStyle(
        borderRadius: BorderRadius.zero,
        spread: 8,
      ),
    ),
  );

  test('a fill in the text style of a mark is its fill', () {
    const red = Color(0xFFAA0000);
    const blue = Color(0xFF0000AA);
    const own = RefractionHighlightTextStyle(
      markStyle: TextStyle(backgroundColor: red),
    );
    const theme = RefractionHighlightTextStyle(background: blue);
    expect(own.merge(theme).background, red);
    expect(theme.merge(own).background, blue);
  });

  testWidgets('its words can be selected', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const RefractionHighlightText(
              'Two loaves',
              terms: ['loaves'],
            ),
          ),
        ),
      ),
    );
    expect(
      find.ancestor(
        of: find.byType(RichText),
        matching: find.byType(SelectionArea),
      ),
      findsOneWidget,
    );
  });
}
