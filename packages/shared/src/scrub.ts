/**
 * scrub — removes secrets and personal data from text before it leaves the
 * browser in a telemetry report.
 *
 * `scrubUrl` drops a URL's user info, redacts the values of query and
 * fragment parameters whose names carry secrets (`token`, `code`, `state`,
 * `signature`, …), including inside a URL carried in another parameter
 * (`return_to=/page?token=…`), and redacts any parameter value or path segment
 * that holds an email address or a phone number, encoded or not. `scrubPath`
 * also redacts a path's identifiers, for a page's address. `scrubText` finds
 * absolute URLs, bearer and basic credentials, JWTs, secrets written as
 * `name=value` or `"name": "value"`, email addresses and international phone
 * numbers inside free text and redacts them.
 *
 * Zero-dependency and deterministic: it reads only its input.
 */

/** What a redacted value is replaced with. */
export const REDACTED = 'redacted'

/** Parameter names whose values are always secret. Compared lower-case. */
const SECRET_PARAMETERS: ReadonlySet<string> = new Set([
  'code',
  'state',
  'key',
  'sig',
  'signature',
  'password',
  'passwd',
  'pwd',
  'token',
  'access_token',
  'refresh_token',
  'id_token',
  'client_secret',
  'secret',
  'apikey',
  'api_key',
  'otp',
  'ticket',
  'session',
  'sessionid',
  'session_id',
  'auth',
  'authorization',
  'jwt',
  'assertion',
  'samlresponse',
  'code_verifier',
  'credential',
  'access_key',
  'auth_code',
  'private_key',
  'sid',
  'sessid',
  'jsessionid',
  'phpsessid',
  'cookie',
  'set-cookie',
  'pw',
  'pass',
  'pin',
])

/** A parameter whose name contains one of these is secret too (`X-Amz-Signature`, `x-api-key`). */
const SECRET_FRAGMENTS = [
  'token',
  'secret',
  'password',
  'signature',
  'credential',
  'apikey',
  'api_key',
  'api-key',
  'access_key',
  'private_key',
  'session',
  'sessid',
  '.sid',
  'passphrase',
]

/**
 * Secret names that are also everyday words (`error code: 500`, `state: open`,
 * a JSON error body's `"code": "not_found"`): secret after `=`, as a URL or a
 * form body writes them, but not after `:`.
 */
const EVERYDAY_SECRET_NAMES: ReadonlySet<string> = new Set([
  'code',
  'state',
  'key',
  'sig',
  'ticket',
  'auth',
  'otp',
  'pw',
  'pass',
  'pin',
])

/** How deep URLs carried in parameters are followed; anything deeper that could hide one is redacted. */
const MAX_NESTING = 4

/** Whether a query or fragment parameter named `name` carries a secret. */
export function isSecretParameter(name: string): boolean {
  const lower = name.toLowerCase()
  return SECRET_PARAMETERS.has(lower) || SECRET_FRAGMENTS.some((part) => lower.includes(part))
}

/** The origin a relative URL carried inside a parameter is resolved against, only to be parsed. */
const NESTED_ORIGIN = 'http://nested.invalid'

/**
 * Whether a parameter value looks like a URL with parameters of its own: a `?`
 * or `#` with an `=` somewhere after it. Two index scans, linear in the value,
 * so a long hostile value (`####…`) cannot make it slow.
 */
