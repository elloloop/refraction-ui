import 'package:flutter/foundation.dart' show immutable;

/// Which marks a text may hold.
enum RefractionMarkupMode {
  /// Copy that an app's authors wrote: `**bold**`, `` `code` ``, `{token}`,
  /// and a backslash before a mark to show it as it is.
  markup,

  /// What a person typed in a chat: `**bold**`, `` `code` ``, web and mail
  /// addresses, and mentions. Braces are plain text.
  message,
}

/// A mention inside a message, by its place in the text.
///
/// The offsets are those of Dart strings (UTF-16 code units), so
/// `text.substring(start, end)` is what the reader sees.
@immutable
class RefractionMention {
  /// What is mentioned: the id of a person, a channel or anything else.
  final String id;

  /// Where the mention starts.
  final int start;

  /// Just past the end of the mention.
  final int end;

  /// What sort of thing [id] is, such as "user" or "channel".
  final String? type;

  /// Creates a mention from [start] up to [end].
  const RefractionMention({
    required this.id,
    required this.start,
    required this.end,
    this.type,
  });

  @override
  bool operator ==(Object other) =>
      other is RefractionMention &&
      other.id == id &&
      other.start == start &&
      other.end == end &&
      other.type == type;

  @override
  int get hashCode => Object.hash(id, start, end, type);
}

/// A piece of parsed text.
sealed class MarkupSegment {
  /// Whether it is inside a `**bold**` run.
  final bool strong;

  const MarkupSegment({required this.strong});
}

class MarkupText extends MarkupSegment {
  final String text;

  const MarkupText(this.text, {required super.strong});
}

class MarkupToken extends MarkupSegment {
  final String name;

  const MarkupToken(this.name, {required super.strong});
}

class MarkupCode extends MarkupSegment {
  final String text;

  const MarkupCode(this.text, {required super.strong});
}

class MarkupLink extends MarkupSegment {
  /// The address as it was typed.
  final String text;

  final Uri uri;

  const MarkupLink(this.text, this.uri, {required super.strong});
}

class MarkupMention extends MarkupSegment {
  final String text;
  final RefractionMention mention;

  const MarkupMention(this.text, this.mention, {required super.strong});
}

/// Splits [text] into its pieces. [mentions] count only in a message.
List<MarkupSegment> parseMarkup(
  String text, {
  RefractionMarkupMode mode = RefractionMarkupMode.markup,
  List<RefractionMention> mentions = const [],
}) {
  final scanner = _Scanner(mode);
  var end = 0;
  if (mode == RefractionMarkupMode.message) {
    // A mention splits the text first: marks inside it are plain text, and
    // nothing can start before it and end after it.
    for (final mention in validMentions(text, mentions)) {
      scanner
        ..scan(text.substring(end, mention.start))
        ..addMention(text.substring(mention.start, mention.end), mention);
      end = mention.end;
    }
  }
  scanner.scan(text.substring(end));
  return _pairBold(scanner.atoms);
}

/// The mentions that can be drawn, in the order of the text: without those
/// that are empty, out of bounds, cut a character in half or overlap one that
/// starts before them. Of two that start together, the longer stays.
List<RefractionMention> validMentions(
  String text,
  List<RefractionMention> mentions,
) {
  bool cutsCharacter(int offset) =>
      offset > 0 &&
      offset < text.length &&
      text.codeUnitAt(offset - 1) & 0xFC00 == 0xD800 &&
      text.codeUnitAt(offset) & 0xFC00 == 0xDC00;

  final ordered =
      [
        for (final mention in mentions)
          if (mention.start >= 0 &&
              mention.end <= text.length &&
              mention.start < mention.end &&
              !cutsCharacter(mention.start) &&
              !cutsCharacter(mention.end))
            mention,
      ]..sort((a, b) {
        final byStart = a.start.compareTo(b.start);
        return byStart != 0 ? byStart : b.end.compareTo(a.end);
      });

  final valid = <RefractionMention>[];
  for (final mention in ordered) {
    if (valid.isEmpty || mention.start >= valid.last.end) valid.add(mention);
  }
  return valid;
}

/// [address] as a link that is safe to open: http or https with a host, or
/// mailto with an address. Anything else, such as `javascript:`, is null.
Uri? safeLink(String address) {
  // Some programs drop control characters, which would let "java\nscript:" by.
  if (address.isEmpty || address.contains(RegExp(r'[\s\x00-\x1f\x7f]'))) {
    return null;
  }
  final uri = Uri.tryParse(address);
  return switch (uri?.scheme) {
    'http' || 'https' when uri!.host.isNotEmpty => uri,
    'mailto' when uri!.path.isNotEmpty => uri,
    _ => null,
  };
}

const String _bold = '**';

class _Scanner {
  _Scanner(this.mode)
    : _escapable = switch (mode) {
        RefractionMarkupMode.markup => r'\*`{}',
        // A person who types C:\path means the backslash.
        RefractionMarkupMode.message => '*`',
      };

  static final _tokenName = RegExp(r'^[\p{L}\p{N}_.-]+$', unicode: true);
  static final _linkStart = RegExp(
    r'https?://|mailto:|www\.',
    caseSensitive: false,
  );
  static final _linkEnd = RegExp(r'[\s<>"`]');
  static final _wordCharacter = RegExp(r'[\p{L}\p{N}]$', unicode: true);
  static const _sentenceMarks = '.,:;!?\'"*_';
  static const _brackets = {')': '(', ']': '[', '}': '{'};

