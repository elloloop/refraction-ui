'use client'

import type * as React from 'react'
import { VideoPlayer } from '@refraction-ui/react-video-player'
import { dayPoster, nightPoster, sampleClip } from './sample-media'

interface VideoPlayerExamplesProps {
  section: 'basic' | 'pictures' | 'empty' | 'error' | 'branded'
}

const brand = {
  '--rfr-video-player-radius': '0px',
  '--rfr-video-player-control-bg': 'hsl(var(--primary))',
  '--rfr-video-player-control-bg-hover': 'hsl(var(--primary) / 0.9)',
  '--rfr-video-player-control-fg': 'hsl(var(--primary-foreground))',
  '--rfr-video-player-control-border': 'transparent',
  '--rfr-video-player-control-radius': 'var(--button-radius)',
  '--rfr-video-player-play-size': '5rem',
  '--rfr-video-player-bar-radius': '0px',
  '--rfr-slider-thumb-radius': '0px',
} as React.CSSProperties

export function VideoPlayerExamples({ section }: VideoPlayerExamplesProps) {
  if (section === 'basic') {
    return (
      <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8">
        <VideoPlayer size="md" className="mx-auto" src={sampleClip} poster={dayPoster} aria-label="Hills by day" />
      </div>
    )
  }
  if (section === 'pictures') {
    return (
      <div className="grid gap-4 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:grid-cols-2 sm:p-8">
        <VideoPlayer src={sampleClip} poster={dayPoster} aria-label="A light picture" />
        <VideoPlayer src={sampleClip} poster={nightPoster} muted aria-label="A dark picture" />
      </div>
    )
  }
  if (section === 'branded') {
    return (
      <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8" style={brand}>
        <VideoPlayer size="sm" className="mx-auto" src={sampleClip} poster={dayPoster} aria-label="Hills by day, branded" />
      </div>
    )
  }
  return (
    <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8">
      <VideoPlayer
        size="sm"
        className="mx-auto"
        src={section === 'error' ? 'data:video/mp4,' : undefined}
        aria-label={section === 'error' ? 'A video that fails' : 'A video to come'}
      />
    </div>
  )
}
