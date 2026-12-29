import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/internal/date_text.dart';

// How a date is written and read: what a person types, in any language.

const _english = DefaultMaterialLocalizations();

/// German, as far as a date needs it.
class _German extends DefaultMaterialLocalizations {
  const _German();

  static const _months = [
    'Januar',
    'Februar',
    'März',
    'April',
    'Mai',
    'Juni',
    'Juli',
    'August',
    'September',
    'Oktober',
    'November',
    'Dezember',
  ];

  static String _two(int number) => '$number'.padLeft(2, '0');

  @override
  String get dateHelpText => 'tt.mm.jjjj';

  @override
  String formatCompactDate(DateTime date) =>
      '${_two(date.day)}.${_two(date.month)}.${date.year}';

  @override
  String formatMonthYear(DateTime date) =>
      '${_months[date.month - 1]} ${date.year}';

  @override
  String formatShortMonthDay(DateTime date) {
    final month = _months[date.month - 1];
    return '${date.day}. ${month.length > 4 ? '${month.substring(0, 3)}.' : month}';
  }

  @override
  String formatFullDate(DateTime date) {
    const days = ['Montag', 'Dienstag', 'Mittwoch', 'Donnerstag', 'Freitag'];
    final day = [...days, 'Samstag', 'Sonntag'][date.weekday - 1];
    return '$day, ${date.day}. ${_months[date.month - 1]} ${date.year}';
  }
}

/// Japanese, as far as a date needs it.
class _Japanese extends DefaultMaterialLocalizations {
  const _Japanese();

  static String _two(int number) => '$number'.padLeft(2, '0');

  @override
  String get anteMeridiemAbbreviation => '午前';

  @override
  String get postMeridiemAbbreviation => '午後';

  @override
  String formatCompactDate(DateTime date) =>
      '${date.year}/${_two(date.month)}/${_two(date.day)}';

  @override
  String formatMonthYear(DateTime date) => '${date.year}年${date.month}月';

  @override
  String formatShortMonthDay(DateTime date) => '${date.month}月${date.day}日';

  @override
  String formatFullDate(DateTime date) =>
      '${date.year}年${date.month}月${date.day}日';
}

final _today = DateTime(2026, 6, 18, 15);
final _date = DateTime(2026, 12, 24, 21, 5);

DateText _text({
  MaterialLocalizations words = _english,
  bool use24Hour = false,
  String? format,
  String Function(DateTime date)? formatDate,
  bool showTime = false,
}) => DateText(
  words: words,
  use24Hour: use24Hour,
  format: format,
  formatDate: formatDate,
  showTime: showTime,
);

