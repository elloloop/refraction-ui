import { describe, expect, it, vi } from 'vitest'
import {
  DEFAULT_VOICE_PILL_POSITION,
  clampVoicePillIntensity,
  createVoicePill,
  getVoicePillAriaLabel,
  getVoicePillInitials,
  getVoicePillPosition,
  getVoicePillPulseStyle,
  getVoicePillSpeakerKey,
  getVoicePillSpeakerLabel,
} from '../src/voice-pill.js'
import {
  voicePillDelayedPulseRingStyles,
  voicePillPositionVariants,
  voicePillPulseRingStyles,
  voicePillRootStyles,
  voicePillSpeakerStyles,
} from '../src/voice-pill.styles.js'

describe('voice pill helpers', () => {
  it('clamps intensity to the 0..1 range', () => {
    expect(clampVoicePillIntensity(-1)).toBe(0)
    expect(clampVoicePillIntensity(0.45)).toBe(0.45)
    expect(clampVoicePillIntensity(2)).toBe(1)
    expect(clampVoicePillIntensity(Number.NaN)).toBe(0)
  })

  it('normalizes speaker labels, keys, and initials', () => {
    expect(getVoicePillSpeakerKey('AI')).toBe('ai')
    expect(getVoicePillSpeakerLabel('ai')).toBe('AI')
    expect(getVoicePillInitials('ai')).toBe('AI')
    expect(getVoicePillSpeakerLabel('guest host')).toBe('guest host')
    expect(getVoicePillSpeakerKey('guest host')).toBe('guest-host')
    expect(getVoicePillInitials('guest host')).toBe('GH')
    expect(getVoicePillInitials('guest_host')).toBe('GH')
  })

  it('takes the initials of an avatar: the first and the last word', () => {
    expect(getVoicePillInitials('Mary Jane Watson')).toBe('MW')
  })

  it('keeps a name of any script, which once became the assistant', () => {
    expect(getVoicePillSpeakerKey('李雷')).toBe('李雷')
    expect(getVoicePillSpeakerLabel('Анна Каренина')).toBe('Анна Каренина')
    expect(getVoicePillInitials('Анна Каренина')).toBe('АК')
    expect(getVoicePillInitials('李雷')).toBe('李')
  })

  it('names the mute control the same in both states', () => {
    for (const muted of [false, true])
      expect(createVoicePill({ label: 'Alex', muted }).toggleMuteAriaProps).toEqual({
        'aria-label': 'Mute voice',
        'aria-pressed': muted,
      })
  })

  it('uses the default position when none is provided', () => {
    expect(getVoicePillPosition()).toBe(DEFAULT_VOICE_PILL_POSITION)
  })

  it('builds a status aria label', () => {
    expect(
      getVoicePillAriaLabel({
        speaker: 'user',
        label: 'Taylor',
        sub: 'Speaking',
        muted: true,
      }),
    ).toBe('User: Taylor, Speaking, muted')
  })

  it('computes pulse style variables from intensity and muted state', () => {
    const active = getVoicePillPulseStyle(0.5)
    expect(active['--rfr-voice-pill-intensity']).toBe('0.5')
    expect(active['--rfr-voice-pill-visual-intensity']).toBe('0.5')
    expect(active['--rfr-voice-pill-ring-scale']).toBe('1.175')

    const muted = getVoicePillPulseStyle(0.5, true)
    expect(muted['--rfr-voice-pill-visual-intensity']).toBe('0')
    expect(muted['--rfr-voice-pill-ring-opacity']).toBe('0')
  })

  it('keeps the length of a pulse while the voice changes, so the rings do not jump', () => {
    const [soft, loud] = [getVoicePillPulseStyle(0.2), getVoicePillPulseStyle(0.9)]
    for (const property of ['--rfr-voice-pill-pulse-duration', '--rfr-voice-pill-pulse-delay'] as const)
      expect(loud[property]).toBe(soft[property])
  })
})

describe('createVoicePill', () => {
  it('returns accessibility, data attributes, and normalized values', () => {
    const api = createVoicePill({
      speaker: 'ai',
      label: 'Alex',
      sub: 'Listening',
      intensity: 0.75,
      position: 'top-end',
    })

    expect(api.speaker).toBe('AI')
    expect(api.initials).toBe('AI')
    expect(api.intensity).toBe(0.75)
    expect(api.visualIntensity).toBe(0.75)
    expect(api.position).toBe('top-end')
    expect(api.ariaProps.role).toBe('status')
    expect(api.ariaProps['aria-live']).toBe('polite')
    expect(api.dataAttributes['data-speaker']).toBe('ai')
    expect(api.dataAttributes['data-active']).toBe('true')
  })

  it('invokes the optional mute callback', () => {
    const onToggleMute = vi.fn()
    const api = createVoicePill({ label: 'Alex', onToggleMute })

    api.toggleMute()

    expect(onToggleMute).toHaveBeenCalledTimes(1)
  })
})

describe('voice pill styles', () => {
  it('exposes fixed position and pulse classes', () => {
    expect(voicePillRootStyles).toContain('rounded-[var(--rfr-voice-pill-radius,var(--radius-pill,9999px))]')
    expect(voicePillPulseRingStyles).toContain('motion-reduce:animate-none')
    expect(voicePillPositionVariants({ position: 'bottom-center' })).toContain('fixed')
    expect(voicePillPositionVariants({ position: 'inline' })).toContain('relative')
  })

  it('shows one ring where nothing moves', () => {
    expect(voicePillPulseRingStyles).not.toContain('motion-reduce:hidden')
    expect(voicePillDelayedPulseRingStyles).toContain('motion-reduce:hidden')
  })

  it('floats at the start and the end of the text, and at a side of the window', () => {
    const start = voicePillPositionVariants({ position: 'top-start' })
    expect(start).toContain('left-[calc(env(safe-area-inset-left)+1rem)]')
    expect(start).toContain('rtl:right-[calc(env(safe-area-inset-right)+1rem)]')
    expect(voicePillPositionVariants({ position: 'left-start' })).not.toContain('rtl:')
  })

  it('stops growing at a width that can be set', () => {
    expect(voicePillRootStyles).toContain('var(--rfr-voice-pill-max-width,22rem)')
  })

  it('leaves a margin on each side of a narrow window', () => {
    expect(voicePillRootStyles).toContain('calc(100vw-2rem)')
  })

  it('lets a brand set the accent from outside', () => {
    // Setting the public property here would override the brand's value.
    expect(voicePillSpeakerStyles).not.toContain('[--rfr-')
    expect(voicePillSpeakerStyles).toContain('[--voice-pill-accent:var(--rfr-voice-pill-accent,hsl(var(--primary)))]')
  })
})
