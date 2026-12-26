/// What a piece of code is.
enum CodeTokenKind {
  comment,
  keyword,
  string,
  number,
  type,
  function,
  punctuation,
}

/// A piece of code. Names and blanks have no [kind] and keep the color of the
/// code.
typedef CodeToken = ({String text, CodeTokenKind? kind});

// The languages are data that `highlight-code.ts` of the web's shared package
// has too, rule by rule: change both. `highlight-code.json` in its tests holds
// what both have to make of some code.

class _Rule {
  /// What the match is. Nothing for text that keeps the color of the code.
  final CodeTokenKind? kind;

  /// Tried where the rule before ended.
  final RegExp match;

  /// The match is a word: the lists of the language say what it is.
  final bool word;

  /// Only after one of these characters, blanks and comments left out, or at
  /// the start. A keyword counts as a space, and a new line as `\n`.
  final String? after;

  /// The match holds code of this language.
  final String? inside;

  _Rule(String match, {this.kind, this.word = false, this.after, this.inside})
    : match = RegExp(match);
}

class _Grammar {
  final List<_Rule> rules;
  final Set<String> keywords;

  /// `true`, `null` and the like, which have the color of numbers.
  final Set<String> constants;
  final Set<String> types;

  /// A name with a capital letter is a type.
  final bool capitals;
  final bool ignoreCase;

  const _Grammar({
    required this.rules,
    this.keywords = const {},
    this.constants = const {},
    this.types = const {},
    this.capitals = false,
    this.ignoreCase = false,
  });

  CodeTokenKind? kindOf(String text, String before, String code, int end) {
    final name = ignoreCase ? text.toLowerCase() : text;
    var next = end;
    while (next < code.length && code[next] == ' ') {
      next++;
    }
    final called = next < code.length && code[next] == '(';
    // After a dot it is a name, as in `map.delete`.
    if (before != '.') {
      if (keywords.contains(name)) return CodeTokenKind.keyword;
      if (constants.contains(name)) return CodeTokenKind.number;
      if (types.contains(name)) return CodeTokenKind.type;
    }
    if (capitals && _typeName.hasMatch(text) && !(called && before == '.')) {
      return CodeTokenKind.type;
    }
    return called ? CodeTokenKind.function : null;
  }
}

/// Above this many characters the code stays plain, so that a screen never
/// waits for it.
const int _longest = 100000;

final RegExp _typeName = RegExp(r'^[A-Z]\w*[a-z]');
final RegExp _blanksOrOne = RegExp(r'\s+|[\s\S]');

Set<String> _words(String list) => list.split(' ').toSet();

final _slashComment = _Rule(
  r'//[^\n]*|/\*[\s\S]*?(?:\*/|$)',
  kind: CodeTokenKind.comment,
);
final _hashComment = _Rule(r'#[^\n]*', kind: CodeTokenKind.comment);
final _quoted = _Rule(
  r""""(?:\\[\s\S]|[^"\\\n])*"|'(?:\\[\s\S]|[^'\\\n])*'""",
  kind: CodeTokenKind.string,
);
final _tripleQuoted = _Rule(
  r'''[rRbBfFuU]{0,2}("{3}|'{3})[\s\S]*?(?:\1|$)''',
  kind: CodeTokenKind.string,
);
final _backticked = _Rule(
  r'`(?:\\[\s\S]|[^`\\])*(?:`|$)',
  kind: CodeTokenKind.string,
);
final _annotation = _Rule(r'@[A-Za-z_][\w.]*', kind: CodeTokenKind.type);
final _number = _Rule(
  r'(?:0[xX][\da-fA-F_]+|0[bB][01_]+|\d[\d_]*(?:\.\d[\d_]*)?(?:[eE][+-]?\d+)?)\w*',
  kind: CodeTokenKind.number,
);
final _word = _Rule(r'[A-Za-z_$\u00aa-\uffff][\w$\u00aa-\uffff]*', word: true);
final _punctuation = _Rule(
  r'[{}()[\],;:.<>=+\-*/%!&|^~?@#\\]',
  kind: CodeTokenKind.punctuation,
);