  final RefractionMarkupMode mode;
  final String _escapable;

  /// The pieces, with null for a `**` that is not yet known to open or close a
  /// run, or to be plain text.
  final atoms = <MarkupSegment?>[];

  final _plain = StringBuffer();

  void addMention(String text, RefractionMention mention) {
    _add(MarkupMention(text, mention, strong: false));
  }

  void scan(String chunk) {
    var i = 0;
    while (i < chunk.length) {
      final used =
          _escape(chunk, i) ??
          _code(chunk, i) ??
          (mode == RefractionMarkupMode.message
              ? _link(chunk, i)
              : _token(chunk, i)) ??
          _boldMark(chunk, i);
      if (used == null) _plain.write(chunk[i]);
      i += used ?? 1;
    }
    _flush();
  }

  void _flush() {
    if (_plain.isEmpty) return;
    atoms.add(MarkupText(_plain.toString(), strong: false));
    _plain.clear();
  }

  void _add(MarkupSegment? atom) {
    _flush();
    atoms.add(atom);
  }

  // Each of these returns how much of the text it used, or null.

  int? _escape(String chunk, int i) {
    if (chunk[i] != r'\' ||
        i + 1 == chunk.length ||
        !_escapable.contains(chunk[i + 1])) {
      return null;
    }
    _plain.write(chunk[i + 1]);
    return 2;
  }

  int? _code(String chunk, int i) {
    if (chunk[i] != '`') return null;
    final close = chunk.indexOf('`', i + 1);
    if (close <= i + 1) return null;
    _add(MarkupCode(chunk.substring(i + 1, close), strong: false));
    return close - i + 1;
  }

  int? _token(String chunk, int i) {
    if (chunk[i] != '{') return null;
    final close = chunk.indexOf('}', i + 1);
    if (close == -1) return null;
    final name = chunk.substring(i + 1, close).trim();
    if (!_tokenName.hasMatch(name)) return null;
    _add(MarkupToken(name, strong: false));
    return close - i + 1;
  }

  int? _boldMark(String chunk, int i) {
    if (!chunk.startsWith(_bold, i)) return null;
    _add(null);
    return _bold.length;
  }

  int? _link(String chunk, int i) {
    final prefix = _linkStart.matchAsPrefix(chunk, i);
    // Two code units hold any one character before the link.
    if (prefix == null ||
        _wordCharacter.hasMatch(chunk.substring(i < 2 ? 0 : i - 2, i))) {
      return null;
    }
    final end = chunk.indexOf(_linkEnd, i);
    final text = _withoutSentenceEnd(
      chunk.substring(i, end == -1 ? chunk.length : end),
    );
    if (text.length <= prefix.end - i) return null;
    final uri = safeLink(
      text.toLowerCase().startsWith('www.') ? 'https://$text' : text,
    );
    if (uri == null) return null;
    _add(MarkupLink(text, uri, strong: false));
    return text.length;
  }

  /// Takes off the marks that belong to the sentence around a link, and a
  /// closing bracket that opened before it.
  static String _withoutSentenceEnd(String link) {
    int count(String text, String character) =>
        character.allMatches(text).length;

    var text = link;
    while (text.isNotEmpty) {
      final last = text[text.length - 1];
      final open = _brackets[last];
      final unbalanced = open != null && count(text, last) > count(text, open);
      if (!_sentenceMarks.contains(last) && !unbalanced) break;
      text = text.substring(0, text.length - 1);
    }
    return text;
  }
}

/// Pairs the `**` marks from left to right. A pair with nothing in it, and a
/// last mark without a partner, are plain text.
List<MarkupSegment> _pairBold(List<MarkupSegment?> atoms) {
  final marks = [
    for (final (index, atom) in atoms.indexed)
      if (atom == null) index,
  ];
  final plain = <int>{
    if (marks.length.isOdd) marks.last,
    for (var i = 0; i + 1 < marks.length; i += 2)
      if (marks[i + 1] == marks[i] + 1) ...[marks[i], marks[i + 1]],
  };

  final segments = <MarkupSegment>[];
  void addText(String text, bool strong) {
    final last = segments.lastOrNull;
    if (last is MarkupText && last.strong == strong) {
      segments.last = MarkupText(last.text + text, strong: strong);
    } else {
      segments.add(MarkupText(text, strong: strong));
    }
  }

  var strong = false;
  for (final (index, atom) in atoms.indexed) {
    switch (atom) {
      case null when plain.contains(index):
        addText(_bold, strong);
      case null:
        strong = !strong;
      case MarkupText(:final text):
        addText(text, strong);
      case MarkupToken(:final name):
        segments.add(MarkupToken(name, strong: strong));
      case MarkupCode(:final text):
        segments.add(MarkupCode(text, strong: strong));
      case MarkupLink(:final text, :final uri):
        segments.add(MarkupLink(text, uri, strong: strong));
      case MarkupMention(:final text, :final mention):
        segments.add(MarkupMention(text, mention, strong: strong));
    }
  }
  return segments;
}
