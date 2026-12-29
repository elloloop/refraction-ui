import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/internal/markdown_marks.dart';

/// A text with `|` at the caret, or at both ends of what is selected.
TextEditingValue _read(String text) {
  final first = text.indexOf('|');
  final last = text.lastIndexOf('|');
  return TextEditingValue(
    text: text.replaceAll('|', ''),
    selection: first < 0
        ? const TextSelection.collapsed(offset: -1)
        : TextSelection(
            baseOffset: first,
            extentOffset: last == first ? first : last - 1,
          ),
  );
}

String _write(TextEditingValue value) {
  final TextSelection(:start, :end, :isCollapsed) = value.selection;
  final text = value.text;
  return isCollapsed
      ? text.replaceRange(start, start, '|')
      : '${text.substring(0, start)}|${text.substring(start, end)}|'
            '${text.substring(end)}';
}

void main() {
  void toggles(MarkdownMark mark, String before, String after) => test(
    '${mark.name}: "$before" becomes "$after"'.replaceAll('\n', r'\n'),
    () => expect(_write(toggleMarkdownMark(_read(before), mark)), after),
  );

  group('a mark within a line', () {
    toggles(MarkdownMark.bold, 'Two |', 'Two **|**');
    toggles(MarkdownMark.bold, 'Two', 'Two**|**');
    toggles(MarkdownMark.bold, 'Two |loaves|', 'Two **loaves**|');
    toggles(MarkdownMark.bold, '**|**', '|');
    toggles(MarkdownMark.bold, 'Two **lo|aves**', 'Two lo|aves');
    toggles(MarkdownMark.bold, 'Two |**loaves**|', 'Two |loaves|');
    toggles(MarkdownMark.italic, 'Two _|loaves|_', 'Two |loaves|');
    toggles(MarkdownMark.italic, '**Two| loaves**', '**Two_|_ loaves**');
    toggles(
      MarkdownMark.strikethrough,
      '~~Two~~ |loaves',
      '~~Two~~ ~~|~~loaves',
    );
    toggles(MarkdownMark.code, '`|a_b_c|`', '|a_b_c|');
    toggles(MarkdownMark.link, 'Read |', 'Read [|](url)');
    toggles(MarkdownMark.link, 'Read |this|', 'Read [this](|url|)');
    toggles(MarkdownMark.link, 'Read [th|is](/a)', 'Read th|is');
    toggles(MarkdownMark.link, 'Read [this](/|a)', 'Read this|');
  });

  group('the kind of a line', () {
    toggles(MarkdownMark.bulletList, '|', '- |');
    toggles(MarkdownMark.heading, 'Two\nlo|aves', 'Two\n## lo|aves');
    toggles(MarkdownMark.heading, 'Two\n### lo|aves', 'Two\nlo|aves');
    toggles(MarkdownMark.quote, '|> Two', '|Two');
    toggles(MarkdownMark.quote, '- Two|', '> Two|');
    toggles(MarkdownMark.bulletList, '  1. Two|', '  - Two|');
    toggles(
      MarkdownMark.numberedList,
      'T|wo\n\n- loaves|\nmilk',
      '1. T|wo\n\n2. loaves|\nmilk',
    );
    toggles(MarkdownMark.numberedList, '|1. Two\n2) loaves|', '|Two\nloaves|');
  });

  test('says which marks the text at the caret has', () {
    Set<MarkdownMark> at(String text) => markdownMarksAt(_read(text));

    expect(at('Two **loaves**'), isEmpty);
    expect(at('- Two **lo|aves**'), {
      MarkdownMark.bold,
      MarkdownMark.bulletList,
    });
    expect(at('- Two **loaves**|'), {MarkdownMark.bulletList});
    expect(at('snake|_case_name'), isEmpty);
    expect(at('> |a\n> b|'), {MarkdownMark.quote});
    expect(at('> |a\nb|'), isEmpty);
    expect(at('## Read [~~th|is~~](/a)'), {
      MarkdownMark.heading,
      MarkdownMark.link,
      MarkdownMark.strikethrough,
    });
  });

  group('as the React editor', () {
    toggles(MarkdownMark.bold, 'lo|aves', '**lo|aves**');
    toggles(MarkdownMark.bold, '|one\ntwo|', '|**one**\n**two**|');
    toggles(MarkdownMark.code, 'Two |', '```\nTwo |\n```');
    toggles(MarkdownMark.code, '```\nTw|o\n```', 'Tw|o');

    test('counts the words as they read', () {
      expect(
        markdownPlainText('## A **bold** [link](/a)\n- _it_'),
        'A bold link\nit',
      );
    });

    test('Enter goes on with a list, and ends it on an empty item', () {
      String enter(String before) {
        final old = _read(before);
        final at = old.selection.start;
        return _write(
          continueMarkdownLines(
            old,
            TextEditingValue(
              text: old.text.replaceRange(at, at, '\n'),
              selection: TextSelection.collapsed(offset: at + 1),
            ),
          ),
        );
      }

      expect(enter('- one|'), '- one\n- |');
      expect(enter('9. one|'), '9. one\n10. |');
      expect(enter('> one|'), '> one\n> |');
      expect(enter('- one\n- |'), '- one\n|');
      expect(enter('one|'), 'one\n|');
    });
  });
}