final _plainWords = [_quoted, _number, _word, _punctuation];

/// The languages with braces, and those that write comments in the same way.
_Grammar _braces(
  String keywords, {
  String types = '',
  List<_Rule> extra = const [],
}) => _Grammar(
  rules: [_slashComment, ...extra, _annotation, ..._plainWords],
  keywords: _words(keywords),
  constants: _words('true false null nil undefined NaN Infinity None'),
  types: _words(types),
  capitals: true,
);

_Grammar _script() => _braces(
  'abstract as async await break case catch class const continue debugger declare default delete do else enum export extends finally for from function if implements import in infer instanceof interface keyof let namespace new of override private protected public readonly return satisfies static super switch this throw try type typeof var void while with yield',
  types: 'any bigint boolean never number object string symbol unknown',
  extra: [
    // A name like any other, as in `{ type: 'text' }`.
    _Rule(r'(?:as|from|of|type)(?=\s*[:=,.;)}(?])'),
    _backticked,
    _Rule(
      r'/(?![*/])(?:\\[^\n]|\[(?:\\[^\n]|[^\]\\\n])*\]|[^/\\\n[])+/[a-z]*',
      kind: CodeTokenKind.string,
      after: ' (,=:[!&|?{;+-*%~^>',
    ),
  ],
);

/// What `<script>` and `<style>` hold, the tag itself included.
_Grammar _afterTag(_Grammar grammar) => _Grammar(
  rules: [
    _Rule(r'''<(?:"[^"]*"|'[^']*'|[^'">])*>''', after: '', inside: 'tag'),
    ...grammar.rules,
  ],
  keywords: grammar.keywords,
  constants: grammar.constants,
  types: grammar.types,
  capitals: grammar.capitals,
);

final _tagName = _Rule(
  r'[A-Za-z][\w:.-]*',
  kind: CodeTokenKind.keyword,
  after: '</',
);

