import { REDACTED, scrubText } from '@refraction-ui/shared'
import { matches } from './global-capture.js'
import { stackFrames } from './stack-frames.js'
import type { LogContext, LogLevel, StackFrame, TelemetryPolicy } from './types.js'

/** The longest value or message a record carries, unless the policy says otherwise. */
export const MAX_VALUE_LENGTH = 300

/**
 * The most text a value is scrubbed from: what lies past it could never reach
 * a record cut to MAX_VALUE_LENGTH, and a huge message would only cost time.
 */
export const MAX_SCRUBBED_LENGTH = 16_384

/** How far back from a cut the word it split is looked for: longer than any address or token. */
const SPLIT_WORD_LENGTH = 256

/** The message a log record is sent under when the policy refused its name. */
export const REFUSED_NAME = 'log_name_refused'

/** The field that lists the keys the policy refused, so the app sees its mistake. */
export const REFUSED_KEYS_FIELD = 'refused_keys'

/**
 * Where an exception was caught (`render`, `window_error`, …): the logger's own
 * field on an exception, kept even by a policy that refuses it on other records.
 */
export const EXCEPTION_SOURCE = 'source'

/** A policy with every default filled in. */
export interface ResolvedPolicy {
  readonly checkName: (name: string) => boolean
  readonly refusedAs: (key: string) => string | undefined
  readonly ignore: (error: unknown) => boolean
  readonly ignoreMessages: readonly RegExp[]
  readonly describeError: NonNullable<TelemetryPolicy['describeError']>
  /** Scrubs `text` and cuts it to the longest a record carries. */
  readonly clean: (text: string) => string
  /** Scrubs `text` without cutting it: for keys, where two long keys must stay distinct. */
  readonly scrub: (text: string) => string
}

/** `policy` with its defaults: every name and key allowed, nothing ignored, the shared scrubber. */
export function resolvePolicy(policy: TelemetryPolicy = {}): ResolvedPolicy {
  const scrubAll = policy.scrub ?? scrubText
  const max = policy.maxValueLength ?? MAX_VALUE_LENGTH
  const limit = Math.max(max, MAX_SCRUBBED_LENGTH)
  /**
   * `value` as text (a caller in plain JavaScript may pass anything), scrubbed.
   * Past `limit` only the first `limit` characters are scrubbed, and the last
   * word of what comes back is redacted too: the cut may have split it (an
   * address without its domain, a phone number too short to know), and a big
   * redaction before it can pull it into what a record keeps.
   */
  const scrub = (value: string): string => {
    const text = typeof value === 'string' ? value : (textOf(value) ?? '')
    if (text.length <= limit) return scrubAll(text)
    const scrubbed = scrubAll(text.slice(0, limit))
    // The split word goes, looked for no further back than any address, number or token runs, so
    // a long text with no spaces (compact JSON) keeps all but its tail.
    const floor = Math.max(0, scrubbed.length - SPLIT_WORD_LENGTH)
    let cut = scrubbed.length
    while (cut > floor && !/\s/.test(scrubbed[cut - 1] as string)) cut -= 1
    return `${scrubbed.slice(0, cut)}${REDACTED}`
  }
  return {
    checkName: policy.checkName ?? (() => true),
    refusedAs: policy.refusedAs ?? (() => undefined),
    ignore: policy.ignore ?? (() => false),
    ignoreMessages: policy.ignoreMessages ?? [],
    describeError: policy.describeError ?? (() => undefined),
    clean: (text) => scrub(text).slice(0, max),
    scrub,
  }
}

/**
 * `value` as text, or undefined for `null`/`undefined`, which are left out, and
 * for a value that cannot be turned into text (its `toString` throws).
 */
function textOf(value: unknown): string | undefined {
  if (value === null || value === undefined) return undefined
  if (typeof value === 'string') return value
  try {
    return String(value)
  } catch {
    return undefined
  }
}

/** `read()`, or undefined when reading throws (a hostile or broken getter). */
function safely<T>(read: () => T): T | undefined {
  try {
    return read()
  } catch {
    return undefined
  }
}

/**
 * `attributes` as the policy lets them leave: each value as text, scrubbed and
 * cut short, every refused key left out and listed (sorted) in
 * `REFUSED_KEYS_FIELD`, which comes last.
 */
export function allowedAttributes(
  attributes: LogContext,
  policy: ResolvedPolicy,
): Record<string, string> {
  const kept: Record<string, string> = {}
  const refused = new Set<string>()
  for (const [key, value] of Object.entries(attributes)) {
    // Only the policy lists refused keys: a caller's own list, or a key that scrubs to its name, is
    // dropped, so the list can be neither forged nor hidden.
    if (key === REFUSED_KEYS_FIELD || policy.scrub(key) === REFUSED_KEYS_FIELD) continue
    const listedAs = policy.refusedAs(key)
    if (listedAs !== undefined) {
      refused.add(listedAs)
      continue
    }
    const text = textOf(value)
    if (text !== undefined) kept[policy.scrub(key)] = policy.clean(text)
  }
  if (refused.size > 0) kept[REFUSED_KEYS_FIELD] = policy.clean([...refused].sort().join(','))
  return kept
}

