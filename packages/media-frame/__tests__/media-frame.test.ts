import { describe, it, expect } from 'vitest'
import {
  createMediaFrame,
  parseMediaRatio,
  mediaFrameVariants,
  mediaFrameLabelVariants,
  mediaFrameTokens,
  MEDIA_FRAME_FALLBACK_RATIO,
} from '../src/index.js'

describe('parseMediaRatio', () => {
  it('reads numbers, w:h and w/h', () => {
    expect(parseMediaRatio(1.5)).toBe(1.5)
    expect(parseMediaRatio('9:16')).toBeCloseTo(0.5625)
    expect(parseMediaRatio('4 / 3')).toBeCloseTo(4 / 3)
    expect(parseMediaRatio('2.39:1')).toBeCloseTo(2.39)
    expect(parseMediaRatio('.5:1')).toBeCloseTo(0.5)
    expect(parseMediaRatio('3.:2')).toBeCloseTo(1.5)
    expect(parseMediaRatio(' 4 : 3 ')).toBeCloseTo(4 / 3)
  })

  it('rejects unusable ratios', () => {
    expect(parseMediaRatio(0)).toBeNull()
    expect(parseMediaRatio(-1)).toBeNull()
    expect(parseMediaRatio(Number.NaN)).toBeNull()
    expect(parseMediaRatio(Number.POSITIVE_INFINITY)).toBeNull()
    expect(parseMediaRatio('wide')).toBeNull()
    expect(parseMediaRatio('')).toBeNull()
    expect(parseMediaRatio('16')).toBeNull()
    expect(parseMediaRatio('0:9')).toBeNull()
    expect(parseMediaRatio('16:0')).toBeNull()
    expect(parseMediaRatio('.:1')).toBeNull()
    expect(parseMediaRatio('1.2.3:4')).toBeNull()
    expect(parseMediaRatio('16:9:1')).toBeNull()
    expect(parseMediaRatio('-4:3')).toBeNull()
    expect(parseMediaRatio('1e3:1')).toBeNull()
  })

  it('rejects a long malformed side quickly', () => {
    const hostile = `${'0'.repeat(100_000)}x:1`
    const started = performance.now()
    expect(parseMediaRatio(hostile)).toBeNull()
    // A backtracking pattern takes seconds on this input; a linear scan, about a millisecond.
    expect(performance.now() - started).toBeLessThan(1_000)
  })
})

describe('createMediaFrame', () => {
  it('defaults to a square frame on the neutral surface', () => {
    const api = createMediaFrame()
    expect(api.aspectRatio).toBe(String(MEDIA_FRAME_FALLBACK_RATIO))
    expect(api.ratioValid).toBe(true)
    expect(api.orientation).toBe('square')
    expect(api.dataAttributes).toEqual({ 'data-slot': 'media-frame', 'data-orientation': 'square' })
    expect(api.rootClass).toContain('bg-[var(--rfr-media-frame-bg,hsl(var(--muted)))]')
    expect(api.labelClass).toContain('bg-[var(--rfr-media-frame-label-bg,')
  })

  it('derives the aspect ratio and orientation', () => {
    const landscape = createMediaFrame({ aspectRatio: '16:9' })
    expect(Number(landscape.aspectRatio)).toBeCloseTo(16 / 9)
    expect(landscape.dataAttributes['data-orientation']).toBe('landscape')
    expect(createMediaFrame({ aspectRatio: '9:16' }).orientation).toBe('portrait')
    expect(createMediaFrame({ aspectRatio: 1 }).orientation).toBe('square')
    expect(createMediaFrame({ aspectRatio: '4/4' }).orientation).toBe('square')
  })

  it('falls back to a square and reports an unusable ratio', () => {
    const api = createMediaFrame({ aspectRatio: 'nope' })
    expect(api.aspectRatio).toBe('1')
    expect(api.ratioValid).toBe(false)
    expect(api.orientation).toBe('square')
  })

  it('places the caption in a logical corner', () => {
    const inset = '[var(--rfr-media-frame-label-inset,0.375rem)]'
    expect(createMediaFrame().labelClass).toContain(`start-${inset} top-${inset}`)
    expect(createMediaFrame({ labelAlignment: 'top-end' }).labelClass).toContain(`end-${inset} top-${inset}`)
    expect(createMediaFrame({ labelAlignment: 'bottom-start' }).labelClass).toContain(
      `bottom-${inset} start-${inset}`,
    )
    expect(createMediaFrame({ labelAlignment: 'bottom-end' }).labelClass).toContain(
      `bottom-${inset} end-${inset}`,
    )
    expect(createMediaFrame({ labelAlignment: 'bottom-end' }).labelClass).not.toMatch(
      /\b(left|right)-/,
    )
  })

  it('still takes the names of before, and lets the new ones win', () => {
    const before = createMediaFrame({ ratio: '16:9', labelPosition: 'bottom-end' })
    expect(before).toEqual(createMediaFrame({ aspectRatio: '16:9', labelAlignment: 'bottom-end' }))
    const both = createMediaFrame({ ratio: '16:9', aspectRatio: 2, labelPosition: 'bottom-end', labelAlignment: 'top-end' })
    expect(both.aspectRatio).toBe('2')
    expect(both.labelClass).toBe(mediaFrameLabelVariants({ position: 'top-end' }))
  })

  it('switches both surfaces to the tertiary tone', () => {
    const api = createMediaFrame({ tone: 'tertiary' })
    expect(api.rootClass).toContain('bg-[var(--rfr-media-frame-bg-tertiary,hsl(var(--tertiary)))]')
    expect(api.rootClass).not.toContain('bg-[var(--rfr-media-frame-bg,hsl(var(--muted)))]')
    expect(api.labelClass).toContain('hsl(var(--tertiary-foreground))')
  })

  it('agrees with the exported variants', () => {
    const api = createMediaFrame({ tone: 'tertiary', labelAlignment: 'top-end' })
    expect(api.rootClass).toBe(mediaFrameVariants({ tone: 'tertiary' }))
    expect(api.labelClass).toBe(mediaFrameLabelVariants({ tone: 'tertiary', position: 'top-end' }))
  })
})

describe('mediaFrameTokens', () => {
  it('lists exactly the custom properties the classes read', () => {
    const classes = (['default', 'tertiary'] as const)
      .map((tone) => `${mediaFrameVariants({ tone })} ${mediaFrameLabelVariants({ tone })}`)
      .join(' ')
    const read = new Set(classes.match(/--rfr-media-frame-[\w-]+/g))
    const listed = Object.values(mediaFrameTokens.tokens).map((token) => token.variable)
    expect([...read].sort()).toEqual([...listed].sort())
  })
})
