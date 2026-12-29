/// Dates as text: how a date is written in one language, and which date a
/// person means who typed one.
library;

import 'package:flutter/material.dart';

import 'time_text.dart';

const _year = 'YYYY';
const _month = 'MM';
const _day = 'DD';

/// How far ahead of today a year of two digits may lie: '40 is 2040, '80 is
/// 1980.
const _yearsAhead = 20;

final _letters = RegExp(r'[\p{L}\p{M}]+', unicode: true);
final _marks = RegExp(r'\p{Cf}', unicode: true);

/// Digits of other scripts.
final _otherDigits = RegExp('[\u0660-\u0669\u06F0-\u06F9]');

/// The forms of full width, as a keyboard for Chinese or Japanese writes them.
final _fullWidth = RegExp('[\uFF01-\uFF5E]');

/// How far a form of full width lies from its usual one.
const _fullWidthOffset = 0xFEE0;

/// Text as it is compared: one width, European digits, no marks for the
/// direction of writing, lower case.
String _plain(String text) => text
    .replaceAllMapped(
      _fullWidth,
      (match) =>
          String.fromCharCode(match[0]!.codeUnitAt(0) - _fullWidthOffset),
    )
    // The space of full width.
    .replaceAll('\u3000', ' ')
    .replaceAll(_marks, '')
    .replaceAllMapped(
      _otherDigits,
      (digit) => '${digit[0]!.codeUnitAt(0) & 0xf}',
    )
    .toLowerCase()
    .trim();

/// The minutes since midnight on the reader's clock.
int _minutesOf(DateTime date) {
  final local = date.toLocal();
  return local.hour * 60 + local.minute;
}

/// [date] at a time given in whole minutes since midnight.
DateTime withMinutes(DateTime date, int minutes) =>
    DateTime(date.year, date.month, date.day, 0, minutes);

/// How a date is written and read in one language.
///
/// A date is written as it falls on the reader's clock, so one given in UTC is
/// turned into the reader's own.
///
/// What is typed is taken in the order of the language, with any separator, a
/// year of two digits or none, no separators at all, or the name of the month;
/// ISO 8601 is understood everywhere.
class DateText {
  /// The words and the forms of the language.
  final MaterialLocalizations words;

  /// A form of the caller's own, such as `DD/MM/YYYY`, in place of the
  /// language's.
  final String? format;

  /// Writes a date in place of [format], which then only says how it is typed.
  final String Function(DateTime date)? formatDate;

  /// Whether a time follows the date.
  final bool showTime;
  final bool use24Hour;

  DateText({
    required this.words,
    required this.use24Hour,
    this.format,
    this.formatDate,
    this.showTime = false,
  });

  late final String _local = _localPattern();
  late final String _pattern = format ?? _local;
  late final List<String> _order = switch (_orderOf(_pattern)) {
    final order when order.length == 3 => order,
    _ => _orderOf(_local),
  };

  String get _am => words.anteMeridiemAbbreviation;
  String get _pm => words.postMeridiemAbbreviation;

  /// The date of the language in digits: `DD.MM.YYYY`.
  String _localPattern() {
    final written = _plain(words.formatCompactDate(DateTime(2001, 11, 22)));
    if (!['2001', '11', '22'].every(written.contains)) return 'YYYY-MM-DD';
    return written
        .replaceFirst('2001', _year)
        .replaceFirst('11', _month)
        .replaceFirst('22', _day)
        // What follows the last number.
        .replaceFirst(RegExp(r'[^YMD]+$'), '');
  }

  static List<String> _orderOf(String pattern) =>
      [_year, _month, _day].where(pattern.contains).toList()
        ..sort((a, b) => pattern.indexOf(a) - pattern.indexOf(b));

  static String _two(int number) => '$number'.padLeft(2, '0');

  static String _fill(String pattern, DateTime date) {
    final local = date.toLocal();
    return pattern
        .replaceAll(_year, '${local.year}')
        .replaceAll(_month, _two(local.month))
        .replaceAll(_day, _two(local.day));
  }

