/** What a piece of code is. */
export type CodeTokenKind =
  | 'comment'
  | 'keyword'
  | 'string'
  | 'number'
  | 'type'
  | 'function'
  | 'punctuation'

export interface CodeToken {
  text: string
  /** Left out for names and blanks, which keep the colour of the code. */
  kind?: CodeTokenKind
}

/*
 * The languages are data that `code_highlighter.dart` of the Flutter package
 * has too, rule by rule: change both. `__tests__/highlight-code.json` holds
 * what both have to make of some code.
 */

interface Rule {
  /** What the match is. Nothing for text that keeps the colour of the code. */
  kind?: CodeTokenKind
  /** Tried where the rule before ended, so every expression is sticky. */
  match: RegExp
  /** The match is a word: the lists of the language say what it is. */
  word?: boolean
  /**
   * Only after one of these characters, blanks and comments left out, or at
   * the start. A keyword counts as a space, and a new line as `\n`.
   */
  after?: string
  /** The match holds code of this language. */
  inside?: string
}

interface Grammar {
  rules: Rule[]
  keywords?: Set<string>
  /** `true`, `null` and the like, which have the colour of numbers. */
  constants?: Set<string>
  types?: Set<string>
  /** A name with a capital letter is a type. */
  capitals?: boolean
  ignoreCase?: boolean
}

/** Above this many characters the code stays plain, so that a page never waits for it. */
const longest = 100_000

const words = (list: string) => new Set(list.split(' '))

