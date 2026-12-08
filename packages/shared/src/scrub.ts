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

/** The base a relative URL carried inside a parameter is resolved against, then cut off again. */
const NESTED_BASE = 'http://nested.invalid'
/** A parameter value that looks like a URL with parameters of its own. */
const NESTED_URL = /[?#][^=]*=/

function scrubNested(value: string): string {
  if (!NESTED_URL.test(value)) return value
  const scrubbed = scrubUrl(value, NESTED_BASE)
  return scrubbed.startsWith(`${NESTED_BASE}/`) && !value.startsWith(NESTED_BASE)
    ? scrubbed.slice(NESTED_BASE.length)
    : scrubbed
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
    const { text, changed } = scrubParameters(url.hash.slice(1))
    if (changed) url.hash = text
  }
  return url.toString()
}

const ABSOLUTE_URL = /(?:https?|wss?):\/\/[^\s"'<>`]+/gi
const BEARER = /\b(Bearer|Basic)\s+[A-Za-z0-9._~+/=-]+/g
const JWT = /\beyJ[A-Za-z0-9_-]{4,}\.[A-Za-z0-9_-]{4,}\.[A-Za-z0-9_-]*/g
const EMAIL = /[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}/g
const PHONE = /\+\d[\d\s().-]{6,}\d/g

/**
 * `text` with every absolute URL scrubbed (`scrubUrl`), and every bearer or
 * basic credential, JWT, email address and international phone number
 * redacted. Package scopes (`@scope/name`), versions and plain numbers are
 * kept.
 */
export function scrubText(text: string): string {
  return text
    .replace(ABSOLUTE_URL, (url) => scrubUrl(url))
    .replace(BEARER, (_match, scheme: string) => `${scheme} ${REDACTED}`)
    .replace(JWT, REDACTED)
    .replace(EMAIL, REDACTED)
    .replace(PHONE, REDACTED)
}
