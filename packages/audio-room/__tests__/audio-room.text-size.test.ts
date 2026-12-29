import { describe, it, expect } from 'vitest'
import {
  audioRoomBadgeIconClass,
  audioRoomHandBadgeClass,
  audioRoomMutedBadgeClass,
  audioRoomNameLabelClass,
  speakingOrbVariants,
} from '../src/audio-room.styles.js'

// What is sized in rem follows the reader's browser text-size setting; a pixel
// size would stay fixed. The icons fill a share of their badge.
const PIXEL_TEXT = /\btext-\[\d+(?:\.\d+)?px\]/

describe('AudioRoom text size', () => {
  it('sizes the muted badge in rem', () => {
    expect(audioRoomMutedBadgeClass).not.toMatch(PIXEL_TEXT)
    expect(audioRoomMutedBadgeClass).toContain('size-[var(--rfr-audio-room-badge-size,1.5rem)]')
  })

  it('sizes the raised-hand badge in rem', () => {
    expect(audioRoomHandBadgeClass).not.toMatch(PIXEL_TEXT)
    expect(audioRoomHandBadgeClass).toContain('size-[var(--rfr-audio-room-badge-size,1.5rem)]')
    expect(audioRoomBadgeIconClass).toContain('size-[60%]')
  })

  it('sizes the initials and the name in rem', () => {
    expect(speakingOrbVariants()).toContain('text-[length:var(--rfr-audio-room-orb-font-size,calc(var(--rfr-audio-room-orb-size,5rem)*0.3))]')
    expect(audioRoomNameLabelClass).toContain(
      'text-[length:var(--rfr-audio-room-name-font-size,var(--font-size-sm,0.875rem))]',
    )
  })
})