const slashComment: Rule = { kind: 'comment', match: /\/\/[^\n]*|\/\*[\s\S]*?(?:\*\/|$)/y }
const hashComment: Rule = { kind: 'comment', match: /#[^\n]*/y }
const quoted: Rule = { kind: 'string', match: /"(?:\\[\s\S]|[^"\\\n])*"|'(?:\\[\s\S]|[^'\\\n])*'/y }
const tripleQuoted: Rule = { kind: 'string', match: /[rRbBfFuU]{0,2}("{3}|'{3})[\s\S]*?(?:\1|$)/y }
const backticked: Rule = { kind: 'string', match: /`(?:\\[\s\S]|[^`\\])*(?:`|$)/y }
const annotation: Rule = { kind: 'type', match: /@[A-Za-z_][\w.]*/y }
const number: Rule = {
  kind: 'number',
  match: /(?:0[xX][\da-fA-F_]+|0[bB][01_]+|\d[\d_]*(?:\.\d[\d_]*)?(?:[eE][+-]?\d+)?)\w*/y,
}
const word: Rule = { word: true, match: /[A-Za-z_$\u00aa-\uffff][\w$\u00aa-\uffff]*/y }
const punctuation: Rule = { kind: 'punctuation', match: /[{}()[\],;:.<>=+\-*/%!&|^~?@#\\]/y }

const plainWords = [quoted, number, word, punctuation]

/** The languages with braces, and those that write comments in the same way. */
const braces = (keywords: string, types = '', extra: Rule[] = []): Grammar => ({
  rules: [slashComment, ...extra, annotation, ...plainWords],
  keywords: words(keywords),
  constants: words('true false null nil undefined NaN Infinity None'),
  types: words(types),
  capitals: true,
})

const script = () =>
  braces(
    'abstract as async await break case catch class const continue debugger declare default delete do else enum export extends finally for from function if implements import in infer instanceof interface keyof let namespace new of override private protected public readonly return satisfies static super switch this throw try type typeof var void while with yield',
    'any bigint boolean never number object string symbol unknown',
    [
      // A name like any other, as in `{ type: 'text' }`.
      { match: /(?:as|from|of|type)(?=\s*[:=,.;)}(?])/y },
      backticked,
      {
        kind: 'string',
        match: /\/(?![*/])(?:\\[^\n]|\[(?:\\[^\n]|[^\]\\\n])*\]|[^/\\\n[])+\/[a-z]*/y,
        // Not after `<` and `}`, where a tag of JSX ends.
        after: ' (,=:[!&|?{;+-*%~^>',
      },
    ],
  )

const tagName: Rule = { kind: 'keyword', match: /[A-Za-z][\w:.-]*/y, after: '</' }

const grammars: Record<string, () => Grammar> = {
  script,
  json: () => ({
    rules: [slashComment, { kind: 'type', match: /"(?:\\[\s\S]|[^"\\\n])*"(?=\s*:)/y }, ...plainWords],
    constants: words('true false null'),
  }),
  markup: () => ({
    rules: [
      { kind: 'comment', match: /<!--[\s\S]*?(?:-->|$)|<[!?][^>]*>/y },
      {
        match: /<script\b(?:"[^"]*"|'[^']*'|[^'">])*>[\s\S]*?(?=<\/script\s*>)/y,
        inside: 'markupScript',
      },
      {
        match: /<style\b(?:"[^"]*"|'[^']*'|[^'">])*>[\s\S]*?(?=<\/style\s*>)/y,
        inside: 'markupStyle',
      },
      { match: /<\/?[A-Za-z](?:"[^"]*"|'[^']*'|[^'">])*>/y, inside: 'tag' },
      { kind: 'number', match: /&#?\w+;/y },
      { match: /[^<&]+/y },
    ],
  }),
  markupScript: () => {
    const grammar = script()
    return { ...grammar, rules: [{ match: /<(?:"[^"]*"|'[^']*'|[^'">])*>/y, after: '', inside: 'tag' }, ...grammar.rules] }
  },
  markupStyle: () => {
    const grammar = grammars.css()
    return { ...grammar, rules: [{ match: /<(?:"[^"]*"|'[^']*'|[^'">])*>/y, after: '', inside: 'tag' }, ...grammar.rules] }
  },
  tag: () => ({
    rules: [
      { kind: 'string', match: /"[^"]*"|'[^']*'/y },
      tagName,
      { kind: 'type', match: /[^\s"'<>/=]+/y },
      { kind: 'punctuation', match: /[<>/=]/y },
    ],
  }),
  css: () => ({
    rules: [
      { kind: 'comment', match: /\/\*[\s\S]*?(?:\*\/|$)/y },
      { kind: 'comment', match: /\/\/[^\n]*/y, after: '\n;{}' },
      { kind: 'keyword', match: /@[\w-]+|!important\b/y },
      { kind: 'keyword', match: /[^\s{};@][^{};]*(?=\{)/y, after: '{};' },
      quoted,
      { kind: 'type', match: /[-$\w]+(?=\s*:)/y },
      { kind: 'number', match: /#[\da-fA-F]{3,8}\b|[+-]?(?:\d+(?:\.\d+)?|\.\d+)(?:%|[A-Za-z]+)?/y },
      { kind: 'function', match: /[\w-]+(?=\()/y },
      { match: /[-$\w]+/y },
      punctuation,
    ],
  }),
  python: () => ({
    rules: [hashComment, tripleQuoted, annotation, ...plainWords],
    keywords: words(
      'and as assert async await break case class continue def del elif else except finally for from global if import in is lambda match nonlocal not or pass raise return self try while with yield',
    ),
    constants: words('True False None'),
    types: words('bool bytes complex dict float frozenset int list object set str tuple'),
    capitals: true,
  }),
  shell: () => ({
    rules: [
      hashComment,
      { kind: 'string', match: /"(?:\\[\s\S]|[^"\\])*"|'[^']*'/y },
      { kind: 'number', match: /\$(?:\w+|\{[^}\n]*\}|[#?@*$!])/y },
      { kind: 'type', match: /[A-Za-z_]\w*(?==)|--?[A-Za-z][\w-]*/y },
      { kind: 'function', word: true, match: /[\w./~@][\w./~:@+-]*/y, after: '\n|&;($' },
      { word: true, match: /[\w./~@][\w./~:@+-]*/y },
      punctuation,
      { kind: 'punctuation', match: /\$/y },
    ],
    keywords: words(
      'break case continue do done elif else esac eval exec exit export fi for function if in local readonly return select set shift source then time trap unset until while',
    ),
    constants: words('true false'),
  }),
  sql: () => ({
    rules: [
      { kind: 'comment', match: /--[^\n]*|\/\*[\s\S]*?(?:\*\/|$)/y },
      { kind: 'string', match: /'(?:''|[^'])*'/y },
      { match: /"[^"\n]*"|`[^`\n]*`/y },
      number,
      word,
      punctuation,
    ],
    keywords: words(
      'add all alter and as asc begin between by case check column commit constraint create cross database default delete desc distinct drop else end except exists explain foreign from full function grant group having if ilike in index inner insert intersect into is join key left like limit materialized natural not offset on or order outer over partition primary references replace returning revoke right rollback row rows schema select set table then to transaction trigger truncate union unique update using values view when where window with',
    ),
    constants: words('true false null'),
    types: words(
      'bigint bigserial boolean bytea char date decimal double float int integer interval json jsonb numeric real serial smallint text time timestamp timestamptz uuid varchar',
    ),
    ignoreCase: true,
  }),
  yaml: () => ({
    rules: [
      hashComment,
      { kind: 'punctuation', match: /---|-(?=\s)/y },
      { kind: 'type', match: /(?:"[^"\n]*"|'[^'\n]*'|[\w.$/-][\w.$/ -]*)(?=:(?:\s|$))/y, after: '\n-{,' },
      { kind: 'string', match: /"(?:\\[\s\S]|[^"\\])*"|'(?:''|[^'])*'/y },
      { kind: 'number', match: /[+-]?\d[\d_]*(?:\.\d+)?(?=[\s,\]}]|$)/y },
      { kind: 'type', match: /[&*!][\w.!-]+/y },
      { kind: 'punctuation', match: /[[\]{},:|>?]/y },
      { word: true, match: /[^\s[\]{},"'#][^\s[\]{},]*/y },
    ],
    constants: words('true false null ~'),
  }),
  toml: () => ({
    rules: [
      { kind: 'comment', match: /[#;][^\n]*/y },
      { kind: 'keyword', match: /\[[^\]\n]*\]+/y, after: '\n' },
      { kind: 'type', match: /[\w."-]+(?=\s*=)/y },
      tripleQuoted,
      ...plainWords,
    ],
    constants: words('true false'),
  }),
  docker: () => ({
    rules: [
      { kind: 'comment', match: /#[^\n]*/y, after: '\n' },
      { kind: 'string', match: /"(?:\\[\s\S]|[^"\\\n])*"|'[^'\n]*'/y },
      {
        kind: 'keyword',
        match: /(?:ADD|ARG|CMD|COPY|ENTRYPOINT|ENV|EXPOSE|FROM|HEALTHCHECK|LABEL|ONBUILD|RUN|SHELL|STOPSIGNAL|USER|VOLUME|WORKDIR)\b/y,
        after: '\n',
      },
      { kind: 'keyword', match: /AS\b/y },
      { kind: 'number', match: /\$(?:\w+|\{[^}\n]*\})/y },
      { kind: 'type', match: /[A-Za-z_]\w*(?==)|--?[A-Za-z][\w-]*/y },
      { match: /[\w./~][\w./~:@+-]*/y },
      punctuation,
    ],
  }),
  diff: () => ({
    // Each rule takes a whole line, so that a sign counts at its start only.
    rules: [
      { kind: 'comment', match: /(?:@@|diff |index |--- |\+\+\+ )[^\n]*\n?/y },
      { kind: 'string', match: /\+[^\n]*\n?/y },
      { kind: 'number', match: /-[^\n]*\n?/y },
      { match: /[^\n]*\n|[^\n]+/y },
    ],
  }),
  go: () =>
    braces(
      'break case chan const continue default defer else fallthrough for func go goto if import interface map package range return select struct switch type var',
      'any bool byte comparable complex64 complex128 error float32 float64 int int8 int16 int32 int64 rune string uint uint8 uint16 uint32 uint64 uintptr',
      [{ kind: 'string', match: /`[^`]*(?:`|$)/y }],
    ),
  rust: () =>
    braces(
      'as async await break const continue crate dyn else enum extern fn for if impl in let loop match mod move mut pub ref return self static struct super trait type unsafe use where while',
      'bool char f32 f64 i8 i16 i32 i64 i128 isize str u8 u16 u32 u64 u128 usize',
      [
        { kind: 'type', match: /#!?\[[^\]\n]*\]|'[a-z_]\w*(?!')/y },
        { kind: 'function', match: /[a-z_]\w*!(?=\s*[({[])/y },
      ],
    ),
  java: () =>
    braces(
      'abstract assert break case catch class const continue default do else enum extends final finally for if implements import instanceof interface native new package permits private protected public record return sealed static strictfp super switch synchronized this throw throws transient try var volatile when while yield',
      'boolean byte char double float int long short void',
      [tripleQuoted],
    ),
  kotlin: () =>
    braces(
      'abstract actual as break by catch class companion const constructor continue crossinline data do else enum expect external final finally for fun get if import in infix init inline inner interface internal is lateinit noinline object open operator out override package private protected public reified return sealed set super suspend tailrec this throw try typealias val var vararg when where while',
      '',
      [tripleQuoted],
    ),
  swift: () =>
    braces(
      'actor any as associatedtype async await break case catch class continue convenience default defer deinit do else enum extension fallthrough fileprivate final for func get guard if import in indirect infix init inout internal is lazy let mutating nonmutating open operator override postfix prefix private protocol public repeat required rethrows return self set some static struct subscript super switch throw throws try typealias unowned var weak where while',
      '',
      [tripleQuoted],
    ),
  c: () =>
    braces(
      'alignas alignof asm auto break case catch class const consteval constexpr constinit const_cast continue co_await co_return co_yield decltype default delete do dynamic_cast else enum explicit export extern final for friend goto if inline mutable namespace new noexcept operator override private protected public register reinterpret_cast restrict return sizeof static static_assert static_cast struct switch template this throw try typedef typeid typename union using virtual volatile while',
      'bool char char8_t char16_t char32_t double float int int8_t int16_t int32_t int64_t long short signed size_t uint8_t uint16_t uint32_t uint64_t unsigned void wchar_t',
      [
        { kind: 'keyword', match: /#\s*(?:define|elif|else|endif|error|if|ifdef|ifndef|include|line|pragma|undef|warning)\b/y },
        // The file of an `#include`.
        { kind: 'string', match: /<[\w./+-]+>(?=[ \t]*(?:\n|$))/y, after: ' ' },
      ],
    ),
  csharp: () =>
    braces(
      'abstract as async await base break case catch checked class const continue default delegate do else enum event explicit extern finally fixed for foreach get goto if implicit in init interface internal is lock namespace new operator out override params private protected public readonly record ref required return sealed set sizeof stackalloc static struct switch this throw try typeof unchecked unsafe using var virtual volatile when where while with yield',
      'bool byte char decimal double dynamic float int long nint object sbyte short string uint ulong ushort void',
      [
        tripleQuoted,
        { kind: 'string', match: /@"(?:""|[^"])*"/y },
        { kind: 'keyword', match: /#(?:define|elif|else|endif|error|if|nullable|pragma|region|endregion|undef|warning)\b/y },
      ],
    ),
  ruby: () => ({
    rules: [
      hashComment,
      { kind: 'punctuation', match: /::/y },
      { kind: 'number', match: /:[A-Za-z_]\w*[?!]?/y },
      { kind: 'type', match: /[A-Za-z_]\w*:(?!:)|@@?[A-Za-z_]\w*/y },
      ...plainWords,
    ],
    keywords: words(
      'alias and attr_accessor attr_reader attr_writer begin break case class def do else elsif end ensure extend for if in include module next not or private protected public raise redo require require_relative rescue retry return self super then undef unless until when while yield',
    ),
    constants: words('true false nil'),
    capitals: true,
  }),
  php: () =>
    braces(
      'abstract and as break case catch class clone const continue declare default do echo else elseif enum extends final finally fn for foreach function global if implements include include_once instanceof interface match namespace new or print private protected public readonly require require_once return static switch throw trait try use var while yield',
      'array bool callable float int iterable mixed object self string void',
      [
        { kind: 'type', match: /#\[/y },
        hashComment,
        { kind: 'keyword', match: /<\?(?:php\b|=)?|\?>/y },
      ],
    ),
  dart: () =>
    braces(
      'abstract as assert async await base break case catch class const continue covariant default deferred do else enum export extends extension external factory final finally for get if implements import in interface is late library mixin new of on operator part required rethrow return sealed set show static super switch sync this throw try typedef var when while with yield',
      'bool double dynamic int num void',
      [tripleQuoted],
    ),
}

/** What people write after the three backticks. */
const languages: Record<string, string> = {
  js: 'script', javascript: 'script', mjs: 'script', cjs: 'script', jsx: 'script',
  ts: 'script', typescript: 'script', mts: 'script', cts: 'script', tsx: 'script',
  json: 'json', json5: 'json', jsonc: 'json',
  html: 'markup', xml: 'markup', svg: 'markup', vue: 'markup', astro: 'markup', svelte: 'markup',
  css: 'css', scss: 'css', less: 'css',
  py: 'python', python: 'python',
  sh: 'shell', bash: 'shell', shell: 'shell', zsh: 'shell',
  sql: 'sql', postgres: 'sql', postgresql: 'sql', mysql: 'sql', sqlite: 'sql',
  yaml: 'yaml', yml: 'yaml',
  toml: 'toml', ini: 'toml',
  docker: 'docker', dockerfile: 'docker',
  diff: 'diff', patch: 'diff',
  go: 'go', golang: 'go',
  rs: 'rust', rust: 'rust',
  java: 'java',
  kt: 'kotlin', kts: 'kotlin', kotlin: 'kotlin',
  swift: 'swift',
  c: 'c', h: 'c', cpp: 'c', 'c++': 'c', cc: 'c', hpp: 'c', cs: 'csharp', csharp: 'csharp', 'c#': 'csharp',
  rb: 'ruby', ruby: 'ruby',
  php: 'php',
  dart: 'dart',
}

const built = new Map<string, Grammar>()

function grammarNamed(name: string): Grammar {
  let grammar = built.get(name)
  if (!grammar) {
    grammar = grammars[name]()
    built.set(name, grammar)
  }
  return grammar
}

function kindOfWord(grammar: Grammar, text: string, before: string, code: string, end: number): CodeTokenKind | undefined {
  const name = grammar.ignoreCase ? text.toLowerCase() : text
  let next = end
  while (code[next] === ' ') next++
  const called = code[next] === '('
  // After a dot it is a name, as in `map.delete`.
  if (before !== '.') {
    if (grammar.keywords?.has(name)) return 'keyword'
    if (grammar.constants?.has(name)) return 'number'
    if (grammar.types?.has(name)) return 'type'
  }
  if (grammar.capitals && /^[A-Z]\w*[a-z]/.test(text) && !(called && before === '.')) return 'type'
  return called ? 'function' : undefined
}

const blanksOrOne = /\s+|[\s\S]/y

function matchAt(expression: RegExp, code: string, at: number): string {
  expression.lastIndex = at
  return expression.exec(code)?.[0] ?? ''
}

function read(code: string, grammar: Grammar, tokens: CodeToken[]): void {
  /** The last character that says something: not a blank, not a comment. */
  let before = ''
  let at = 0

  const push = (text: string, kind?: CodeTokenKind) => {
    const last = tokens[tokens.length - 1]
    if (last && last.kind === kind) last.text += text
    else tokens.push(kind ? { text, kind } : { text })
  }
  const startsLine = () => {
    // The shell goes on after a backslash.
    if (before === '\\') return false
    let start = at
    while (start > 0 && (code[start - 1] === ' ' || code[start - 1] === '\t')) start--
    return start === 0 || code[start - 1] === '\n'
  }
  const fits = (rule: Rule) =>
    rule.after === undefined ||
    before === '' ||
    rule.after.includes(before) ||
    (rule.after.includes('\n') && startsLine())

  while (at < code.length) {
    let text = ''
    const rule = grammar.rules.find((candidate) => {
      if (!fits(candidate)) return false
      text = matchAt(candidate.match, code, at)
      return text !== ''
    })
    if (!rule) text = matchAt(blanksOrOne, code, at)
    if (rule?.inside) {
      read(text, grammarNamed(rule.inside), tokens)
      before = text[text.length - 1]
    } else {
      const kind = (rule?.word && kindOfWord(grammar, text, before, code, at + text.length)) || rule?.kind
      push(text, kind)
      const end = text.trimEnd()
      if (kind === 'keyword') before = ' '
      else if (kind !== 'comment' && end) before = end[end.length - 1]
    }
    at += text.length
  }
}

/**
 * Splits code into the pieces that a code block colours. It looks at words and
 * signs and not at the meaning of the code, which is enough to read an example.
 * A language that it does not know gives one piece without a kind.
 *
 * ```ts
 * highlightCode('return 1', 'js')
 * // [{ text: 'return', kind: 'keyword' }, { text: ' ' }, { text: '1', kind: 'number' }]
 * ```
 */
export function highlightCode(code: string, language?: string): CodeToken[] {
  if (!code) return []
  const name = language?.trim().toLowerCase() ?? ''
  if (!Object.prototype.hasOwnProperty.call(languages, name) || code.length > longest) return [{ text: code }]
  const tokens: CodeToken[] = []
  read(code, grammarNamed(languages[name]), tokens)
  return tokens
}

/**
 * The class of a piece of code, in Prism's words: whatever paints code that
 * Prism marked up paints this too.
 */
export const codeTokenClass = (kind: CodeTokenKind): string => `token ${kind === 'type' ? 'class-name' : kind}`
