import { describe, it, expect } from 'vitest'
import { createMarqueeStrip, marqueeStripTokens } from '../src/index.js'
import * as styles from '../src/marquee-strip.styles.js'

describe('createMarqueeStrip', () => {
  it('defaults to non-scrolling with group role', () => {
    const { ariaProps, dataAttributes } = createMarqueeStrip()
    expect(ariaProps.role).toBe('group')
    expect(dataAttributes['data-scroll']).toBe('false')
  })

  it('sets data-scroll to "true" when scroll is enabled', () => {
    const { dataAttributes } = createMarqueeStrip({ scroll: true })
    expect(dataAttributes['data-scroll']).toBe('true')
  })

  it('sets data-scroll to "false" when scroll is explicitly disabled', () => {
    const { dataAttributes } = createMarqueeStrip({ scroll: false })
    expect(dataAttributes['data-scroll']).toBe('false')
  })

  it('always returns group role regardless of scroll', () => {
    expect(createMarqueeStrip({ scroll: true }).ariaProps.role).toBe('group')
    expect(createMarqueeStrip({ scroll: false }).ariaProps.role).toBe('group')
  })
})

describe('marqueeStripTokens', () => {
  it('lists exactly the custom properties the classes read', () => {
    const classes = Object.values(styles)
      .map((value) => (typeof value === 'function' ? value() : value))
      .filter((value) => typeof value === 'string')
      .join(' ')
    const read = new Set(classes.match(/--rfr-marquee-strip-[\w-]+/g))
    const listed = Object.values(marqueeStripTokens.tokens).map((token) => token.variable)
    expect([...read].sort()).toEqual([...listed].sort())
  })
})

describe('the motion', () => {
  it('ships its own keyframes and names them in the track', () => {
    const name = /@keyframes ([\w-]+)/.exec(styles.marqueeStripStyles)?.[1]
    expect(name).toBe('rfr-marquee')
    expect(styles.marqueeStripScrollTrackClass).toContain(`motion-safe:animate-[${name}_`)
  })

  it('is only for people who did not ask for less of it', () => {
    expect(styles.marqueeStripScrollTrackClass).not.toMatch(/(^| )animate-/)
    expect(styles.marqueeStripScrollGroupVariants({ copy: 'true' })).toContain('motion-reduce:hidden')
    expect(styles.marqueeStripScrollGroupVariants()).not.toContain('motion-reduce:hidden')
  })

  it('stops under the pointer', () => {
    expect(styles.marqueeStripScrollOuterClass).toContain('group/marquee')
    expect(styles.marqueeStripScrollTrackClass).toContain('group-hover/marquee:[animation-play-state:paused]')
  })
})
