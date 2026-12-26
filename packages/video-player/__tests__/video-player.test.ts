import { describe, it, expect } from 'vitest'
import {
  createVideoPlayer,
  DEFAULT_VIDEO_PLAYER_LABELS,
  getVideoPlayerAction,
  getVideoPlayerClock,
  getVideoPlayerSeekTarget,
  getVideoPlayerValueText,
  isVideoRunning,
  knownVideoLength,
  resolveVideoPlayerLabels,
} from '../src/video-player.js'
import {
  playerVariants,
  controlsVariants,
  overlayVariants,
  videoPlayerBarClass,
  videoPlayerControlClass,
  videoPlayerIcons,
  videoPlayerPlayMarkClass,
  videoPlayerSliderClass,
  videoPlayerTimeVariants,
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

describe('the course of a video', () => {
  it('waits for more of a video that plays, and goes on', () => {
    const api = createVideoPlayer()
    api.play()
    api.load()
    expect(api.state).toBe('loading')
    expect(api.controlAriaProps.playPause['aria-label']).toBe('Pause')
    api.play()
    expect(api.state).toBe('playing')
  })

  it('does not wait while nothing plays', () => {
    const api = createVideoPlayer()
    api.load()
    expect(api.state).toBe('idle')
  })

  it('is stopped while it waits', () => {
    const api = createVideoPlayer()
    api.play()
    api.load()
    api.togglePlay()
    expect(api.state).toBe('paused')
  })

  it('plays again from the end', () => {
    const api = createVideoPlayer()
    api.play()
    api.end()
    expect(api.state).toBe('ended')
    expect(api.controlAriaProps.playPause['aria-label']).toBe('Replay')
    api.togglePlay()
    expect(api.state).toBe('playing')
  })

  it('is paused once it is moved back from the end', () => {
    const api = createVideoPlayer()
    api.play()
    api.end()
    api.pause()
    expect(api.state).toBe('paused')
  })

  it('fails, and starts over with another video', () => {
    const api = createVideoPlayer()
    api.fail()
    expect(api.dataAttributes['data-state']).toBe('error')
    api.reset()
    expect(api.state).toBe('idle')
  })

  it('knows whether the sound is off', () => {
    const api = createVideoPlayer({ muted: true })
    expect(api.muted).toBe(true)
    api.toggleMute()
    expect(api.muted).toBe(false)
  })

  it('names the next step of the play button', () => {
    expect(getVideoPlayerAction('idle')).toBe('play')
    expect(getVideoPlayerAction('paused')).toBe('play')
    expect(getVideoPlayerAction('playing')).toBe('pause')
    expect(getVideoPlayerAction('loading')).toBe('pause')
    expect(getVideoPlayerAction('ended')).toBe('replay')
    expect(isVideoRunning('loading')).toBe(true)
    expect(isVideoRunning('ended')).toBe(false)
  })
})

describe('the words', () => {
  it('are the usual ones where none are given', () => {
    expect(resolveVideoPlayerLabels()).toEqual(DEFAULT_VIDEO_PLAYER_LABELS)
    expect(resolveVideoPlayerLabels({ play: 'Abspielen' })).toMatchObject({ play: 'Abspielen', pause: 'Pause' })
  })

  it('name the player and its buttons', () => {
    const api = createVideoPlayer({ labels: { player: 'Vorschau', play: 'Abspielen', mute: 'Ton aus' } })
    expect(api.ariaProps['aria-label']).toBe('Vorschau')
    expect(api.controlAriaProps.playPause['aria-label']).toBe('Abspielen')
    expect(api.controlAriaProps.mute['aria-label']).toBe('Ton aus')
  })
})

describe('the time', () => {
  it('is known only for a video with an end', () => {
    expect(knownVideoLength(100)).toBe(100)
    expect(knownVideoLength(NaN)).toBe(0)
    expect(knownVideoLength(Infinity)).toBe(0)
  })

  it('stands beside the length, or alone where that is not known', () => {
    expect(getVideoPlayerClock(12.7, 100)).toBe('0:12 / 1:40')
    expect(getVideoPlayerClock(12, 3725)).toBe('0:12 / 1:02:05')
    expect(getVideoPlayerClock(12, NaN)).toBe('0:12')
  })

  it('is said in words', () => {
    expect(getVideoPlayerValueText(12, 100)).toBe('0:12 of 1:40')
    expect(getVideoPlayerValueText(12, 100, (position, length) => `${position} von ${length}`)).toBe('0:12 von 1:40')
  })

  it('moves by five seconds with an arrow key, and stays in the video', () => {
    expect(getVideoPlayerSeekTarget(50, 'ArrowRight', 100)).toBe(55)
    expect(getVideoPlayerSeekTarget(50, 'ArrowLeft', 100)).toBe(45)
    expect(getVideoPlayerSeekTarget(50, 'ArrowUp', 100)).toBe(55)
    expect(getVideoPlayerSeekTarget(50, 'ArrowDown', 100)).toBe(45)
    expect(getVideoPlayerSeekTarget(98, 'ArrowRight', 100)).toBe(100)
    expect(getVideoPlayerSeekTarget(2, 'ArrowLeft', 100)).toBe(0)
    expect(getVideoPlayerSeekTarget(50, 'Home', 100)).toBeNull()
  })

  it('follows the arrow where the slider runs from right to left', () => {
    expect(getVideoPlayerSeekTarget(50, 'ArrowRight', 100, true)).toBe(45)
    expect(getVideoPlayerSeekTarget(50, 'ArrowLeft', 100, true)).toBe(55)
    expect(getVideoPlayerSeekTarget(50, 'ArrowUp', 100, true)).toBe(55)
  })
})

describe('video-player styles', () => {
  it('playerVariants returns base classes', () => {
    const classes = playerVariants()
    expect(classes).toContain('relative')
    expect(classes).toContain('rounded-[var(--rfr-video-player-radius,var(--card-radius,var(--radius)))]')
    expect(classes).toContain('bg-[var(--rfr-video-player-bg,hsl(var(--overlay,var(--neutral-foreground,var(--foreground)))))]')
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

  it('keeps the hidden bar within reach of the keyboard, and not the mark in the middle', () => {
    expect(controlsVariants({ visibility: 'hidden' })).toContain('has-[:focus-visible]:opacity-100')
    expect(overlayVariants({ visibility: 'hidden' })).not.toContain('focus-visible')
    expect(overlayVariants({ visibility: 'hidden' })).toContain('pointer-events-none')
  })

  it('gives the bar and the mark a fill of their own, to be read on any picture', () => {
    expect(videoPlayerBarClass).toContain('bg-[var(--rfr-video-player-bar-bg,hsl(var(--background)/0.9))]')
    expect(videoPlayerPlayMarkClass).toContain('bg-[var(--rfr-video-player-control-bg,hsl(var(--background)/0.9))]')
    expect(videoPlayerControlClass).toContain('text-[color:var(--rfr-video-player-bar-button-fg,hsl(var(--foreground)))]')
  })

  it('lets the slider and the time go where the bar is short, and the longer time first', () => {
    expect(videoPlayerSliderClass).toContain('[@container(min-width:9rem)]:block')
    expect(videoPlayerTimeVariants()).toContain('[@container(min-width:17rem)]:block')
    expect(videoPlayerTimeVariants({ hours: 'true' })).toContain('[@container(min-width:19rem)]:block')
  })

  it('gives way below the width of its size', () => {
    expect(playerVariants({ size: 'md' })).toBe(playerVariants().replace('w-full', 'w-full max-w-2xl'))
  })

  it('has an icon for every step', () => {
    for (const icon of ['play', 'pause', 'replay', 'sound', 'muted', 'empty', 'error'] as const) {
      expect(videoPlayerIcons[icon].fill.length + videoPlayerIcons[icon].stroke.length).toBeGreaterThan(0)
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