final Map<String, _Grammar Function()> _grammars = {
  'script': _script,
  'json': () => _Grammar(
    rules: [
      _slashComment,
      _Rule(r'"(?:\\[\s\S]|[^"\\\n])*"(?=\s*:)', kind: CodeTokenKind.type),
      ..._plainWords,
    ],
    constants: _words('true false null'),
  ),
  'markup': () => _Grammar(
    rules: [
      _Rule(r'<!--[\s\S]*?(?:-->|$)|<[!?][^>]*>', kind: CodeTokenKind.comment),
      _Rule(
        r'''<script\b(?:"[^"]*"|'[^']*'|[^'">])*>[\s\S]*?(?=</script\s*>)''',
        inside: 'markupScript',
      ),
      _Rule(
        r'''<style\b(?:"[^"]*"|'[^']*'|[^'">])*>[\s\S]*?(?=</style\s*>)''',
        inside: 'markupStyle',
      ),
      _Rule(r'''</?[A-Za-z](?:"[^"]*"|'[^']*'|[^'">])*>''', inside: 'tag'),
      _Rule(r'&#?\w+;', kind: CodeTokenKind.number),
      _Rule(r'[^<&]+'),
    ],
  ),
  'markupScript': () => _afterTag(_script()),
  'markupStyle': () => _afterTag(_grammars['css']!()),
  'tag': () => _Grammar(
    rules: [
      _Rule(r""""[^"]*"|'[^']*'""", kind: CodeTokenKind.string),
      _tagName,
      _Rule(r'''[^\s"'<>/=]+''', kind: CodeTokenKind.type),
      _Rule(r'[<>/=]', kind: CodeTokenKind.punctuation),
    ],
  ),
  'css': () => _Grammar(
    rules: [
      _Rule(r'/\*[\s\S]*?(?:\*/|$)', kind: CodeTokenKind.comment),
      _Rule(r'//[^\n]*', kind: CodeTokenKind.comment, after: '\n;{}'),
      _Rule(r'@[\w-]+|!important\b', kind: CodeTokenKind.keyword),
      _Rule(
        r'[^\s{};@][^{};]*(?=\{)',
        kind: CodeTokenKind.keyword,
        after: '{};',
      ),
      _quoted,
      _Rule(r'[-$\w]+(?=\s*:)', kind: CodeTokenKind.type),
      _Rule(
        r'#[\da-fA-F]{3,8}\b|[+-]?(?:\d+(?:\.\d+)?|\.\d+)(?:%|[A-Za-z]+)?',
        kind: CodeTokenKind.number,
      ),
      _Rule(r'[\w-]+(?=\()', kind: CodeTokenKind.function),
      _Rule(r'[-$\w]+'),
      _punctuation,
    ],
  ),
  'python': () => _Grammar(
    rules: [_hashComment, _tripleQuoted, _annotation, ..._plainWords],
    keywords: _words(
      'and as assert async await break case class continue def del elif else except finally for from global if import in is lambda match nonlocal not or pass raise return self try while with yield',
    ),
    constants: _words('True False None'),
    types: _words(
      'bool bytes complex dict float frozenset int list object set str tuple',
    ),
    capitals: true,
  ),
  'shell': () => _Grammar(
    rules: [
      _hashComment,
      _Rule(r""""(?:\\[\s\S]|[^"\\])*"|'[^']*'""", kind: CodeTokenKind.string),
      _Rule(r'\$(?:\w+|\{[^}\n]*\}|[#?@*$!])', kind: CodeTokenKind.number),
      _Rule(r'[A-Za-z_]\w*(?==)|--?[A-Za-z][\w-]*', kind: CodeTokenKind.type),
      _Rule(
        r'[\w./~@][\w./~:@+-]*',
        kind: CodeTokenKind.function,
        word: true,
        after: '\n|&;(\$',
      ),
      _Rule(r'[\w./~@][\w./~:@+-]*', word: true),
      _punctuation,
      _Rule(r'\$', kind: CodeTokenKind.punctuation),
    ],
    keywords: _words(
      'break case continue do done elif else esac eval exec exit export fi for function if in local readonly return select set shift source then time trap unset until while',
    ),
    constants: _words('true false'),
  ),
  'sql': () => _Grammar(
    rules: [
      _Rule(r'--[^\n]*|/\*[\s\S]*?(?:\*/|$)', kind: CodeTokenKind.comment),
      _Rule(r"'(?:''|[^'])*'", kind: CodeTokenKind.string),
      _Rule(r'"[^"\n]*"|`[^`\n]*`'),
      _number,
      _word,
      _punctuation,
    ],
    keywords: _words(
      'add all alter and as asc begin between by case check column commit constraint create cross database default delete desc distinct drop else end except exists explain foreign from full function grant group having if ilike in index inner insert intersect into is join key left like limit materialized natural not offset on or order outer over partition primary references replace returning revoke right rollback row rows schema select set table then to transaction trigger truncate union unique update using values view when where window with',
    ),
    constants: _words('true false null'),
    types: _words(
      'bigint bigserial boolean bytea char date decimal double float int integer interval json jsonb numeric real serial smallint text time timestamp timestamptz uuid varchar',
    ),
    ignoreCase: true,
  ),
  'yaml': () => _Grammar(
    rules: [
      _hashComment,
      _Rule(r'---|-(?=\s)', kind: CodeTokenKind.punctuation),
      _Rule(
        r'''(?:"[^"\n]*"|'[^'\n]*'|[\w.$/-][\w.$/ -]*)(?=:(?:\s|$))''',
        kind: CodeTokenKind.type,
        after: '\n-{,',
      ),
      _Rule(
        r""""(?:\\[\s\S]|[^"\\])*"|'(?:''|[^'])*'""",
        kind: CodeTokenKind.string,
      ),
      _Rule(
        r'[+-]?\d[\d_]*(?:\.\d+)?(?=[\s,\]}]|$)',
        kind: CodeTokenKind.number,
      ),
      _Rule(r'[&*!][\w.!-]+', kind: CodeTokenKind.type),
      _Rule(r'[[\]{},:|>?]', kind: CodeTokenKind.punctuation),
      _Rule(r'''[^\s[\]{},"'#][^\s[\]{},]*''', word: true),
    ],
    constants: _words('true false null ~'),
  ),
  'toml': () => _Grammar(
    rules: [
      _Rule(r'[#;][^\n]*', kind: CodeTokenKind.comment),
      _Rule(r'\[[^\]\n]*\]+', kind: CodeTokenKind.keyword, after: '\n'),
      _Rule(r'[\w."-]+(?=\s*=)', kind: CodeTokenKind.type),
      _tripleQuoted,
      ..._plainWords,
    ],
    constants: _words('true false'),
  ),
  'docker': () => _Grammar(
    rules: [
      _Rule(r'#[^\n]*', kind: CodeTokenKind.comment, after: '\n'),
      _Rule(
        r""""(?:\\[\s\S]|[^"\\\n])*"|'[^'\n]*'""",
        kind: CodeTokenKind.string,
      ),
      _Rule(
        r'(?:ADD|ARG|CMD|COPY|ENTRYPOINT|ENV|EXPOSE|FROM|HEALTHCHECK|LABEL|ONBUILD|RUN|SHELL|STOPSIGNAL|USER|VOLUME|WORKDIR)\b',
        kind: CodeTokenKind.keyword,
        after: '\n',
      ),
      _Rule(r'AS\b', kind: CodeTokenKind.keyword),
      _Rule(r'\$(?:\w+|\{[^}\n]*\})', kind: CodeTokenKind.number),
      _Rule(r'[A-Za-z_]\w*(?==)|--?[A-Za-z][\w-]*', kind: CodeTokenKind.type),
      _Rule(r'[\w./~][\w./~:@+-]*'),
      _punctuation,
    ],
  ),
  'diff': () => _Grammar(
    // Each rule takes a whole line, so that a sign counts at its start only.
    rules: [
      _Rule(
        r'(?:@@|diff |index |--- |\+\+\+ )[^\n]*\n?',
        kind: CodeTokenKind.comment,
      ),
      _Rule(r'\+[^\n]*\n?', kind: CodeTokenKind.string),
      _Rule(r'-[^\n]*\n?', kind: CodeTokenKind.number),
      _Rule(r'[^\n]*\n|[^\n]+'),
    ],
  ),
  'go': () => _braces(
    'break case chan const continue default defer else fallthrough for func go goto if import interface map package range return select struct switch type var',
    types: 'any bool byte comparable complex64 complex128 error float32 float64 int int8 int16 int32 int64 rune string uint uint8 uint16 uint32 uint64 uintptr',
    extra: [_Rule(r'`[^`]*(?:`|$)', kind: CodeTokenKind.string)],
  ),
  'rust': () => _braces(
    'as async await break const continue crate dyn else enum extern fn for if impl in let loop match mod move mut pub ref return self static struct super trait type unsafe use where while',
    types: 'bool char f32 f64 i8 i16 i32 i64 i128 isize str u8 u16 u32 u64 u128 usize',
    extra: [
      _Rule(r"#!?\[[^\]\n]*\]|'[a-z_]\w*(?!')", kind: CodeTokenKind.type),
      _Rule(r'[a-z_]\w*!(?=\s*[({[])', kind: CodeTokenKind.function),
    ],
  ),
  'java': () => _braces(
    'abstract assert break case catch class const continue default do else enum extends final finally for if implements import instanceof interface native new package permits private protected public record return sealed static strictfp super switch synchronized this throw throws transient try var volatile when while yield',
    types: 'boolean byte char double float int long short void',
    extra: [_tripleQuoted],
  ),
  'kotlin': () => _braces(
    'abstract actual as break by catch class companion const constructor continue crossinline data do else enum expect external final finally for fun get if import in infix init inline inner interface internal is lateinit noinline object open operator out override package private protected public reified return sealed set super suspend tailrec this throw try typealias val var vararg when where while',
    extra: [_tripleQuoted],
  ),
  'swift': () => _braces(
    'actor any as associatedtype async await break case catch class continue convenience default defer deinit do else enum extension fallthrough fileprivate final for func get guard if import in indirect infix init inout internal is lazy let mutating nonmutating open operator override postfix prefix private protocol public repeat required rethrows return self set some static struct subscript super switch throw throws try typealias unowned var weak where while',
    extra: [_tripleQuoted],
  ),
  'c': () => _braces(
    'alignas alignof asm auto break case catch class const consteval constexpr constinit const_cast continue co_await co_return co_yield decltype default delete do dynamic_cast else enum explicit export extern final for friend goto if inline mutable namespace new noexcept operator override private protected public register reinterpret_cast restrict return sizeof static static_assert static_cast struct switch template this throw try typedef typeid typename union using virtual volatile while',
    types: 'bool char char8_t char16_t char32_t double float int int8_t int16_t int32_t int64_t long short signed size_t uint8_t uint16_t uint32_t uint64_t unsigned void wchar_t',
    extra: [
      _Rule(
        r'#\s*(?:define|elif|else|endif|error|if|ifdef|ifndef|include|line|pragma|undef|warning)\b',
        kind: CodeTokenKind.keyword,
      ),
      // The file of an `#include`.
      _Rule(
        r'<[\w./+-]+>(?=[ \t]*(?:\n|$))',
        kind: CodeTokenKind.string,
        after: ' ',
      ),
    ],
  ),
  'csharp': () => _braces(
    'abstract as async await base break case catch checked class const continue default delegate do else enum event explicit extern finally fixed for foreach get goto if implicit in init interface internal is lock namespace new operator out override params private protected public readonly record ref required return sealed set sizeof stackalloc static struct switch this throw try typeof unchecked unsafe using var virtual volatile when where while with yield',
    types: 'bool byte char decimal double dynamic float int long nint object sbyte short string uint ulong ushort void',
    extra: [
      _tripleQuoted,
      _Rule(r'@"(?:""|[^"])*"', kind: CodeTokenKind.string),
      _Rule(
        r'#(?:define|elif|else|endif|error|if|nullable|pragma|region|endregion|undef|warning)\b',
        kind: CodeTokenKind.keyword,
      ),
    ],
  ),
  'ruby': () => _Grammar(
    rules: [
      _hashComment,
      _Rule(r'::', kind: CodeTokenKind.punctuation),
      _Rule(r':[A-Za-z_]\w*[?!]?', kind: CodeTokenKind.number),
      _Rule(r'[A-Za-z_]\w*:(?!:)|@@?[A-Za-z_]\w*', kind: CodeTokenKind.type),
      ..._plainWords,
    ],
    keywords: _words(
      'alias and attr_accessor attr_reader attr_writer begin break case class def do else elsif end ensure extend for if in include module next not or private protected public raise redo require require_relative rescue retry return self super then undef unless until when while yield',
    ),
    constants: _words('true false nil'),
    capitals: true,
  ),
  'php': () => _braces(
    'abstract and as break case catch class clone const continue declare default do echo else elseif enum extends final finally fn for foreach function global if implements include include_once instanceof interface match namespace new or print private protected public readonly require require_once return static switch throw trait try use var while yield',
    types:
        'array bool callable float int iterable mixed object self string void',
    extra: [
      _Rule(r'#\[', kind: CodeTokenKind.type),
      _hashComment,
      _Rule(r'<\?(?:php\b|=)?|\?>', kind: CodeTokenKind.keyword),
    ],
  ),
  'dart': () => _braces(
    'abstract as assert async await base break case catch class const continue covariant default deferred do else enum export extends extension external factory final finally for get if implements import in interface is late library mixin new of on operator part required rethrow return sealed set show static super switch sync this throw try typedef var when while with yield',
    types: 'bool double dynamic int num void',
    extra: [_tripleQuoted],
  ),
};

