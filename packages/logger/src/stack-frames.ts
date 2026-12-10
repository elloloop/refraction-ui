import { scrubUrl } from '@refraction-ui/shared'
import type { StackFrame } from './types.js'

/** The most frames an exception carries: the top of the stack is where the failure is. */
export const MAX_FRAMES = 30

/** The end of a frame's location: `:line:column`. */
const LINE_AND_COLUMN = /:(\d+):(\d+)$/

/** The parts of one frame: who ran (empty when anonymous) and where. */
interface FrameParts {
  readonly name: string
  readonly location: string
}

/**
 * Chromium's frame, `at name (file:line:col)` or `at file:line:col`; Firefox's
 * and Safari's, `name@file:line:col` with the name empty for anonymous code.
 * Read by position, not by one pattern, so a long hostile line cannot make the
 * reading slow.
 */
function partsOf(line: string): FrameParts | null {
  const text = line.trim()
  if (text.startsWith('at ')) {
    const rest = text.slice(3)
    const open = rest.lastIndexOf(' (')
    if (open === -1 || !rest.endsWith(')')) return { name: '', location: rest }
    return { name: rest.slice(0, open), location: rest.slice(open + 2, -1) }
  }
  const at = text.indexOf('@')
  if (at === -1) return null
  return { name: text.slice(0, at), location: text.slice(at + 1) }
}

/**
 * The frames of `stack` (an `Error`'s `stack` text), top first, as many as
 * MAX_FRAMES; empty when it names none this can read. A frame's file has any
 * secret in its address redacted, as any URL in a report is.
 */
export function stackFrames(stack: string | undefined): StackFrame[] {
  if (stack === undefined) return []
  const frames: StackFrame[] = []
  for (const line of stack.split('\n')) {
    const parts = partsOf(line)
    const position = parts === null ? null : LINE_AND_COLUMN.exec(parts.location)
    if (parts === null || position === null) continue
    frames.push({
      filename: scrubUrl(parts.location.slice(0, position.index)),
      function: parts.name === '' ? '?' : parts.name,
      lineno: Number(position[1]),
      colno: Number(position[2]),
    })
    if (frames.length === MAX_FRAMES) break
  }
  return frames
}
