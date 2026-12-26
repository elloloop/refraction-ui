import type * as React from 'react'
import { VideoPlayer } from '@refraction-ui/react-video-player'
import { VideoPlayerExamples } from './examples'
import { dayPoster, nightPoster, sampleClip } from './sample-media'

const meta = { title: 'Calls & Media/VideoPlayer' }
export default meta

export const Basic = { render: () => <VideoPlayerExamples section="basic" /> }

export const Everything = {
  render: () => (
    <div className="grid grid-cols-3 gap-6">
      <VideoPlayer src={sampleClip} poster={dayPoster} aria-label="Light picture" />
      <VideoPlayer src={sampleClip} poster={nightPoster} muted aria-label="Dark picture, muted" />
      <VideoPlayer src={sampleClip} poster={dayPoster} controls={false} aria-label="Without controls" />
      <VideoPlayer src={sampleClip} aria-label="Without a poster" />
      <VideoPlayer />
      <VideoPlayer src="data:video/mp4," aria-label="Cannot be loaded" />
      <VideoPlayer src={sampleClip} poster={nightPoster} className="aspect-[21/9] self-start" aria-label="Wide" />
    </div>
  ),
}

/** The time goes first where the player is narrow, then the slider. */
export const Narrow = {
  render: () => (
    <div className="flex flex-wrap items-start gap-6">
      {['20rem', '15rem', '8rem', '6rem'].map((width) => (
        <div key={width} style={{ width }}>
          <VideoPlayer src={sampleClip} poster={dayPoster} aria-label={`${width} wide`} />
        </div>
      ))}
    </div>
  ),
}

export const RightToLeft = {
  render: () => (
    <div dir="rtl">
      <VideoPlayer size="md" src={sampleClip} poster={dayPoster} aria-label="Right to left" />
    </div>
  ),
}

export const Branded = {
  render: () => (
    <div
      className="grid grid-cols-2 gap-6"
      style={
        {
          '--rfr-video-player-radius': '0',
          '--rfr-video-player-control-radius': 'var(--button-radius)',
          '--rfr-video-player-control-bg': 'hsl(var(--primary))',
          '--rfr-video-player-control-bg-hover': 'hsl(var(--primary)/0.9)',
          '--rfr-video-player-control-fg': 'hsl(var(--primary-foreground))',
          '--rfr-video-player-control-border': 'transparent',
          '--rfr-video-player-control-shadow': 'none',
          '--rfr-video-player-control-size': '2.75rem',
          '--rfr-video-player-play-size': '5rem',
          '--rfr-video-player-bar-bg': 'hsl(var(--primary))',
          '--rfr-video-player-bar-border': 'transparent',
          '--rfr-video-player-bar-height': '3.25rem',
          '--rfr-video-player-bar-radius': '0',
          '--rfr-video-player-bar-button-fg': 'hsl(var(--primary-foreground))',
          '--rfr-video-player-time-fg': 'hsl(var(--primary-foreground))',
          '--rfr-slider-track-bg-filled': 'hsl(var(--primary-foreground))',
          '--rfr-slider-thumb-border': 'hsl(var(--primary-foreground))',
          '--rfr-slider-track-bg': 'hsl(var(--primary-foreground)/0.4)',
          '--rfr-video-player-bar-padding-x': '1.25rem',
          '--rfr-video-player-bar-padding-y': '1.25rem',
          '--rfr-video-player-shade-bg': 'transparent',
          '--rfr-video-player-empty-bg': 'hsl(var(--accent))',
          '--rfr-video-player-empty-fg': 'hsl(var(--accent-foreground))',
        } as React.CSSProperties
      }
    >
      <VideoPlayer src={sampleClip} poster={dayPoster} aria-label="Light picture" />
      <VideoPlayer src={sampleClip} poster={nightPoster} muted aria-label="Dark picture" />
      <VideoPlayer />
    </div>
  ),
}
