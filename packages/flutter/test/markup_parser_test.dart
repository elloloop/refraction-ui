import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/internal/markup_parser.dart';

/// [segments] in short: `text`, `{token}`, `[code]`, `<link>`, `@mention@`, with
/// `!` in front of the bold ones.
List<String> short(List<MarkupSegment> segments) => [
  for (final segment in segments)
    (segment.strong ? '!' : '') +
        switch (segment) {
          MarkupText(:final text) => text,
          MarkupToken(:final name) => '{$name}',
          MarkupCode(:final text) => '[$text]',
          MarkupLink(:final text) => '<$text>',
          MarkupMention(:final text) => '@$text@',
        },
];

List<String> markup(String text) => short(parseMarkup(text));

List<String> message(
  String text, [
  List<RefractionMention> mentions = const [],
]) => short(
  parseMarkup(text, mode: RefractionMarkupMode.message, mentions: mentions),
);

RefractionMention mention(int start, int end, {String id = 'm'}) =>
    RefractionMention(id: id, start: start, end: end);

void main() {
  test('text without marks', () {
    expect(markup(''), isEmpty);
    expect(markup('Just words.'), ['Just words.']);
  });

  group('bold', () {
    for (final (text, expected) in [
      ('Open **Settings** now', ['Open ', '!Settings', ' now']),
      ('**a** and **b**', ['!a', ' and ', '!b']),
      ('Press **Save', ['Press **Save']),
      ('**a** **b', ['!a', ' **b']),
      ('**a **b** c**', ['!a ', 'b', '! c']),
      ('x****y', ['x****y']),
      ('2 * 3 = 6', ['2 * 3 = 6']),
      ('***x**', ['!*x']),
      ('**Press {key}**', ['!Press ', '!{key}']),
      ('**café 👩‍💻** né', ['!café 👩‍💻', ' né']),
      ('افتح **الإعدادات**', ['افتح ', '!الإعدادات']),
    ]) {
      test(text, () => expect(markup(text), expected));
    }
  });

  group('tokens', () {
    for (final (text, expected) in [
      ('Press {key} now', ['Press ', '{key}', ' now']),
      ('{ key }', ['{key}']),
      ('{a.b}{c-d}{e_f}{キー}', ['{a.b}', '{c-d}', '{e_f}', '{キー}']),
      ('{} {not a token} {a+b}', ['{} {not a token} {a+b}']),
      ('open { brace', ['open { brace']),
      ('{{a}}', ['{', '{a}', '}']),
    ]) {
      test(text, () => expect(markup(text), expected));
    }

    test('are plain text in a message', () {
      expect(message('use {foo}'), ['use {foo}']);
    });
  });

  test('a backslash shows a mark as it is', () {
    expect(markup(r'\{key\}'), ['{key}']);
    expect(markup(r'\**not bold**'), ['**not bold**']);
    expect(markup(r'\`x\` \\'), [r'`x` \']);
    expect(markup(r'a\nb \'), [r'a\nb \']);
    expect(message(r'C:\Users\{me} \\srv \*x'), [r'C:\Users\{me} \\srv *x']);
  });

  test('code keeps its marks', () {
    expect(markup('run `pnpm i`'), ['run ', '[pnpm i]']);
    expect(markup('`**{x}**`'), ['[**{x}**]']);
    expect(message('`https://x.com`'), ['[https://x.com]']);
    expect(markup('a ` b'), ['a ` b']);
    expect(markup('``'), ['``']);
  });

  group('links', () {
    for (final (text, expected) in [
      (
        'see https://x.com/a?b=1#c ok',
        ['see ', '<https://x.com/a?b=1#c>', ' ok'],
      ),
      ('https://x.com.', ['<https://x.com>', '.']),
      ('https://x.com!?', ['<https://x.com>', '!?']),
      ('"https://x.com"', ['"', '<https://x.com>', '"']),
      ('(see https://x.com/y).', ['(see ', '<https://x.com/y>', ').']),
      ('(https://x.com/Foo_(bar)).', ['(', '<https://x.com/Foo_(bar)>', ').']),
      ('**https://x.com**', ['!<https://x.com>']),
      ('foohttps://x.com', ['foohttps://x.com']),
      ('👋https://x.com', ['👋', '<https://x.com>']),
      ('https:// and www. and mailto:', ['https:// and www. and mailto:']),
      ('javascript:alert(1)', ['javascript:alert(1)']),
      ('file:///etc/passwd', ['file:///etc/passwd']),
      ('ftp://x.com', ['ftp://x.com']),
      ('https://x.com/%zz', ['<https://x.com/%zz>']),
    ]) {
      test(text, () => expect(message(text), expected));
    }

    Uri uri(String text) =>
        (parseMarkup(text, mode: RefractionMarkupMode.message).single
                as MarkupLink)
            .uri;

    test('open where they say', () {
      expect(uri('www.x.com').toString(), 'https://www.x.com');
      expect(uri('HTTPS://X.com/A').toString(), 'https://x.com/A');
      expect(uri('mailto:ada@x.com').toString(), 'mailto:ada@x.com');
    });

    test('are plain text in the copy of an app', () {
      expect(markup('see https://x.com'), ['see https://x.com']);
    });

    test('are only those that are safe to open', () {
      for (final address in [
        '',
        ' https://x.com',
        'java\nscript:alert(1)',
        'jav\u0000ascript:alert(1)',
        'data:text/html,hi',
        '//evil.example.com',
        '/a/path',
        'mailto:',
        'https:x',
      ]) {
        expect(safeLink(address), isNull, reason: address);
      }
    });
  });

  group('mentions', () {
    test('come from their places, not from the text', () {
      expect(message('hi @ann!', [mention(3, 7)]), ['hi ', '@@ann@', '!']);
      expect(message('hi @ann'), ['hi @ann']);
      expect(short(parseMarkup('@ann', mentions: [mention(0, 4)])), [
        '@ann',
      ], reason: 'the copy of an app has none');
    });

    test('win over the marks and the links that they cut', () {
      expect(message('**hi @ann**', [mention(5, 9)]), ['!hi ', '!@@ann@']);
      expect(message('@an**n**', [mention(0, 4)]), ['@@an*@', '*n**']);
      expect(message('https://x.com', [mention(0, 8)]), [
        '@https://@',
        'x.com',
      ]);
    });

    test('that cannot be drawn are left out', () {
      const text = 'a😀b';
      expect(validMentions(text, [mention(2, 4), mention(0, 2)]), isEmpty);
      expect(validMentions(text, [mention(1, 3)]), hasLength(1));
      expect(
        validMentions(text, [mention(-1, 1), mention(0, 9), mention(1, 1)]),
        isEmpty,
      );
    });

    test('are in the order of the text, the first and longest first', () {
      final a = mention(0, 2, id: 'a');
      final long = mention(0, 5, id: 'long');
      final late = mention(4, 7, id: 'late');
      final next = mention(5, 8, id: 'next');
      expect(validMentions('hello world', [next, late, a, long]), [long, next]);
    });

    test('are equal by what they say', () {
      expect(mention(0, 2), mention(0, 2));
      expect(mention(0, 2).hashCode, mention(0, 2).hashCode);
      expect(mention(0, 2), isNot(mention(0, 3)));
    });
  });
}
