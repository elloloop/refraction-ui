// @vitest-environment jsdom
import { afterEach, describe, expect, it, vi } from 'vitest'
import { lockScroll } from '../src/scroll-lock.js'

const root = document.documentElement

/** A window whose scrollbar takes `width` pixels. */
const scrollbar = (width: number) => vi.spyOn(root, 'clientWidth', 'get').mockReturnValue(window.innerWidth - width)

afterEach(() => {
  vi.restoreAllMocks()
  vi.unstubAllGlobals()
  root.removeAttribute('style')
  document.body.removeAttribute('style')
})

describe('lockScroll', () => {
  it('keeps the page still until the last panel lets go, whichever closes first', () => {
    scrollbar(0)
    document.body.style.overflow = 'auto'
    const outer = lockScroll()
    const inner = lockScroll()
    expect(document.body.style.overflow).toBe('hidden')
    outer()
    // Letting go twice counts once.
    outer()
    expect(document.body.style.overflow).toBe('hidden')
    inner()
    expect(document.body.style.overflow).toBe('auto')
    expect(root.style.length).toBe(0)
  })

  it('keeps the room of the scrollbar, so the page does not move sideways', () => {
    scrollbar(15)
    vi.stubGlobal('CSS', { supports: () => true })
    let release = lockScroll()
    expect(root.style.getPropertyValue('scrollbar-gutter')).toBe('stable')
    expect(root.style.paddingRight).toBe('')
    release()
    expect(root.style.length).toBe(0)

    vi.stubGlobal('CSS', { supports: () => false })
    release = lockScroll()
    expect(root.style.paddingRight).toBe('15px')
    release()
    expect(root.style.length).toBe(0)
  })

  it('stops the element the window scrolls by', () => {
    scrollbar(0)
    root.style.overflow = 'auto'
    const release = lockScroll()
    expect(root.style.overflow).toBe('hidden')
    expect(document.body.style.overflow).toBe('')
    release()
    expect(root.style.overflow).toBe('auto')
  })
})
