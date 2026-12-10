import { describe, it, expect } from 'vitest'
import { MAX_FRAMES, stackFrames } from '../src/stack-frames.js'

const CHUNK = 'https://app.example.test/_next/static/chunks/app-3f2a.js'

describe('stackFrames', () => {
  it('reads Chromium frames, named and anonymous, with secrets in the file address redacted', () => {
    const stack = [
      'TypeError: Cannot read properties of undefined',
      `    at renderRow (${CHUNK}?v=1&token=abc:10:20)`,
      `    at async loadPage (${CHUNK}:30:5)`,
      `    at ${CHUNK}:40:7`,
    ].join('\n')
    expect(stackFrames(stack)).toEqual([
      { filename: `${CHUNK}?v=1&token=redacted`, function: 'renderRow', lineno: 10, colno: 20 },
      { filename: CHUNK, function: 'async loadPage', lineno: 30, colno: 5 },
      { filename: CHUNK, function: '?', lineno: 40, colno: 7 },
    ])
  })

  it('reads Firefox’s and Safari’s frames', () => {
    const stack = [`renderRow@${CHUNK}:10:20`, `@${CHUNK}:40:7`].join('\n')
    expect(stackFrames(stack)).toEqual([
      { filename: CHUNK, function: 'renderRow', lineno: 10, colno: 20 },
      { filename: CHUNK, function: '?', lineno: 40, colno: 7 },
    ])
  })

  it('keeps the top of a deep stack, and skips what it cannot read', () => {
    const deep = Array.from(
      { length: MAX_FRAMES + 5 },
      (_, i) => `    at f${i} (${CHUNK}:${i + 1}:1)`,
    )
    const frames = stackFrames(['Error: deep', 'not a frame', ...deep].join('\n'))
    expect(frames).toHaveLength(MAX_FRAMES)
    expect(frames[0]?.function).toBe('f0')
  })

  it('has none for an error with no stack', () => {
    expect(stackFrames(undefined)).toEqual([])
  })
})