  /// A date as the field shows it.
  String write(DateTime date) {
    final local = date.toLocal();
    if (formatDate case final write?) return write(local);
    final day = _fill(_pattern, date);
    if (!showTime) return day;
    return format == null
        ? '$day ${writeTime(date)}'
        : day
              .replaceAll('HH', _two(local.hour))
              .replaceAll('mm', _two(local.minute));
  }

  /// The time of [date] alone.
  String writeTime(DateTime date) =>
      formatTime(_minutesOf(date), use24Hour: use24Hour, am: _am, pm: _pm);

  /// What an empty field shows: the form of a date, in the letters of the
  /// language, such as `TT.MM.JJJJ`.
  String get placeholder {
    final day = _inLetters(_pattern);
    return showTime && format == null ? '$day $timePlaceholder' : day;
  }

  String get timePlaceholder => use24Hour ? 'HH:mm' : 'h:mm $_am';

  String _inLetters(String pattern) {
    final letters = [
      for (final match in _letters.allMatches(words.dateHelpText)) match[0]!,
    ];
    final order = _orderOf(_local);
    if (letters.length != 3 || letters[order.indexOf(_year)].length != 4) {
      return pattern;
    }
    return pattern.replaceAllMapped(
      RegExp('$_year|$_month|$_day'),
      (field) =>
          letters[order.indexOf(field[0]!)][0].toUpperCase() * field[0]!.length,
    );
  }

  /// The date that a person typed, or null for what is no date or time. Never a
  /// guess. A date without a time keeps the one of [value].
  DateTime? parse(String text, {required DateTime today, DateTime? value}) {
    final entry = _plain(text);
    return showTime
        ? _readDayAndTime(entry, today, value)
        : _readDay(entry, today);
  }

  /// Whole minutes since midnight, or null when [text] is no time.
  int? parseMinutes(String text) => parseTime(_plain(text), am: _am, pm: _pm);

  /// The next or the previous quarter of an hour, from what is typed or else
  /// from the time of [value].
  int step(String text, int direction, {DateTime? value}) => stepTime(
    parseMinutes(text) ?? (value == null ? null : _minutesOf(value)),
    direction,
    step: 15,
    origin: 0,
    min: 0,
    max: 24 * 60 - 1,
  );

  /// Whether [text] is all of [date], as the field or a form writes it: nothing
  /// more is to come.
  bool isWhole(String text, DateTime date) {
    final day = '${_fill('YYYY-MM-DD', date)}${showTime ? 'T' : ''}';
    final local = date.toLocal();
    final iso = showTime
        ? '$day${_two(local.hour)}:${_two(local.minute)}'
        : day;
    return [write(date), iso].contains(text.trim());
  }

  /// [date], followed by what was typed for its time and is none.
  String withTypedTime(DateTime date, String typed) {
    final day = _pattern.replaceFirst(RegExp(r'[\s,T]*HH.*$'), '');
    return '${_fill(day.isEmpty ? _local : day, date)} ${typed.trim()}';
  }

  /// A day such as those of a range, without a time.
  String writeDay(DateTime date) => formatDate == null || showTime
      ? _fill(_pattern.replaceFirst(RegExp(r'[\s,T]*HH.*$'), ''), date)
      : formatDate!(date.toLocal());

  /// The names of the twelve months, long and short, alone and beside a day.
  late final List<Set<String>> _months = [
    for (var month = 1; month <= 12; month++)
      {
        ..._wordsIn(words.formatMonthYear(DateTime(2000, month))),
        ..._wordsIn(words.formatShortMonthDay(DateTime(2000, month))),
        // The same day of two years, on two weekdays, which are thus left out.
        ..._wordsIn(
          words.formatFullDate(DateTime(2000, month)),
        ).intersection(_wordsIn(words.formatFullDate(DateTime(2001, month)))),
      },
  ];

  static Set<String> _wordsIn(String text) => {
    for (final word in _letters.allMatches(_plain(text))) word[0]!,
  };

  /// The number of the one month that [word] names or starts, from three
  /// letters on.
  int? _monthOf(String word) {
    int? only(bool Function(Set<String> names) test) {
      final found = [
        for (final (i, names) in _months.indexed)
          if (test(names)) i + 1,
      ];
      return found.length == 1 ? found.single : null;
    }

    return only((names) => names.contains(word)) ??
        (word.length < 3
            ? null
            : only((names) => names.any((name) => name.startsWith(word))));
  }

