import { describe, expect, it, vi } from 'vitest'
import { SNACKBAR_DEFAULT_DURATION, createSnackbarTimer, snackbarActionVariants, snackbarDismissVariants, snackbarMessageVariants, snackbarTokens, snackbarVariants, type SnackbarClock } from '../src/index.js'

/** A clock a test moves by hand. */
function fakeClock() {
  let now = 0
  let next = 1
  const waiting = new Map<number, { at: number; fn: () => void }>()
  const clock: SnackbarClock = {
    now: () => now,
    setTimeout: (fn, ms) => {
      waiting.set(next, { at: now + ms, fn })
      return next++
    },
    clearTimeout: (handle) => void waiting.delete(handle as number),
  }
  const advance = (ms: number) => {
    now += ms
    for (const [handle, { at, fn }] of [...waiting]) {
      if (at <= now) {
        waiting.delete(handle)
        fn()
      }
    }
  }
  return { clock, advance, waiting }
}

describe('createSnackbarTimer', () => {
  it('fires once, after the duration', () => {
    const { clock, advance } = fakeClock()
    const elapsed = vi.fn()
    createSnackbarTimer(1000, elapsed, clock).start()
    advance(999)
    expect(elapsed).not.toHaveBeenCalled()
    advance(1)
    advance(5000)
    expect(elapsed).toHaveBeenCalledTimes(1)
  })

  it('keeps what is left while paused, and counts only that down after', () => {
    const { clock, advance } = fakeClock()
    const elapsed = vi.fn()
    const timer = createSnackbarTimer(1000, elapsed, clock)
    timer.start()
    advance(400)
    timer.pause()
    timer.pause()
    advance(10_000)
    expect(elapsed).not.toHaveBeenCalled()
    timer.resume()
    timer.resume()
    advance(599)
    expect(elapsed).not.toHaveBeenCalled()
    advance(1)
    expect(elapsed).toHaveBeenCalledTimes(1)
  })

  it('starts again from the full duration', () => {
    const { clock, advance, waiting } = fakeClock()
    const elapsed = vi.fn()
    const timer = createSnackbarTimer(1000, elapsed, clock)
    timer.start()
    advance(900)
    timer.start()
    expect(waiting.size).toBe(1)
    advance(900)
    expect(elapsed).not.toHaveBeenCalled()
    advance(100)
    expect(elapsed).toHaveBeenCalledTimes(1)
  })

  it('never fires once it is cancelled, or when it has no duration', () => {
    const { clock, advance, waiting } = fakeClock()
    const elapsed = vi.fn()
    const timer = createSnackbarTimer(1000, elapsed, clock)
    timer.start()
    timer.cancel()
    timer.resume()
    timer.start()
    const forever = createSnackbarTimer(0, elapsed, clock)
    forever.start()
    forever.resume()
    advance(100_000)
    expect(elapsed).not.toHaveBeenCalled()
    expect(waiting.size).toBe(0)
  })

  it('uses the real clock when it is given none', () => {
    vi.useFakeTimers()
    const elapsed = vi.fn()
    const timer = createSnackbarTimer(SNACKBAR_DEFAULT_DURATION, elapsed)
    timer.start()
    vi.advanceTimersByTime(3000)
    timer.pause()
    vi.advanceTimersByTime(60_000)
    timer.resume()
    vi.advanceTimersByTime(3000)
    expect(elapsed).toHaveBeenCalledTimes(1)
    vi.useRealTimers()
  })
})

describe('snackbar classes', () => {
  it('puts the bar above the page on the popover surface', () => {
    expect(snackbarVariants()).toContain('fixed')
    expect(snackbarVariants()).toContain('bg-[var(--rfr-snackbar-bg,hsl(var(--popover)))]')
    expect(snackbarMessageVariants()).toContain('flex-1')
    expect(snackbarActionVariants()).toContain('[--rfr-button-ghost-fg:var(--rfr-snackbar-action-fg,hsl(var(--primary-text,var(--primary))))]')
    expect(snackbarDismissVariants()).toContain('[--rfr-button-ghost-fg:var(--rfr-snackbar-dismiss-fg,hsl(var(--popover-foreground)/0.6))]')
  })

  it('reads every custom property it declares, with the fallback it declares', () => {
    const classes = [snackbarVariants(), snackbarMessageVariants(), snackbarActionVariants(), snackbarDismissVariants()].join(' ')
    for (const { variable, fallback } of Object.values(snackbarTokens.tokens)) {
      expect(classes).toContain(`var(${variable},${fallback})`)
    }
  })

  it('stands still for a person who asked for less motion', () => {
    expect(snackbarVariants()).toContain('motion-reduce:animate-none')
  })

  it('stands above a navigation docked at the bottom of a phone', () => {
    const classes = snackbarVariants().split(' ')
    expect(classes).toContain('bottom-[calc(var(--rfr-snackbar-margin,1rem)+var(--snackbar-dock-height,0px))]')
    for (const bar of ['[data-slot=bottom-nav][data-position=fixed]', '[data-slot=adaptive-tab-nav]'])
      expect(classes.filter((name) => name.startsWith(`[@media(max-width:767px)]:[:root:has(${bar})_&]:[--snackbar-dock-height:calc(`))).toHaveLength(1)
  })
})