/**
 * `context` with each key scrubbed and each value as text, scrubbed and cut
 * short; no key is refused. For the app's own base context and what
 * describeError adds.
 */
export function cleanedContext(context: LogContext, policy: ResolvedPolicy): Record<string, string> {
  const kept: Record<string, string> = {}
  for (const [key, value] of Object.entries(context)) {
    const text = textOf(value)
    if (text !== undefined) kept[policy.scrub(key)] = policy.clean(text)
  }
  return kept
}

/** The name an exception gives `error`'s kind; never throws, whatever `error` is. */
export function exceptionTypeOf(error: unknown): string {
  if (error instanceof Error) {
    const name = safely(() => textOf(error.name))
    return name === undefined || name === '' ? 'Error' : name
  }
  return typeof error === 'string' ? 'string' : 'unknown'
}

/**
 * What `error` says failed: its message as text, the string itself, or
 * nothing. Never throws: a message that is not text is turned into text, and
 * one that cannot be read or turned into text is nothing.
 */
export function messageOf(error: unknown): string {
  if (error instanceof Error) return safely(() => textOf(error.message)) ?? ''
  return typeof error === 'string' ? error : ''
}

/**
 * `error`'s stack without its first lines when they repeat the error's own
 * message, as Chromium's do (`TypeError: message\n    at …`): a message line
 * that looks like a frame (`at Bearer sk_live…:1:2`) is not a frame.
 */
function stackOf(error: Error): string | undefined {
  const stack = safely(() => error.stack)
  if (typeof stack !== 'string') return undefined
  const message = messageOf(error)
  if (message === '') return stack
  // Chromium's header repeats the message after the type the error had when it was made
  // (`Error: …` for a subclass that sets its name later). Firefox and Safari write no header, so
  // the message is stripped only where a header puts it: at the start, or after the first `: `.
  if (stack.startsWith(message)) return stack.slice(message.length)
  const colon = stack.indexOf(': ')
  const firstLine = stack.indexOf('\n')
  if (colon !== -1 && (firstLine === -1 || colon < firstLine) && stack.startsWith(message, colon + 2)) {
    return stack.slice(colon + 2 + message.length)
  }
  return stack
}

/** Whether the policy says `error` is never reported. */
export function isIgnored(error: unknown, policy: ResolvedPolicy): boolean {
  if (policy.ignore(error)) return true
  const message = messageOf(error)
  return policy.ignoreMessages.some((pattern) => matches(pattern, message))
}

/** An exception's parts as the policy lets them leave. */
export interface ExceptionParts {
  readonly type: string
  readonly value: string
  readonly frames: readonly StackFrame[]
  /** What `describeError` added, cleaned; it goes after the caller's context. */
  readonly described: Readonly<Record<string, string>>
}

/** `error`'s type, value (scrubbed, cut short), frames and described context. */
export function exceptionParts(error: unknown, policy: ResolvedPolicy): ExceptionParts {
  const description = policy.describeError(error)
  return {
    type: policy.clean(description?.type ?? exceptionTypeOf(error)),
    value: policy.clean(description?.value ?? messageOf(error)),
    // The stack is read past the message it repeats. A frame's address (scrubbed by stackFrames)
    // and its function name are cleaned by the policy too, as any other text a record carries.
    frames: (error instanceof Error ? stackFrames(stackOf(error)) : []).map((frame) => ({
      ...frame,
      filename: policy.clean(frame.filename),
      function: policy.clean(frame.function),
    })),
    described: cleanedContext(description?.context ?? {}, policy),
  }
}

/** What makes two exceptions the same failure: type, value, source and the top frame. */
export function exceptionKey(parts: ExceptionParts, source: string | undefined): string {
  const top = parts.frames[0]
  return [parts.type, parts.value, source ?? '', top?.filename ?? '', top?.lineno ?? ''].join('|')
}

/** The details that say which trace a line is about: they differ on every copy of the same line. */
const TRACE_ID_KEYS: ReadonlySet<string> = new Set(['trace_id', 'work_trace_id'])

/** What makes two log lines the same: level, name, and details in any order without their trace ids. */
export function logKey(level: LogLevel, name: string, details: Readonly<Record<string, string>>): string {
  const told = Object.entries(details)
    .filter(([key]) => !TRACE_ID_KEYS.has(key))
    .sort(([a], [b]) => (a < b ? -1 : 1))
  return `log|${level}|${name}|${JSON.stringify(told)}`
}
