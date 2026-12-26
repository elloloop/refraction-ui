import 'package:flutter/services.dart';

/// What the toolbar of a Markdown editor gives to a text and takes away again.
enum MarkdownMark {
  bold('**', r'\*\*(.*?)\*\*'),
  italic('_', r'(?<!\w)_([^_\n]*)_(?!\w)'),
  strikethrough('~~', '~~(.*?)~~'),
  code('`', r'`([^`\n]*)`'),
  link('[', r'\[([^\]\n]*)\]\([^)\n]*\)'),
  heading('## ', '#{1,6} '),
  quote('> ', '> ?'),
  bulletList('- ', '[-*+] '),
  numberedList('1. ', r'\d+[.)] ');

  const MarkdownMark(this.sign, this._pattern);

  /// What stands before the words.
  final String sign;

  /// For a mark within a line all of it, with its words as the one group. For
  /// the others what a line begins with.
  final String _pattern;

  bool get _startsLine => index >= heading.index;
}

const _address = 'url';

/// The spaces before the sign of a line, and the sign.
final _lineSign = RegExp(
  '^( *)(${MarkdownMark.values.where((mark) => mark._startsLine).map((mark) => mark._pattern).join('|')})',
);

/// Which marks the text at the caret of [value], or all that is selected, has.
Set<MarkdownMark> markdownMarksAt(TextEditingValue value) => {
  if (value.selection.isValid)
    for (final mark in MarkdownMark.values)
      if (mark._startsLine
          ? _linesOf(value).every((line) => _has(line, mark))
          : _around(value, mark) != null)
        mark,
};

/// [value] with [mark] where the caret is or around what is selected, or without
/// it where it is there already. A text that never had a caret goes on at its end.
TextEditingValue toggleMarkdownMark(TextEditingValue value, MarkdownMark mark) {
  final placed = value.selection.isValid
      ? value
      : value.copyWith(
          selection: TextSelection.collapsed(offset: value.text.length),
        );
  return mark._startsLine ? _toggleLines(placed, mark) : _toggle(placed, mark);
}

/// The place of [mark] that the caret or all that is selected lies in, without
/// the signs themselves unless they are all selected.
RegExpMatch? _around(TextEditingValue value, MarkdownMark mark) {
  final TextSelection(:start, :end) = value.selection;
  for (final match in RegExp(mark._pattern).allMatches(value.text)) {
    final from = match.start + mark.sign.length;
    final to = mark == MarkdownMark.link
        ? match.end - 1
        : match.end - mark.sign.length;
    if (from <= start && end <= to) return match;
    if (match.start == start && match.end == end) return match;
  }
  return null;
}

TextEditingValue _toggle(TextEditingValue value, MarkdownMark mark) {
  final TextEditingValue(:text, selection: TextSelection(:start, :end)) = value;
  final sign = mark.sign;

  if (_around(value, mark) case final match?) {
    final words = match.group(1)!;
    int moved(int offset) =>
        match.start +
        (offset - match.start - sign.length).clamp(0, words.length);
    return TextEditingValue(
      text: text.replaceRange(match.start, match.end, words),
      selection: TextSelection(
        baseOffset: moved(start),
        extentOffset: moved(end),
      ),
    );
  }

  final words = text.substring(start, end);
  final close = mark == MarkdownMark.link ? ']($_address)' : sign;
  final after = start + sign.length + words.length + close.length;
  return TextEditingValue(
    text: text.replaceRange(start, end, '$sign$words$close'),
    selection: words.isEmpty
        ? TextSelection.collapsed(offset: start + sign.length)
        : mark == MarkdownMark.link
        // The address is typed next.
        ? TextSelection(
            baseOffset: after - 1 - _address.length,
            extentOffset: after - 1,
          )
        : TextSelection.collapsed(offset: after),
  );
}

/// Where the first of the selected lines begins, and where the last one ends.
(int, int) _boundsOf(TextEditingValue value) {
  final TextEditingValue(:text, selection: TextSelection(:start, :end)) = value;
  final from = start == 0 ? 0 : text.lastIndexOf('\n', start - 1) + 1;
  final to = text.indexOf('\n', end);
  return (from, to < 0 ? text.length : to);
}

/// The selected lines with words in them, or the one line the caret is in.
Iterable<String> _linesOf(TextEditingValue value) {
  final (from, to) = _boundsOf(value);
  final lines = value.text.substring(from, to).split('\n');
  final written = lines.where((line) => line.trim().isNotEmpty);
  return written.isEmpty ? lines.take(1) : written;
}

bool _has(String line, MarkdownMark mark) =>
    RegExp('^ *${mark._pattern}').hasMatch(line);

TextEditingValue _toggleLines(TextEditingValue value, MarkdownMark mark) {
  final TextEditingValue(:text, selection: TextSelection(:start, :end)) = value;
  final (from, to) = _boundsOf(value);
  final isOn = _linesOf(value).every((line) => _has(line, mark));
  final lines = text.substring(from, to).split('\n');

  final written = StringBuffer();
  var (newStart, newEnd) = (start, end);
  var (at, number) = (from, 0);
  for (final (i, line) in lines.indexed) {
    if (i > 0) written.write('\n');
    final old = _lineSign.firstMatch(line);
    final indent = old?.group(1) ?? '';
    final words = line.substring(old?.end ?? 0);
    final skipped = lines.length > 1 && line.trim().isEmpty;
    // A line is one of them at a time: a list becomes a quote, not both.
    final sign = isOn || skipped
        ? ''
        : mark == MarkdownMark.numberedList
        ? '${++number}. '
        : mark.sign;

    final newAt = from + written.length;
    int moved(int offset) =>
        newAt +
        indent.length +
        sign.length +
        (offset - at - (old?.end ?? 0)).clamp(0, words.length);
    if (at <= start && start <= at + line.length) newStart = moved(start);
    if (at <= end && end <= at + line.length) newEnd = moved(end);

    written.write('$indent$sign$words');
    at += line.length + 1;
  }

  return TextEditingValue(
    text: text.replaceRange(from, to, written.toString()),
    selection: TextSelection(baseOffset: newStart, extentOffset: newEnd),
  );
}
