import { describe, it, expect, vi } from 'vitest'
import * as styles from '../src/carousel.styles.js'
import { carouselTokens, createCarousel, isItemOpen } from '../src/index.js'

// The carousel core shares the accordion disclosure state machine (see the
// package's honest note), so these tests pin the shipped behavior: single /
// multiple open panels with an optional collapsible toggle.

describe('createCarousel', () => {
  it('behaves as a single-expand disclosure store by default', () => {
    const api = createCarousel()
    expect(api.getState().value).toBe('')

    api.toggleItem('shipping')
    expect(api.getState().value).toBe('shipping')
    expect(api.isOpen('shipping')).toBe(true)

    api.toggleItem('returns')
    expect(api.getState().value).toBe('returns')
    expect(api.isOpen('shipping')).toBe(false)
  })

  it('collapses the open item, unless it must not', () => {
    const api = createCarousel()
    api.toggleItem('a')
    api.toggleItem('a')
    expect(api.getState().value).toBe('')

    const stays = createCarousel({ collapsible: false })
    stays.toggleItem('a')
    stays.toggleItem('a')
    expect(stays.getState().value).toBe('a')
  })

  it('tracks multiple open items independently', () => {
    const api = createCarousel({ type: 'multiple', defaultValue: ['a'] })
    api.toggleItem('b')
    expect(api.getState().value).toEqual(['a', 'b'])
    api.toggleItem('a')
    expect(api.getState().value).toEqual(['b'])
  })

  it('supports controlled value + onValueChange', () => {
    const onValueChange = vi.fn()
    const api = createCarousel({ value: 'a', onValueChange })
    api.toggleItem('b')
    expect(api.getState().value).toBe('a')
    expect(onValueChange).toHaveBeenCalledWith('b')
    api.setValue('b')
    expect(api.isOpen('b')).toBe(true)
  })

  it('notifies subscribers on change', () => {
    const listener = vi.fn()
    const api = createCarousel()
    api.subscribe(listener)
    api.toggleItem('a')
    expect(listener).toHaveBeenCalledTimes(1)
  })
})

describe('isItemOpen (re-export)', () => {
  it('checks open state for both modes', () => {
    expect(isItemOpen({ type: 'single', collapsible: false, value: 'x' }, 'x')).toBe(true)
    expect(
      isItemOpen({ type: 'multiple', collapsible: false, value: ['x', 'y'] }, 'y'),
    ).toBe(true)
    expect(
      isItemOpen({ type: 'multiple', collapsible: false, value: ['x', 'y'] }, 'z'),
    ).toBe(false)
  })
})

describe('carouselTokens', () => {
  it('lists exactly the custom properties the classes read', () => {
    const classes = Object.values(styles)
      .flatMap((value) => (value === carouselTokens ? [] : typeof value === 'string' ? value : Object.values(value)))
      .join(' ')
    const read = new Set(classes.match(/--rfr-carousel-[\w-]+/g))
    const listed = Object.values(carouselTokens.tokens).map((token) => token.variable)
    expect([...read].sort()).toEqual([...listed].sort())
  })
})
