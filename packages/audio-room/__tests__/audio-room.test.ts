import { describe, it, expect } from 'vitest'
import {
  getInitials,
  orbColumns,
  createAudioRoom,
  audioRoomTokens,
  audioRoomVariants,
  describeOrb,
  speakingOrbVariants,
} from '../src/index.js'

describe('getInitials', () => {
  it('returns single initial for a single-word name', () => {
    expect(getInitials('Alice')).toBe('A')
  })

  it('returns first + last initials for multi-word names', () => {
    expect(getInitials('Bob Smith')).toBe('BS')
    expect(getInitials('Jane Doe')).toBe('JD')
  })

  it('uppercases the result', () => {
    expect(getInitials('alice bob')).toBe('AB')
  })

  it('handles extra whitespace', () => {
    expect(getInitials('  Carol  ')).toBe('C')
  })

  it('takes the letters of any script', () => {
    expect(getInitials('李雷')).toBe('李')
    expect(getInitials('Łukasz Ångström')).toBe('ŁÅ')
    expect(getInitials('Анна 2')).toBe('А2')
  })

  it('returns empty string for blank input', () => {
    expect(getInitials('')).toBe('')
    expect(getInitials('   ')).toBe('')
  })
})

describe('orbColumns', () => {
  it('returns 1 for a single participant', () => {
    expect(orbColumns(1)).toBe(1)
    expect(orbColumns(0)).toBe(1)
  })

  it('returns 2 for 2–4 participants', () => {
    expect(orbColumns(2)).toBe(2)
    expect(orbColumns(4)).toBe(2)
  })

  it('returns 3 for 5–9 participants', () => {
    expect(orbColumns(5)).toBe(3)
    expect(orbColumns(9)).toBe(3)
  })

  it('returns 4 for 10+ participants', () => {
    expect(orbColumns(10)).toBe(4)
    expect(orbColumns(20)).toBe(4)
  })
})

describe('createAudioRoom', () => {
  it('returns role="group" aria prop', () => {
    const { ariaProps } = createAudioRoom()
    expect(ariaProps.role).toBe('group')
  })

  it('names the room', () => {
    expect(createAudioRoom().ariaProps['aria-label']).toBe('Audio room')
  })

  it('returns a data-component attribute', () => {
    const { dataAttributes } = createAudioRoom()
    expect(dataAttributes['data-component']).toBe('audio-room')
  })
})

describe('describeOrb', () => {
  it('is the name alone when nothing else is shown', () => {
    expect(describeOrb({ name: 'Bob Smith' })).toBe('Bob Smith')
  })

  it('adds what the ring and the badges show', () => {
    expect(describeOrb({ name: 'Bob Smith', speaking: true, handRaised: true })).toBe(
      'Bob Smith, Speaking, Hand raised',
    )
    expect(describeOrb({ name: 'Bob Smith', muted: true })).toBe('Bob Smith, Muted')
  })
})

describe('look', () => {
  it('declares the custom properties it reads, with the same fallback', () => {
    expect(audioRoomTokens.tokens['orb-size']).toMatchObject({
      variable: '--rfr-audio-room-orb-size',
      fallback: '5rem',
    })
    expect(speakingOrbVariants()).toContain('size-[var(--rfr-audio-room-orb-size,5rem)]')
  })

  it('does not clip an orb, whose badges sit over its edge', () => {
    expect(speakingOrbVariants({ muted: 'true' })).not.toContain('overflow-hidden')
  })

  it('keeps a muted person as readable as the others', () => {
    expect(speakingOrbVariants({ muted: 'true' })).toBe(speakingOrbVariants({ muted: 'false' }))
  })

  it('lets people wrap where a full row does not fit', () => {
    expect(audioRoomVariants()).toContain('flex-wrap')
    expect(audioRoomVariants()).toContain('var(--audio-room-columns,4)')
  })
})

describe('the initials in an orb', () => {
  it('grow with the orb', () => {
    expect(audioRoomTokens.tokens['orb-font-size']?.fallback).toBe('calc(var(--rfr-audio-room-orb-size,5rem)*0.3)')
  })
})

describe('speaking ring motion token', () => {
  it('scales from --transition-duration with a 300ms default', () => {
    expect(audioRoomTokens.tokens.duration?.fallback).toBe('calc(var(--transition-duration,150ms)*2)')
    expect(speakingOrbVariants()).toContain('after:duration-[var(--rfr-audio-room-duration,calc(var(--transition-duration,150ms)*2))]')
  })
})