function carriesParameters(value: string): boolean {
  const start = value.search(/[?#]/)
  return start !== -1 && value.includes('=', start)
}

/** Whether the absolute URL `value` names a user or a password. */
function hasUserInfo(value: string): boolean {
  const url = new URL(value)
  return url.username !== '' || url.password !== ''
}

/** Whether `value` is an absolute URL: one that parses with no base. */
function isAbsoluteUrl(value: string): boolean {
  try {
    new URL(value)
    return true
  } catch {
    // No scheme: a path, a query or a protocol-relative address, read against a base.
    return false
  }
}

/**
 * A URL carried in a parameter (`return_to=/page?token=…`), scrubbed. An
 * absolute one is scrubbed as it is. A relative one is resolved against a
 * placeholder origin only so it can be parsed, and goes back as the path,
 * query and fragment it was, decided by the parsed origin and never by
 * comparing text; a protocol-relative one (`//host/…`) names its own host and
 * stays absolute.
 */
function scrubNested(value: string, depth: number): string {
  if (isAbsoluteUrl(value)) {
    // An absolute URL is scrubbed when it carries parameters, user info or personal data in its
    // path; one with none of them is left exactly as it was written.
    const plain = !carriesParameters(value) && !hasUserInfo(value)
    if (plain && redactPersonal(decoded_(value)) === decoded_(value)) return value
    return depth > MAX_NESTING ? REDACTED : scrubUrlAt(value, undefined, depth)
  }
  if (!carriesParameters(value)) {
    // A plain value: an address or a number in it is the person's, whatever else it says.
    if (redactPersonal(value) !== value) return REDACTED
    return scrubEncodedAgain(value, depth)
  }
  if (depth > MAX_NESTING) return REDACTED
  const scrubbed = scrubUrlAt(value, NESTED_ORIGIN, depth)
  let resolved: URL
  try {
    resolved = new URL(scrubbed)
  } catch {
    // scrubUrl could not read it either and kept only what precedes its query.
    return scrubbed
  }
  if (resolved.origin !== NESTED_ORIGIN) return scrubbed
  return `${resolved.pathname}${resolved.search}${resolved.hash}`
}

/**
 * A value encoded once more than its parameter needs (`https%3A%2F%2F…` after
 * the parameter's own decoding): decoded and scrubbed as a nested URL, and
 * kept as written when that finds nothing to remove.
 */
function scrubEncodedAgain(value: string, depth: number): string {
  if (!value.includes('%')) return value
  const decoded = decoded_(value)
  if (decoded === value) return value
  if (depth > MAX_NESTING) return REDACTED
  const scrubbed = scrubNested(decoded, depth + 1)
  return scrubbed === decoded ? value : scrubbed
}

/** `text` percent-decoded, or as it is when it is not valid percent-encoding. */
function decoded_(text: string): string {
  try {
    return decodeURIComponent(text)
  } catch {
    return text
  }
}

function scrubParameters(
  text: string,
  depth: number,
): { readonly text: string; readonly changed: boolean } {
  const parameters = new URLSearchParams(text)
  let changed = false
  const kept = new URLSearchParams()
  for (const [name, value] of parameters) {
    // URLSearchParams has decoded the value, so an encoded address (`alice%40example.com`) is
    // seen as the address it is.
    const scrubbed = isSecretParameter(name) ? REDACTED : scrubNested(value, depth + 1)
    if (scrubbed !== value) changed = true
    kept.append(name, scrubbed)
  }
  return { text: kept.toString(), changed }
}

/**
 * `raw` without user info and with every secret parameter's value redacted,
 * in the query and in a fragment that carries parameters. A relative `raw` is
 * resolved against `base`. A URL that cannot be parsed is kept only up to its
 * query or fragment, without user info. A URL with nothing secret comes back
 * as the URL parser writes it.
 */
export function scrubUrl(raw: string, base?: string): string {
  return scrubUrlAt(raw, base, 0)
}

function scrubUrlAt(raw: string, base: string | undefined, depth: number): string {
  let url: URL
  try {
    url = base === undefined ? new URL(raw) : new URL(raw, base)
  } catch {
    // Not a URL: keep what precedes any query or fragment, the part that
    // cannot carry a parameter, and drop user info.
    return (raw.split(/[?#]/, 1)[0] ?? '').replace(/\/\/[^/]*@/, '//')
  }
  url.username = ''
  url.password = ''
  const path = scrubPathSegments(url.pathname, () => false)
  if (path !== url.pathname) url.pathname = path
  if (url.search) {
    const { text, changed } = scrubParameters(url.search.slice(1), depth)
    if (changed) url.search = text
  }
  if (url.hash.includes('=')) {
    const fragment = url.hash.slice(1)
    // A hash router's route (`#/callback?code=…`) keeps its path; only what follows its `?` is
    // parameters. A fragment with no `?` (`#access_token=…`) is parameters throughout.
    const query = fragment.indexOf('?')
    const route = query === -1 ? '' : fragment.slice(0, query + 1)
    const { text, changed } = scrubParameters(
      query === -1 ? fragment : fragment.slice(query + 1),
      depth,
    )
    if (changed) url.hash = `${route}${text}`
  }
  return url.toString()
}

/**
 * `pathname` with every segment that holds an email address or a phone number
 * (decoded first, so `alice%40example.com` counts), or that `isIdentifier`
 * picks, replaced by REDACTED.
 */
function scrubPathSegments(pathname: string, isIdentifier: (segment: string) => boolean): string {
  return pathname
    .split('/')
    .map((segment) => {
      if (segment === '') return segment
      const plain = decoded_(segment)
      return redactPersonal(plain) !== plain || isIdentifier(plain) ? REDACTED : segment
    })
    .join('/')
}

/**
 * Whether a path segment names one record rather than a place in the app: a
 * long run of digits, a mix of letters and digits eight or more long (an id, a
 * hash, a reset code), or anything 32 or more long.
 */
function isIdentifierSegment(segment: string): boolean {
  if (segment.length >= 32) return true
  if (/^\d{6,}$/.test(segment)) return true
  return segment.length >= 8 && /\d/.test(segment) && /[A-Za-z]/.test(segment)
}

/**
 * A page's path as a report may carry it: every segment that holds an email
 * address or a phone number, or that names one record (an id, a hash, a reset
 * code), redacted, so `/users/alice@example.com/reset/7f3a9c1e2b` becomes
 * `/users/redacted/reset/redacted`.
 */
export function scrubPath(pathname: string): string {
  return scrubPathSegments(pathname, isIdentifierSegment)
}

const ABSOLUTE_URL = /(?:https?|wss?):\/\/[^\s"'<>`]+/gi
const BEARER = /\b(Bearer|Basic)\s+([A-Za-z0-9._~+/=-]+)/gi
const PHONE = /\+\d[\d\s().-]{6,}\d/g
/** A phone number whose `+` is encoded and whose spaces may be too (`%2B44 7700 900123`). */
const ENCODED_PHONE = /%2[Bb]\d(?:[\d().-]|\s|%20|\+){6,}\d/g

const isAlpha = (c: string | undefined): boolean =>
  c !== undefined && ((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z'))
const isDigit = (c: string | undefined): boolean => c !== undefined && c >= '0' && c <= '9'
/** Letters beyond ASCII count too, so `zoë@exämple.com` is an address. */
const isWide = (c: string | undefined): boolean => c !== undefined && c > '\u007f'
const isDomainChar = (c: string | undefined): boolean =>
  isAlpha(c) || isDigit(c) || c === '.' || c === '-' || isWide(c)
const isLocalChar = (c: string | undefined): boolean =>
  isDomainChar(c) || c === '_' || c === '%' || c === '+'

/** The next `@` and the next `%40` (an encoded one), each found once and kept until passed. */
interface NextCandidates {
  plain: number
  encoded: number
}

/** The next `@` or `%40` at or after `search`, and how wide it is; null when there is none. */
function nextCandidate(
  text: string,
  search: number,
  next: NextCandidates,
): { readonly at: number; readonly width: number } | null {
  if (next.plain !== -1 && next.plain < search) next.plain = text.indexOf('@', search)
  if (next.encoded !== -1 && next.encoded < search) next.encoded = text.indexOf('%40', search)
  if (next.plain === -1 && next.encoded === -1) return null
  const encoded = next.plain === -1 || (next.encoded !== -1 && next.encoded < next.plain)
  return encoded ? { at: next.encoded, width: 3 } : { at: next.plain, width: 1 }
}

/**
 * Where the local part before the `@` at `at` starts: scanned back no further
 * than `back`, and, when that reaches `floor` (the end of an encoded `%40`
 * candidate), on to `jump`, where that candidate's own local part began.
 */
function localStart(text: string, at: number, back: number, floor: number, jump: number): number {
  let start = at
  while (start > back && isLocalChar(text[start - 1])) start -= 1
  return start === back && back === floor && jump < floor ? jump : start
}

/**
 * Where the address whose `@` (of `width` characters) is at `at` ends: after
 * the letters following the last `.` of its domain that two or more letters
 * follow; -1 when there is no such `.`.
 */
function addressEnd(text: string, at: number, width: number): number {
  let end = at + width
  while (end < text.length && isDomainChar(text[end])) end += 1
  for (let dot = end - 3; dot > at + width; dot -= 1) {
    if (text[dot] === '.' && isAlpha(text[dot + 1]) && isAlpha(text[dot + 2])) {
      let after = dot + 3
      while (after < end && isAlpha(text[after])) after += 1
      return after
    }
  }
  return -1
}

/**
 * `text` with every email address redacted: the matches of
 * `[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}`, found by scanning out from
 * each `@` instead of by that pattern, which backtracks quadratically on a long
 * run of address characters with no `@` (`%23%23…`). Each character is read a
 * bounded number of times, so a hostile message cannot make it slow. A match
 * never reaches back into an earlier one, and its domain ends after the last
 * `.` that two or more letters follow, as the pattern's greedy reading does.
 */
function redactEmails(text: string): string {
  let out = ''
  let kept = 0
  let search = 0
  const next: NextCandidates = { plain: -2, encoded: -2 }
  // A scan back stops where the previous candidate ended, so no character is read back over
  // twice, even in `%40%40%40…`. A local part never holds a real `@`, but `%40` is three local
  // characters: after an encoded candidate, a scan that reaches it jumps to where that
  // candidate's own local part began.
  let floor = 0
  let resume = 0
  for (;;) {
    const found = nextCandidate(text, search, next)
    if (found === null) break
    const { at, width } = found
    search = at + width
    const start = localStart(text, at, Math.max(kept, floor), floor, Math.max(kept, resume))
    floor = at + width
    resume = width === 3 ? start : floor
    const matchEnd = start === at ? -1 : addressEnd(text, at, width)
    if (matchEnd === -1) continue
    out += text.slice(kept, start) + REDACTED
    kept = matchEnd
    search = matchEnd
  }
  return out + text.slice(kept)
}

const isBase64UrlChar = (c: string | undefined): boolean =>
  isAlpha(c) || isDigit(c) || c === '_' || c === '-'

/** Where the run of base64url characters starting at `from` ends. */
function runEnd(text: string, from: number): number {
  let end = from
  while (end < text.length && isBase64UrlChar(text[end])) end += 1
  return end
}

/**
 * `text` with every JWT redacted: `eyJ…` at a word's start, then two dots, the
 * first two parts four or more long (what `\beyJ[\w-]{4,}\.[\w-]{4,}\.[\w-]*`
 * matches). Scanned once instead of by that pattern, which backtracks
 * quadratically on `eyJ-eyJ-eyJ-…`.
 */
function redactJwts(text: string): string {
  let out = ''
  let kept = 0
  let search = 0
  for (;;) {
    const start = text.indexOf('eyJ', search)
    if (start === -1) break
    search = start + 3
    const before = text[start - 1]
    if (start > 0 && (isAlpha(before) || isDigit(before) || before === '_')) continue
    const header = runEnd(text, start + 3)
    // A later `eyJ` inside this run ends where it does, so it fails or succeeds alike.
    search = Math.max(search, header)
    if (header - (start + 3) < 4 || text[header] !== '.') continue
    const payload = runEnd(text, header + 1)
    if (payload - (header + 1) < 4 || text[payload] !== '.') continue
    const end = runEnd(text, payload + 1)
    out += text.slice(kept, start) + REDACTED
    kept = end
    search = end
  }
  return out + text.slice(kept)
}

/** `text` percent-decoded twice at most (`%2540` → `@`); as it is where the encoding breaks. */
function decodedFully(text: string): string {
  const once = decoded_(text)
  return once.includes('%') ? decoded_(once) : once
}

/** The characters that end a piece of a URL or a path. */
const PIECE_END = /[\s"'<>`/?&=#;,()[\]{}]/

/**
 * `text` with every piece of a URL or path (between `/`, `?`, `&`, `=`, `#`,
 * `;`, spaces, quotes) that is percent-encoded and decodes to an email address
 * or a phone number replaced by REDACTED: `/users/%2B447700900123`,
 * `?phone=%2B44…`, `alice%2540example.com`, wherever they are written.
 */
function redactEncodedPersonal(text: string): string {
  if (!text.includes('%')) return text
  let out = ''
  let kept = 0
  let start = 0
  for (let index = 0; index <= text.length; index += 1) {
    if (index < text.length && !PIECE_END.test(text[index] as string)) continue
    const piece = text.slice(start, index)
    if (piece.includes('%')) {
      // Form encoding writes a space as `+` (`%2B44+7700+900123`): read it both ways.
      const plain = decodedFully(piece)
      const spaced = decodedFully(piece.replace(/\+/g, ' '))
      if (
        (plain !== piece && redactPersonal(plain) !== plain) ||
        (spaced !== piece && redactPersonal(spaced) !== spaced)
      ) {
        out += text.slice(kept, start) + REDACTED
        kept = index
      }
    }
    start = index + 1
  }
  return out + text.slice(kept)
}

/** `text` with every email address and international phone number redacted. */
function redactPersonal(text: string): string {
  return redactEmails(text).replace(PHONE, REDACTED).replace(ENCODED_PHONE, REDACTED)
}

/**
 * Whether `token`, after a scheme written in other than its usual case
 * (`bearer`, `BASIC`), looks like a credential rather than a word: it has a
 * digit, a symbol or a capital after its first letter, or is long.
 * `Authorization: bearer abc123` is redacted; `basic validation failed` is not.
 */
function isCredentialLike(token: string): boolean {
  return token.length >= 24 || /[\d._~+/=-]/.test(token) || /[A-Z]/.test(token.slice(1))
}

const isNameChar = (c: string | undefined): boolean =>
  isAlpha(c) || isDigit(c) || c === '_' || c === '-' || c === '.'
const isQuote = (c: string | undefined): boolean => c === '"' || c === "'"
const isBlank = (c: string | undefined): boolean => c === ' ' || c === '\t'
/** Where an unquoted value ends. */
const VALUE_END = new Set([' ', '\t', '\n', '\r', '&', '"', "'", '<', '>', ',', ';', '}', ']', ')'])

/** The name written just before `index` (an `=` or `:`), skipping spaces and one quote. */
function nameBefore(
  text: string,
  index: number,
  floor: number,
): { readonly name: string; readonly quoted: boolean } {
  let end = index
  while (end > floor && isBlank(text[end - 1])) end -= 1
  const quoted = end > floor && isQuote(text[end - 1])
  if (quoted) end -= 1
  // An escaped quote, as JSON inside a string writes it: `{\"access_token\":…}`.
  if (quoted && end > floor && text[end - 1] === '\\') end -= 1
  let start = end
  while (start > floor && isNameChar(text[start - 1])) start -= 1
  return { name: text.slice(start, end), quoted }
}

/** Where a value that runs to the end of its line ends: at a line break or a quote. */
const LINE_END = new Set(['\n', '\r', '"', "'"])

/**
 * How far the value after a secret's name runs, when it is not quoted or an
 * array: one token after `=` (`password=abc&next=…`); the scheme and credential
 * of an `Authorization` header; and to the end of the line after a bare `:`,
 * where the rest of the line is the value (`Cookie: a=1; b=2`,
 * `password: correct horse battery staple`).
 */
type ValueReach = 'token' | 'header' | 'line'

/** Where the token starting at `from` ends: at a space or any other VALUE_END. */
function tokenEnd(text: string, from: number): number {
  let end = from
  while (end < text.length && !VALUE_END.has(text[end] as string)) end += 1
  return end
}

/**
 * Where the value after a separator at `index` starts and ends, or null when
 * there is none: a quoted string (quotes escaped as `\"` too), an array up to
 * its `]`, an `Authorization` header's scheme and credential, or one token.
 */
function valueAfter(
  text: string,
  index: number,
  reach: ValueReach,
): { readonly start: number; readonly end: number } | null {
  let start = index + 1
  while (start < text.length && isBlank(text[start])) start += 1
  const escaped = text[start] === '\\' && isQuote(text[start + 1])
  if (escaped) start += 1
  const quote = isQuote(text[start]) ? text[start] : undefined
  if (quote !== undefined) start += 1
  let end: number
  if (quote !== undefined) end = quotedEnd(text, start, quote, escaped)
  else if (text[start] === '[') end = arrayEnd(text, start)
  else end = plainEnd(text, start, reach)
  return end === start ? null : { start, end }
}

/** Where a value inside `quote`s ends (before `\\` + quote when `escaped`), or at the line's end. */
function quotedEnd(text: string, start: number, quote: string, escaped: boolean): number {
  let end = start
  while (end < text.length && text[end] !== '\n') {
    if (text[end] === quote && (!escaped || text[end - 1] === '\\')) break
    end += 1
  }
  return escaped && text[end - 1] === '\\' ? end - 1 : end
}

/** Where an array value ends: after its `]`, or at the line's end. */
function arrayEnd(text: string, start: number): number {
  let end = start
  while (end < text.length && text[end] !== ']' && text[end] !== '\n') end += 1
  return text[end] === ']' ? end + 1 : end
}

/** Where an unquoted value ends: as far as `reach` says. */
function plainEnd(text: string, start: number, reach: ValueReach): number {
  if (reach === 'line') {
    let end = start
    while (end < text.length && !LINE_END.has(text[end] as string)) end += 1
    // Trailing spaces stay outside the value.
    while (end > start && isBlank(text[end - 1])) end -= 1
    return end
  }
  const end = tokenEnd(text, start)
  // `Token abc123`, `Digest …`: a scheme word, then the credential.
  if (reach !== 'header' || !/^[A-Za-z]+$/.test(text.slice(start, end)) || text[end] !== ' ') return end
  const credential = tokenEnd(text, end + 1)
  return credential > end + 1 ? credential : end
}

/**
 * `text` with the value of every secret written as `name=value`,
 * `"name": "value"` or `name: value` redacted, outside URLs too
 * (`/callback?code=…`, `{"access_token":"…"}`, `password=…`,
 * `Authorization: Token …`). Scans out from each `=` and `:`, so a long
 * hostile message cannot make it slow.
 */
/** How far the value after the secret name `lower` and its `separator` runs. */
function reachOf(lower: string, separator: string): ValueReach {
  if (lower.endsWith('authorization')) return 'header'
  return separator === ':' ? 'line' : 'token'
}

function redactAssignments(text: string): string {
  let out = ''
  let kept = 0
  for (let index = 0; index < text.length; index += 1) {
    const separator = text[index]
    if (separator !== '=' && separator !== ':') continue
    const { name } = nameBefore(text, index, kept)
    if (name === '' || !isSecretParameter(name)) continue
    const lower = name.toLowerCase()
    if (separator === ':' && EVERYDAY_SECRET_NAMES.has(lower)) continue
    const value = valueAfter(text, index, reachOf(lower, separator))
    if (value === null) continue
    const written = text.slice(value.start, value.end)
    // Already redacted, by the URL or credential passes before this one (`Bearer redacted`).
    const settled = written.toLowerCase()
    if (settled === REDACTED || settled === `bearer ${REDACTED}` || settled === `basic ${REDACTED}`) {
      index = value.end - 1
      continue
    }
    out += text.slice(kept, value.start) + REDACTED
    kept = value.end
    index = value.end - 1
  }
  return out + text.slice(kept)
}

/**
 * `text` with every absolute URL scrubbed (`scrubUrl`), and every bearer or
 * basic credential, JWT, secret written as `name=value` or `"name": "value"`,
 * email address and international phone number redacted. Package scopes
 * (`@scope/name`), versions and plain numbers are kept.
 */
export function scrubText(text: string): string {
  const withoutCredentials = text
    .replace(ABSOLUTE_URL, (url) => scrubUrl(url))
    .replace(BEARER, (match, scheme: string, token: string) =>
      scheme === 'Bearer' || scheme === 'Basic' || isCredentialLike(token)
        ? `${scheme} ${REDACTED}`
        : match,
    )
  return redactPersonal(redactEncodedPersonal(redactAssignments(redactJwts(withoutCredentials))))
}
