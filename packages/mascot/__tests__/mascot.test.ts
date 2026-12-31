import { describe, it, expect, vi } from 'vitest'
import { createMascot, getMascotMoodStyles, startMascotBlinkInterval } from '../src/mascot.js'
import { mascotStylesheet, mascotTokens, mascotVariants } from '../src/mascot.styles.js'

describe('createMascot', () => {
  it('returns role img and appropriate description', () => {
    const api = createMascot()
    expect(api.ariaProps.role).toBe('img')
    expect(api.ariaProps['aria-label']).toContain('happy')
  })

  it('sets data attributes for slot, mood, size, and animation', () => {
    const api = createMascot({ mood: 'think', size: 'lg', animation: 'float' })
    expect(api.dataAttributes['data-slot']).toBe('mascot')
    expect(api.dataAttributes['data-mood']).toBe('think')
    expect(api.dataAttributes['data-size']).toBe('lg')
    expect(api.dataAttributes['data-animation']).toBe('float')
  })

  it('defaults properly', () => {
    const api = createMascot()
    expect(api.state.mood).toBe('happy')
    expect(api.state.animation).toBe('none')
    expect(api.state.size).toBe('md')
  })
})

describe('mascotVariants', () => {
  it('includes transition class', () => {
    const classes = mascotVariants()
    expect(classes).toContain('transition-all')
  })

  it('reflects size changes', () => {
    expect(mascotVariants({ size: 'sm' })).toContain('w-[var(--rfr-mascot-width-sm,6rem)]')
    expect(mascotVariants({ size: 'xl' })).toContain('w-[var(--rfr-mascot-width-xl,16rem)]')
  })

  it('reflects animation classes', () => {
    expect(mascotVariants({ animation: 'bounce' })).toContain('rfr-mascot-bounce')
    expect(mascotVariants({ animation: 'float' })).toContain('rfr-mascot-float')
  })
})

describe('mascotStylesheet', () => {
  it('lets a brand set every colour, over the one of the mood', () => {
    expect(mascotStylesheet).toContain('fill: var(--rfr-mascot-shell-bg, hsl(var(--rfr-mascot-shell)))')
    for (const { variable } of Object.values(mascotTokens.tokens)) {
      const read = mascotStylesheet.includes(`var(${variable}`) || variable.startsWith('--rfr-mascot-width')
      expect(read, `${variable} is read`).toBe(true)
    }
  })

  it('still reads the old name of the back legs', () => {
    expect(mascotStylesheet).toContain(
      '.skin-d { fill: var(--rfr-mascot-back-leg-bg, var(--rfr-mascot-skin-d-bg, hsl(var(--rfr-mascot-skin-d)))); }',
    )
  })

  it('sways at the pace of the float unless it has its own', () => {
    expect(mascotStylesheet).toContain('rfrMascotSway var(--rfr-mascot-duration-sway, var(--rfr-mascot-duration, 3s))')
  })

  it('moves only for people who did not ask for less motion', () => {
    const [still, moving] = mascotStylesheet.split('@media (prefers-reduced-motion: no-preference)')
    expect(still).not.toContain('animation:')
    expect(moving).toContain('.rfr-mascot-bounce[data-bobbing="true"] .m-bob')
  })
})

describe('getMascotMoodStyles', () => {
  it('maps each mood to specific CSS variables', () => {
    const happyStyles = getMascotMoodStyles('happy')
    expect(happyStyles['--rfr-mascot-shell']).toBe('138 60% 51%')

    const thinkStyles = getMascotMoodStyles('think')
    expect(thinkStyles['--rfr-mascot-shell']).toBe('250 65% 55%')

    const waveStyles = getMascotMoodStyles('wave')
    expect(waveStyles['--rfr-mascot-shell']).toBe('24 85% 50%')
  })
})

describe('startMascotBlinkInterval', () => {
  it('triggers blinking state at intervals', async () => {
    vi.useFakeTimers()
    const onBlink = vi.fn()
    
    const cleanup = startMascotBlinkInterval(onBlink, 1000, 100)
    
    // Fast-forward 1s -> should set blink to true
    await vi.advanceTimersByTimeAsync(1000)
    expect(onBlink).toHaveBeenCalledWith(true)
    
    // Fast-forward 100ms -> should set blink to false
    await vi.advanceTimersByTimeAsync(100)
    expect(onBlink).toHaveBeenLastCalledWith(false)
    
    cleanup()
    vi.useRealTimers()
  })

  it('does not open the eyes after it was stopped', async () => {
    vi.useFakeTimers()
    const onBlink = vi.fn()
    const stop = startMascotBlinkInterval(onBlink, 1000, 100)
    await vi.advanceTimersByTimeAsync(1000)
    stop()
    await vi.advanceTimersByTimeAsync(5000)
    expect(onBlink.mock.calls).toEqual([[true]])
    vi.useRealTimers()
  })

  it('does not blink for people who asked for less motion', async () => {
    vi.useFakeTimers()
    vi.stubGlobal('window', { matchMedia: () => ({ matches: true }) })
    const onBlink = vi.fn()
    startMascotBlinkInterval(onBlink, 1000, 100)
    await vi.advanceTimersByTimeAsync(5000)
    expect(onBlink).not.toHaveBeenCalled()
    vi.unstubAllGlobals()
    vi.useRealTimers()
  })

  it('scales transition duration from --transition-duration', () => {
    const cls = mascotVariants()
    expect(cls).toContain('duration-[calc(var(--transition-duration,150ms)*2)]')
    expect(cls).not.toContain('duration-300')
  })
})
