import { describe, expect, it } from 'vitest'
import { formatBytes } from '../src/index.js'

describe('formatBytes', () => {
  it.each([
    [0, '0 B'],
    [512, '512 B'],
    [1024, '1 KB'],
    [1536, '1.5 KB'],
    [2.4 * 1024 ** 2, '2.4 MB'],
    [3 * 1024 ** 3, '3 GB'],
  ])('writes %d as %s', (bytes, text) => expect(formatBytes(bytes)).toBe(text))

  it('goes to the next unit where rounding would show 1024', () => {
    expect(formatBytes(1024 ** 2 - 1)).toBe('1 MB')
  })

  it('says nothing of a size that is not known', () => {
    for (const bytes of [undefined, -1, Number.NaN, Number.POSITIVE_INFINITY]) expect(formatBytes(bytes)).toBe('')
  })
})
