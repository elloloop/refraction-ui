import { scrubText } from '@refraction-ui/shared'
import { matches } from './global-capture.js'
import { stackFrames } from './stack-frames.js'
import type { LogContext, StackFrame, TelemetryPolicy } from './types.js'

/** The longest value or message a record carries, unless the policy says otherwise. */
export const MAX_VALUE_LENGTH = 300

/** The message a log record is sent under when the policy refused its name. */
export const REFUSED_NAME = 'log_name_refused'

/** The field that lists the keys the policy refused, so the app sees its mistake. */
export const REFUSED_KEYS_FIELD = 'refused_keys'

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
  const scrub = policy.scrub ?? scrubText
  const max = policy.maxValueLength ?? MAX_VALUE_LENGTH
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

/** `value` as text, or undefined for `null`/`undefined`, which are left out. */
function textOf(value: unknown): string | undefined {
  if (value === null || value === undefined) return undefined
  return typeof value === 'string' ? value : String(value)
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
    const listedAs = policy.refusedAs(key)
    if (listedAs !== undefined) {
      refused.add(listedAs)
      continue
    }
    const text = textOf(value)
    if (text !== undefined) kept[key] = policy.clean(text)
  }
  if (refused.size > 0) kept[REFUSED_KEYS_FIELD] = policy.clean([...refused].sort().join(','))
  return kept
}

/** `context` with each value as text, scrubbed and cut short; no key is refused. */
export function cleanedContext(context: LogContext, policy: ResolvedPolicy): Record<string, string> {
  const kept: Record<string, string> = {}
  for (const [key, value] of Object.entries(context)) {
    const text = textOf(value)
    if (text !== undefined) kept[key] = policy.clean(text)
  }
  return kept
}

/** The name an exception gives `error`'s kind. */
export function exceptionTypeOf(error: unknown): string {
  if (error instanceof Error) return error.name === '' ? 'Error' : error.name
  return typeof error === 'string' ? 'string' : 'unknown'
}

/** What `error` says failed: its message, the string itself, or nothing. */
export function messageOf(error: unknown): string {
  if (error instanceof Error) return error.message
  return typeof error === 'string' ? error : ''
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
    // A frame's address is scrubbed by stackFrames; its function name is cleaned here, since a
    // message line that looks like a frame would otherwise carry its text as a function.
    frames: (error instanceof Error ? stackFrames(error.stack) : []).map((frame) => ({
      ...frame,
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