void main() {
  group('how a date is written', () {
    test('in the form of the language', () {
      expect(_text().write(_date), '12/24/2026');
      expect(_text(words: const _German()).write(_date), '24.12.2026');
      expect(_text(words: const _Japanese()).write(_date), '2026/12/24');
    });

    test('with its time by the clock of the reader', () {
      expect(_text(showTime: true).write(_date), '12/24/2026 9:05 PM');
      expect(
        _text(
          words: const _German(),
          use24Hour: true,
          showTime: true,
        ).write(_date),
        '24.12.2026 21:05',
      );
    });

    test('in a form of your own', () {
      expect(_text(format: 'DD/MM/YYYY').write(_date), '24/12/2026');
      expect(
        _text(format: 'YYYY-MM-DD HH:mm', showTime: true).write(_date),
        '2026-12-24 21:05',
      );
    });

    test('by a function of yours, and is still typed as before', () {
      final text = _text(formatDate: (date) => 'day ${date.day}');
      expect(text.write(_date), 'day 24');
      expect(text.writeDay(_date), 'day 24');
      expect(text.placeholder, 'MM/DD/YYYY');
      expect(text.parse('12/24/2026', today: _today), DateTime(2026, 12, 24));
    });

    test('and asked for in the letters of the language', () {
      expect(_text().placeholder, 'MM/DD/YYYY');
      expect(_text(words: const _German()).placeholder, 'TT.MM.JJJJ');
      expect(_text(showTime: true).placeholder, 'MM/DD/YYYY h:mm AM');
      expect(
        _text(
          words: const _German(),
          use24Hour: true,
          showTime: true,
        ).placeholder,
        'TT.MM.JJJJ HH:mm',
      );
      expect(
        _text(format: 'DD/MM/YYYY HH:mm', showTime: true).placeholder,
        'DD/MM/YYYY HH:mm',
      );
    });
  });

  group('how a date is read', () {
    for (final typed in [
      '12/24/2026',
      '12-24-2026',
      '12.24.26',
      '12 24 2026',
      '12/24',
      '12242026',
      '122426',
      '2026-12-24',
      '20261224',
      'Dec 24',
      '24 december 2026',
      'December 24, 2026',
      'Thursday, December 24, 2026',
      'dec. 24th',
      '２０２６-１２-２４',
      // Of full width throughout, with the space of that width.
      '１２／２４／２０２６',
      'Ｄｅｃ\u3000２４',
      ' 12/24/2026 ',
    ]) {
      test('"$typed" is 24 December 2026', () {
        expect(_text().parse(typed, today: _today), DateTime(2026, 12, 24));
      });
    }

    for (final (words, typed) in const [
      (_German(), '24.12.'),
      (_German(), '24. Dez 2026'),
      (_German(), '24. Dezember'),
      (_German(), '241226'),
      (_Japanese(), '2026年12月24日'),
      (_Japanese(), '12月24日'),
    ]) {
      test('$typed, in its language, is 24 December 2026', () {
        expect(
          _text(words: words).parse(typed, today: _today),
          DateTime(2026, 12, 24),
        );
      });
    }

    for (final typed in [
      '12',
      'soon',
      '31/31/2026',
      '02/29/2026',
      '24/12/2026',
      '12/24/202',
      '12/2026',
      '1/2/3/4',
      'dec',
      'dec 24 25 26',
      'ju 24',
      '12/24/2026 9:30',
      '06/2026/18',
    ]) {
      test('"$typed" is no date', () {
        expect(_text().parse(typed, today: _today), isNull);
      });
    }

    test('a year of two digits is up to twenty years ahead', () {
      expect(_text().parse('1/1/46', today: _today), DateTime(2046));
      expect(_text().parse('1/1/47', today: _today), DateTime(1947));
    });

    test('in the order of your own form', () {
      final text = _text(format: 'DD/MM/YYYY');
      expect(text.parse('24/12/2026', today: _today), DateTime(2026, 12, 24));
      expect(text.parse('2/3', today: _today), DateTime(2026, 3, 2));
    });

    test('and is whole when nothing more is to come', () {
      final day = DateTime(2026, 12, 24);
      expect(_text().isWhole('12/24/2026', day), isTrue);
      expect(_text().isWhole('2026-12-24', day), isTrue);
      expect(_text().isWhole('12/24', day), isFalse);
      expect(_text().isWhole('1/2/20', DateTime(2020, 1, 2)), isFalse);
    });
  });

  group('a time after the date', () {
    for (final typed in [
      '12/24/2026 9:30 PM',
      '12/24/2026, 9:30pm',
      '12/24/2026 21:30',
      '12/24 930p',
      '24 dec 2026 2130',
      '2026-12-24T21:30',
    ]) {
      test('is read in "$typed"', () {
        expect(
          _text(showTime: true).parse(typed, today: _today),
          DateTime(2026, 12, 24, 21, 30),
        );
      });
    }

    test('is the one before, or midnight, when none is typed', () {
      final text = _text(showTime: true);
      expect(
        text.parse(
          '12/24/2026',
          today: _today,
          value: DateTime(2026, 1, 1, 14, 30),
        ),
        DateTime(2026, 12, 24, 14, 30),
      );
      expect(text.parse('12/24/2026', today: _today), DateTime(2026, 12, 24));
    });

    test('is never guessed', () {
      final text = _text(showTime: true);
      expect(text.parse('12/24/2026 25:00', today: _today), isNull);
      expect(text.parse('9:30', today: _today), isNull);
      expect(text.withTypedTime(_date, ' later '), '12/24/2026 later');
      expect(
        _text(
          format: 'DD.MM.YYYY HH:mm',
          showTime: true,
        ).withTypedTime(_date, '25:00'),
        '24.12.2026 25:00',
      );
    });

    test('steps by a quarter of an hour, within the day', () {
      final text = _text(showTime: true);
      final value = DateTime(2026, 6, 18, 9, 20);
      expect(text.step('10:10 AM', 1, value: value), 10 * 60 + 15);
      expect(text.step('10:', -1, value: value), 9 * 60 + 15);
      expect(text.step('', 1), 0);
      expect(text.step('12:00 AM', -1), 0);
    });
  });

  test('withMinutes sets the time of a day', () {
    expect(
      withMinutes(DateTime(2026, 6, 18, 15, 20, 30), 570),
      DateTime(2026, 6, 18, 9, 30),
    );
  });

  test("writes a date given in UTC on the reader's clock", () {
    final sent = DateTime.utc(2026, 3, 4, 23, 45);
    final local = sent.toLocal();
    final text = DateText(words: _english, use24Hour: true, showTime: true);
    expect(text.write(sent), text.write(local));
    expect(text.writeTime(sent), text.writeTime(local));
    expect(text.writeDay(sent), text.writeDay(local));
    expect(text.withTypedTime(sent, 'x'), text.withTypedTime(local, 'x'));
    expect(text.isWhole(text.write(local), sent), isTrue);
    expect(
      text.parse(text.writeDay(local), today: local, value: sent),
      text.parse(text.writeDay(local), today: local, value: local),
    );
    DateTime? given;
    DateText(
      words: _english,
      use24Hour: true,
      formatDate: (date) {
        given = date;
        return '';
      },
    ).write(sent);
    expect(given!.isUtc, isFalse);
  });
}