/// What people write after the three backticks.
const Map<String, String> _languages = {
  'js': 'script',
  'javascript': 'script',
  'mjs': 'script',
  'cjs': 'script',
  'jsx': 'script',
  'ts': 'script',
  'typescript': 'script',
  'mts': 'script',
  'cts': 'script',
  'tsx': 'script',
  'json': 'json',
  'json5': 'json',
  'jsonc': 'json',
  'html': 'markup',
  'xml': 'markup',
  'svg': 'markup',
  'vue': 'markup',
  'astro': 'markup',
  'svelte': 'markup',
  'css': 'css',
  'scss': 'css',
  'less': 'css',
  'py': 'python',
  'python': 'python',
  'sh': 'shell',
  'bash': 'shell',
  'shell': 'shell',
  'zsh': 'shell',
  'sql': 'sql',
  'postgres': 'sql',
  'postgresql': 'sql',
  'mysql': 'sql',
  'sqlite': 'sql',
  'yaml': 'yaml',
  'yml': 'yaml',
  'toml': 'toml',
  'ini': 'toml',
  'docker': 'docker',
  'dockerfile': 'docker',
  'diff': 'diff',
  'patch': 'diff',
  'go': 'go',
  'golang': 'go',
  'rs': 'rust',
  'rust': 'rust',
  'java': 'java',
  'kt': 'kotlin',
  'kts': 'kotlin',
  'kotlin': 'kotlin',
  'swift': 'swift',
  'c': 'c',
  'h': 'c',
  'cpp': 'c',
  'c++': 'c',
  'cc': 'c',
  'hpp': 'c',
  'cs': 'csharp',
  'csharp': 'csharp',
  'c#': 'csharp',
  'rb': 'ruby',
  'ruby': 'ruby',
  'php': 'php',
  'dart': 'dart',
};