  DateTime? _readDay(String text, DateTime today) {
    // A colon stands between hours and minutes only.
    if (text.contains(':')) return null;
    final groups = [
      for (final match in RegExp(r'\d+').allMatches(text)) match[0]!,
    ];
    final typed = [for (final match in _letters.allMatches(text)) match[0]!];
    final months = [for (final word in typed) ?_monthOf(word)];
    if (months.isNotEmpty) {
      if (months.length > 1 || groups.isEmpty || groups.length > 2) return null;
      final [day, ...year] = groups.first.length == 4
          ? groups.reversed.toList()
          : groups;
      return _readFields(
        [day, '${months.single}', ...year],
        [_day, _month, _year],
        today,
      );
    }
    // Short words are part of a date in digits: 24.12.2026 г., 2026年12月24日.
    if (typed.any((word) => word.length > 2)) return null;
    return groups.length == 1
        ? _readCompact(groups.single, today)
        : _readFields(groups, _order, today);
  }

  /// The day and time in [text], tried at each gap from the end: a date has gaps
  /// of its own.
  DateTime? _readDayAndTime(String text, DateTime today, DateTime? value) {
    final day = _readDay(text, today);
    if (day != null) {
      return withMinutes(day, value == null ? 0 : _minutesOf(value));
    }
    // 2026-12-24T09:30
    final spaced = text.replaceFirstMapped(
      RegExp(r'(\d)t(\d)'),
      (match) => '${match[1]} ${match[2]}',
    );
    for (final gap in RegExp(r'[\s,]+').allMatches(spaced).toList().reversed) {
      final before = _readDay(spaced.substring(0, gap.start), today);
      final minutes = parseMinutes(spaced.substring(gap.end));
      if (before != null && minutes != null) {
        return withMinutes(before, minutes);
      }
    }
    return null;
  }

  /// The digits of a day in its three fields, or two of them when the year is
  /// left out.
  static DateTime? _readFields(
    List<String> groups,
    List<String> order,
    DateTime today,
  ) {
    final fields = <String, String>{};
    // Four digits are the year wherever they stand.
    final yearAt = groups.length == 3
        ? groups.indexWhere((group) => group.length == 4)
        : -1;
    if (yearAt == 1) return null;
    if (groups.length == 2 || yearAt != -1) {
      final dayAndMonth = [...groups];
      if (yearAt != -1) fields[_year] = dayAndMonth.removeAt(yearAt);
      // A year in front is always followed by the month.
      final read = yearAt == 0
          ? [_month, _day]
          : [...order.where((field) => field != _year)];
      for (final (i, field) in read.indexed) {
        fields[field] = dayAndMonth[i];
      }
    } else if (groups.length == 3) {
      for (final (i, field) in order.indexed) {
        fields[field] = groups[i];
      }
    }
    final month = fields[_month];
    final day = fields[_day];
    if (month == null || day == null || month.length > 2 || day.length > 2) {
      return null;
    }
    final year = _fullYear(fields[_year], today);
    return year == null
        ? null
        : _realDate(year, int.parse(month), int.parse(day));
  }

  /// `24122026` and `241226`, in the order of the fields; else `20261224`.
  DateTime? _readCompact(String digits, DateTime today) {
    if (digits.length != 6 && digits.length != 8) return null;
    DateTime? read(List<String> order) {
      var from = 0;
      return _readFields(
        [
          for (final field in order)
            digits.substring(
              from,
              from += field == _year ? digits.length - 4 : 2,
            ),
        ],
        order,
        today,
      );
    }

    return read(_order) ??
        (digits.length == 8 ? read(const [_year, _month, _day]) : null);
  }

  static int? _fullYear(String? digits, DateTime today) {
    if (digits == null) return today.year;
    if (digits.length == 4) return int.parse(digits);
    if (digits.length != 2) return null;
    final year = today.year - today.year % 100 + int.parse(digits);
    return year > today.year + _yearsAhead ? year - 100 : year;
  }

  /// The day of that number, or null when there is none such as 31 June.
  static DateTime? _realDate(int year, int month, int day) {
    final date = DateTime(year, month, day);
    return year >= 1000 && date.month == month && date.day == day ? date : null;
  }
}
