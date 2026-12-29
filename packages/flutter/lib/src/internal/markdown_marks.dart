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
          : _around(value, mark) != null ||
                (mark == MarkdownMark.code && _blockAround(value) != null))
        mark,
};

final _fence = RegExp(r'^ *```[^\n]*$', multiLine: true);

/// The fences of the code block the caret or all that is selected lies in.
(RegExpMatch, RegExpMatch)? _blockAround(TextEditingValue value) {
  final fences = _fence.allMatches(value.text).toList();
  for (var i = 0; i + 1 < fences.length; i += 2) {
    if (fences[i].end < value.selection.start &&
        value.selection.end < fences[i + 1].start) {
      return (fences[i], fences[i + 1]);
    }
  }
  return null;
}

/// The line of the caret as a block of code, or the block it is in as text.
TextEditingValue _toggleBlock(TextEditingValue value) {
  final TextEditingValue(:text, :selection) = value;
  TextEditingValue at(String text, int caret) => TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: caret),
  );
  if (_blockAround(value) case (final open, final close)?) {
    final inside = text.substring(open.end + 1, close.start - 1);
    return at(
      text.replaceRange(open.start, close.end, inside),
      selection.start - (open.end + 1 - open.start),
    );
  }
  final (from, to) = _boundsOf(value);
  return at(
    text.replaceRange(from, to, '```\n${text.substring(from, to)}\n```'),
    selection.start + 4,
  );
}

/// [text] as it reads, without the signs of its formats.
String markdownPlainText(String text) {
  var plain = text
      .replaceAll(RegExp(r'^ *```[^\n]*(\n|$)', multiLine: true), '')
      .split('\n')
      .map((line) => line.substring(_lineSign.firstMatch(line)?.end ?? 0))
      .join('\n');
  for (final mark in [
    MarkdownMark.link,
    MarkdownMark.bold,
    MarkdownMark.strikethrough,
    MarkdownMark.code,
    MarkdownMark.italic,
  ]) {
    plain = plain.replaceAllMapped(
      RegExp(mark._pattern),
      (match) => match.group(1)!,
    );
  }
  return plain;
}

final _continued = RegExp(r'^( *)([-*+] |\d+[.)] |> ?)');

/// Enter at the end of an item of a list or a quoted line begins the next one.
/// On one that has no words yet it ends the list or the quote.
TextEditingValue continueMarkdownLines(
  TextEditingValue oldValue,
  TextEditingValue value,
) {
  final TextEditingValue(:text, :selection) = value;
  final was = oldValue.selection;
  if (!was.isValid || !selection.isValid || !selection.isCollapsed) {
    return value;
  }
  final caret = selection.start;
  if (caret == 0 ||
      oldValue.text.replaceRange(was.start, was.end, '\n') != text ||
      caret != was.start + 1) {
    return value;
  }
  final from = caret < 2 ? 0 : text.lastIndexOf('\n', caret - 2) + 1;
  final line = text.substring(from, caret - 1);
  final sign = _continued.firstMatch(line);
  if (sign == null) return value;
  final restEnds = caret == text.length || text[caret] == '\n';
  if (sign.end == line.length && restEnds) {
    return TextEditingValue(
      text: text.replaceRange(from, caret, ''),
      selection: TextSelection.collapsed(offset: from),
    );
  }
  final number = RegExp(r'^\d+').firstMatch(sign[2]!)?[0];
  final next = number == null
      ? sign[0]!
      : '${sign[1]}${int.parse(number) + 1}${sign[2]!.substring(number.length)}';
  return TextEditingValue(
    text: text.replaceRange(caret, caret, next),
    selection: TextSelection.collapsed(offset: caret + next.length),
  );
}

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

  if (mark == MarkdownMark.code &&
      _around(value, mark) == null &&
      (_blockAround(value) != null || start == end)) {
    return _toggleBlock(value);
  }

  // Signs in the middle of a word stand around all of it.
  if (start == end &&
      _around(value, mark) == null &&
      mark != MarkdownMark.link) {
    final before = RegExp(
      r'[\p{L}\p{N}]+$',
      unicode: true,
    ).firstMatch(text.substring(0, start));
    final after = RegExp(
      r'^[\p{L}\p{N}]+',
      unicode: true,
    ).firstMatch(text.substring(start));
    if (before != null && after != null) {
      final from = before.start;
      final to = start + after.end;
      return TextEditingValue(
        text: text.replaceRange(
          from,
          to,
          '$sign${text.substring(from, to)}$sign',
        ),
        selection: TextSelection.collapsed(offset: start + sign.length),
      );
    }
  }

  // Over several lines each one gets its own signs.
  if (mark != MarkdownMark.link && text.substring(start, end).contains('\n')) {
    final marked = [
      for (final line in text.substring(start, end).split('\n'))
        if (line.trim().isEmpty)
          line
        else
          () {
            final head = _lineSign.firstMatch(line)?.group(0) ?? '';
            return '$head$sign${line.substring(head.length)}$sign';
          }(),
    ].join('\n');
    return TextEditingValue(
      text: text.replaceRange(start, end, marked),
      selection: TextSelection(
        baseOffset: start,
        extentOffset: start + marked.length,
      ),
    );
  }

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