final Map<String, _Grammar> _built = {};

_Grammar _grammarNamed(String name) => _built[name] ??= _grammars[name]!();

void _read(String code, _Grammar grammar, List<CodeToken> tokens) {
  // The last character that says something: not a blank, not a comment.
  var before = '';
  var at = 0;

  void push(String text, CodeTokenKind? kind) {
    if (tokens.isNotEmpty && tokens.last.kind == kind) {
      tokens.last = (text: tokens.last.text + text, kind: kind);
    } else {
      tokens.add((text: text, kind: kind));
    }
  }

  bool startsLine() {
    // The shell goes on after a backslash.
    if (before == r'\') return false;
    var start = at;
    while (start > 0 && (code[start - 1] == ' ' || code[start - 1] == '\t')) {
      start--;
    }
    return start == 0 || code[start - 1] == '\n';
  }

  bool fits(_Rule rule) {
    final after = rule.after;
    return after == null ||
        before.isEmpty ||
        after.contains(before) ||
        (after.contains('\n') && startsLine());
  }

  while (at < code.length) {
    var text = '';
    _Rule? found;
    for (final rule in grammar.rules) {
      if (!fits(rule)) continue;
      text = rule.match.matchAsPrefix(code, at)?[0] ?? '';
      if (text.isNotEmpty) {
        found = rule;
        break;
      }
    }
    if (found == null) text = _blanksOrOne.matchAsPrefix(code, at)![0]!;
    if (found?.inside case final inside?) {
      _read(text, _grammarNamed(inside), tokens);
      before = text[text.length - 1];
    } else {
      final kind =
          (found?.word ?? false
              ? grammar.kindOf(text, before, code, at + text.length)
              : null) ??
          found?.kind;
      push(text, kind);
      final end = text.trimRight();
      if (kind == CodeTokenKind.keyword) {
        before = ' ';
      } else if (kind != CodeTokenKind.comment && end.isNotEmpty) {
        before = end[end.length - 1];
      }
    }
    at += text.length;
  }
}

/// Splits code into the pieces that a code block colors. It looks at words and
/// signs and not at the meaning of the code, which is enough to read an
/// example. A [language] that it does not know gives one piece without a kind.
List<CodeToken> highlightCode(String code, String? language) {
  if (code.isEmpty) return const [];
  final name = _languages[language?.trim().toLowerCase()];
  if (name == null || code.length > _longest) return [(text: code, kind: null)];
  final tokens = <CodeToken>[];
  _read(code, _grammarNamed(name), tokens);
  return tokens;
}
