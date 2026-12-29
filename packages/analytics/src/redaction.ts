import type { AnalyticsProperties } from './types.js'

/**
 * PII redaction.
 *
 * A built-in deny-list of well-known PII key names (email/phone/name and
 * common variants) plus any caller-supplied `redactKeys`. Matching is
 * case-insensitive and substring-based so `userEmail`, `email_address`,
 * `phoneNumber`, `fullName`, etc. are all caught. Redaction recurses into
 * nested objects and arrays so PII cannot hide one level down.
 *
 * The same walk makes a bag safe to send as JSON (see {@link jsonSafe}).
 */

/**
 * Built-in PII deny-list (substring, case-insensitive, separator-insensitive).
 * These match anywhere in a key, so `userEmail`, `email_address`,
 * `phoneNumber`, `firstName`, etc. are all caught.
 */
export const PII_DENY_LIST: readonly string[] = [
  'email',
  'phone',
  'mobile',
  'firstname',
  'lastname',
  'fullname',
  'givenname',
  'surname',
  'password',
  'passwd',
  'ssn',
  'creditcard',
  'cardnumber',
  'cvv',
  'dob',
  'dateofbirth',
  'address',
]

/**
 * Keys that are PII only as an *exact* (normalised) match. `name` belongs
 * here so genuine name fields redact while `username`, `eventName`,
 * `fileName`, `firstName`-style compounds (handled by the deny-list) do not
 * over-redact every key that merely contains "name".
 */
export const PII_EXACT_KEYS: readonly string[] = ['name']

/** Replacement token written in place of a redacted value. */
export const REDACTED = '[REDACTED]'

function normalize(key: string): string {
  return key.toLowerCase().replace(/[_\-\s]/g, '')
}

/**
 * A copy of `value` that JSON carries as meant: `toJSON()` is honoured (so a
 * date stays ISO-8601 text), a `Map` becomes an object and a `Set` an array, a
 * `BigInt` becomes text, and a cycle becomes null instead of losing the batch.
 * `open` holds the objects being walked.
 */
function walk(
  value: unknown,
  hidden: (key: string) => boolean,
  open: Set<object>,
): unknown {
  if (typeof value === 'bigint') return String(value)
  if (!value || typeof value !== 'object') return value
  if (open.has(value)) return null
  open.add(value)
  const { toJSON } = value as { toJSON?: unknown }
  let out: unknown
  if (typeof toJSON === 'function') {
    out = walk(toJSON.call(value), hidden, open)
  } else if (Array.isArray(value) || value instanceof Set) {
    out = Array.from(value as Iterable<unknown>, (v) => walk(v, hidden, open))
  } else {
    out = Object.fromEntries(
      (value instanceof Map
        ? Array.from(value)
        : Object.entries(value)
      ).map(([k, v]) => [
        k,
        hidden(String(k)) ? REDACTED : walk(v, hidden, open),
      ]),
    )
  }
  open.delete(value)
  return out
}

/** Make a bag safe to send as JSON, hiding nothing. */
export function jsonSafe<T extends object>(values: T): T {
  return walk(values, () => false, new Set()) as T
}

/**
 * Build a key matcher from the deny-list + extra keys. `extra` entries match
 * exactly (case-insensitive, normalised); deny-list entries match as
 * substrings.
 */
export function createRedactor(extraKeys: string[] = []) {
  const exact = new Set([
    ...extraKeys.map(normalize),
    ...PII_EXACT_KEYS.map(normalize),
  ])
  const deny = PII_DENY_LIST.map(normalize)

  const shouldRedact = (key: string): boolean => {
    const n = normalize(key)
    if (exact.has(n)) return true
    return deny.some((d) => n.includes(d))
  }

  return {
    shouldRedact,
    /**
     * Redact a properties/traits bag (returns a new object that is safe to
     * send as JSON).
     */
    redact(props?: AnalyticsProperties): AnalyticsProperties | undefined {
      if (!props) return props
      return walk(props, shouldRedact, new Set()) as AnalyticsProperties
    },
  }
}

export type Redactor = ReturnType<typeof createRedactor>
