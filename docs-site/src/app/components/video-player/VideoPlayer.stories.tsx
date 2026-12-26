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
      <VideoPlayer src={sampleClip} poster={nightPoster} className="aspect-[21/9] self-start" aria-label="Wide" />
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
