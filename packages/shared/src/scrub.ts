/**
 * scrub — removes secrets and personal data from text before it leaves the
 * browser in a telemetry report.
 *
 * `scrubUrl` drops a URL's user info and redacts the values of query and
 * fragment parameters whose names carry secrets (`token`, `code`, `state`,
 * `signature`, …), including inside a URL carried in another parameter
 * (`return_to=/page?token=…`). `scrubText` finds absolute URLs, bearer and
 * basic credentials, JWTs, email addresses and international phone numbers
 * inside free text and redacts them.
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
])

/** A parameter whose name contains one of these is secret too (`X-Amz-Signature`). */
const SECRET_FRAGMENTS = ['token', 'secret', 'password', 'signature', 'credential']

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
  return start !== -1 && value.indexOf('=', start) !== -1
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
function scrubNested(value: string): string {
  if (isAbsoluteUrl(value)) {
    // An absolute URL is scrubbed when it carries parameters or user info; one with neither is
    // left exactly as it was written.
    return carriesParameters(value) || hasUserInfo(value) ? scrubUrl(value) : value
  }
  if (!carriesParameters(value)) return value
  const scrubbed = scrubUrl(value, NESTED_ORIGIN)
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

function scrubParameters(text: string): { readonly text: string; readonly changed: boolean } {
  const parameters = new URLSearchParams(text)
  let changed = false
  const kept = new URLSearchParams()
  for (const [name, value] of parameters) {
    const scrubbed = isSecretParameter(name) ? REDACTED : scrubNested(value)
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
  if (url.search) {
    const { text, changed } = scrubParameters(url.search.slice(1))
    if (changed) url.search = text
  }
  if (url.hash.includes('=')) {
    const fragment = url.hash.slice(1)
    // A hash router's route (`#/callback?code=…`) keeps its path; only what follows its `?` is
    // parameters. A fragment with no `?` (`#access_token=…`) is parameters throughout.
    const query = fragment.indexOf('?')
    const route = query === -1 ? '' : fragment.slice(0, query + 1)
    const { text, changed } = scrubParameters(query === -1 ? fragment : fragment.slice(query + 1))
    if (changed) url.hash = `${route}${text}`
  }
  return url.toString()
}

const ABSOLUTE_URL = /(?:https?|wss?):\/\/[^\s"'<>`]+/gi
const BEARER = /\b(Bearer|Basic)\s+[A-Za-z0-9._~+/=-]+/gi
const JWT = /\beyJ[A-Za-z0-9_-]{4,}\.[A-Za-z0-9_-]{4,}\.[A-Za-z0-9_-]*/g
const PHONE = /\+\d[\d\s().-]{6,}\d/g

const isAlpha = (c: string | undefined): boolean =>
  c !== undefined && ((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z'))
const isDigit = (c: string | undefined): boolean => c !== undefined && c >= '0' && c <= '9'
const isDomainChar = (c: string | undefined): boolean =>
  isAlpha(c) || isDigit(c) || c === '.' || c === '-'
const isLocalChar = (c: string | undefined): boolean =>
  isDomainChar(c) || c === '_' || c === '%' || c === '+'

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
  for (;;) {
    const at = text.indexOf('@', search)
    if (at === -1) break
    search = at + 1
    let start = at
    while (start > kept && isLocalChar(text[start - 1])) start -= 1
    if (start === at) continue
    let end = at + 1
    while (end < text.length && isDomainChar(text[end])) end += 1
    let matchEnd = -1
    for (let dot = end - 3; dot > at + 1; dot -= 1) {
      if (text[dot] === '.' && isAlpha(text[dot + 1]) && isAlpha(text[dot + 2])) {
        matchEnd = dot + 3
        while (matchEnd < end && isAlpha(text[matchEnd])) matchEnd += 1
        break
      }
    }
    if (matchEnd === -1) continue
    out += text.slice(kept, start) + REDACTED
    kept = matchEnd
    search = matchEnd
  }
  return out + text.slice(kept)
}

/**
 * `text` with every absolute URL scrubbed (`scrubUrl`), and every bearer or
 * basic credential, JWT, email address and international phone number
 * redacted. Package scopes (`@scope/name`), versions and plain numbers are
 * kept.
 */
export function scrubText(text: string): string {
  const withoutCredentials = text
    .replace(ABSOLUTE_URL, (url) => scrubUrl(url))
    .replace(BEARER, (_match, scheme: string) => `${scheme} ${REDACTED}`)
    .replace(JWT, REDACTED)
  return redactEmails(withoutCredentials).replace(PHONE, REDACTED)
}
