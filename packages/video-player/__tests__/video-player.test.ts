import { describe, it, expect } from 'vitest'
import { createVideoPlayer } from '../src/video-player.js'
import {
  playerVariants,
  controlsVariants,
  overlayVariants,
  videoPlayerControlClass,
  videoPlayerPlayMarkClass,
  videoPlayerTokens,
} from '../src/video-player.styles.js'

describe('createVideoPlayer', () => {
  it('starts in idle state', () => {
    const api = createVideoPlayer()
    expect(api.state).toBe('idle')
  })

  it('transitions to playing on play()', () => {
    const api = createVideoPlayer()
    api.play()
    expect(api.state).toBe('playing')
  })

  it('transitions to paused on pause()', () => {
    const api = createVideoPlayer()
    api.play()
    api.pause()
    expect(api.state).toBe('paused')
  })

  it('pause() does nothing when not playing', () => {
    const api = createVideoPlayer()
    api.pause()
    expect(api.state).toBe('idle')
  })

  it('togglePlay() plays when idle', () => {
    const api = createVideoPlayer()
    api.togglePlay()
    expect(api.state).toBe('playing')
  })

  it('togglePlay() pauses when playing', () => {
    const api = createVideoPlayer()
    api.play()
    api.togglePlay()
    expect(api.state).toBe('paused')
  })

  it('togglePlay() plays when paused', () => {
    const api = createVideoPlayer()
    api.play()
    api.pause()
    api.togglePlay()
    expect(api.state).toBe('playing')
  })

  it('toggleMute() toggles mute state', () => {
    const api = createVideoPlayer()
    const muted = api.toggleMute()
    expect(muted).toBe(true)
    const unmuted = api.toggleMute()
    expect(unmuted).toBe(false)
  })

  it('respects initial muted prop', () => {
    const api = createVideoPlayer({ muted: true })
    const unmuted = api.toggleMute()
    expect(unmuted).toBe(false)
  })

  it('provides aria props for region', () => {
    const api = createVideoPlayer()
    expect(api.ariaProps.role).toBe('region')
    expect(api.ariaProps['aria-label']).toBe('Video player')
  })

  it('provides play/pause control aria props', () => {
    const api = createVideoPlayer()
    expect(api.controlAriaProps.playPause['aria-label']).toBe('Play')
    api.play()
    expect(api.controlAriaProps.playPause['aria-label']).toBe('Pause')
  })

  it('provides mute control aria props', () => {
    const api = createVideoPlayer()
    expect(api.controlAriaProps.mute['aria-label']).toBe('Mute')
    api.toggleMute()
    expect(api.controlAriaProps.mute['aria-label']).toBe('Unmute')
  })

  it('provides data-state attribute', () => {
    const api = createVideoPlayer()
    expect(api.dataAttributes['data-state']).toBe('idle')
    api.play()
    expect(api.dataAttributes['data-state']).toBe('playing')
  })
})

describe('video-player styles', () => {
  it('playerVariants returns base classes', () => {
    const classes = playerVariants()
    expect(classes).toContain('relative')
    expect(classes).toContain('rounded-[var(--rfr-video-player-radius,var(--card-radius,var(--radius)))]')
    expect(classes).toContain('bg-[var(--rfr-video-player-bg,hsl(var(--neutral-foreground,var(--foreground))))]')
  })

  it('controlsVariants returns visible classes', () => {
    const classes = controlsVariants({ visibility: 'visible' })
    expect(classes).toContain('opacity-100')
  })

  it('controlsVariants returns hidden classes', () => {
    const classes = controlsVariants({ visibility: 'hidden' })
    expect(classes).toContain('opacity-0')
    expect(classes).toContain('pointer-events-none')
  })

  it('overlayVariants returns base classes', () => {
    const classes = overlayVariants()
    expect(classes).toContain('absolute')
    expect(classes).toContain('inset-0')
  })

  it('shades a still picture and leaves one that plays alone', () => {
    expect(overlayVariants({ shaded: 'true' })).toContain('--rfr-video-player-shade-bg')
    expect(overlayVariants({ shaded: 'false' })).not.toContain('--rfr-video-player-shade-bg')
  })

  it('keeps hidden controls within reach of the keyboard', () => {
    expect(overlayVariants({ visibility: 'hidden' })).toContain('has-[:focus-visible]:opacity-100')
    expect(controlsVariants({ visibility: 'hidden' })).toContain('has-[:focus-visible]:opacity-100')
  })

  it('gives every control a fill of its own, to be read on any picture', () => {
    for (const classes of [videoPlayerControlClass, videoPlayerPlayMarkClass]) {
      expect(classes).toContain('bg-[var(--rfr-video-player-control-bg,hsl(var(--background)/0.9))]')
      expect(classes).toContain('text-[color:var(--rfr-video-player-control-fg,hsl(var(--foreground)))]')
    }
  })

  it('lists what a brand can set', () => {
    expect(videoPlayerTokens.name).toBe('video-player')
    for (const token of Object.values(videoPlayerTokens.tokens)) {
      expect(token.variable).toMatch(/^--rfr-video-player-/)
      expect(token.description).not.toBe('')
    }
  })
})
