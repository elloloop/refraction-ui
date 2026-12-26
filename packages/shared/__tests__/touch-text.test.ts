import { describe, expect, it } from 'vitest'
import { touchTextClass } from '../src/touch-text.js'

describe('touchTextClass', () => {
  it('is only for a touch screen, of any width', () => {
    expect(touchTextClass).toMatch(/^\[@media\(pointer:coarse\)\]:text-\[length:/)
  })

  it('has a least size that a brand can set, and keeps a larger size', () => {
    expect(touchTextClass).toContain('max(var(--input-touch-font-size,16px),var(--typed-text-size,1em))')
  })

  it('is one class, so Tailwind finds it whole', () => {
    expect(touchTextClass).not.toMatch(/\s/)
  })
})
