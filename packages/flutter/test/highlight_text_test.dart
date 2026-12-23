import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/highlight_matcher.dart';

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
    Widget app(RefractionHighlightText text, {Color? warning}) => MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: text,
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
        style.backgroundColor,
        RefractionThemeData.minimalLight().colors.warning,
      );
      expect(style.color, Colors.black);
      expect(style.fontWeight, FontWeight.w600);
      expect(style.fontStyle, FontStyle.italic);
      expect(find.bySemanticsLabel('Crème brûlée'), findsOneWidget);
      semantics.dispose();
    });
  });
}
