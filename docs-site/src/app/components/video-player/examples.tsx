'use client'

import type * as React from 'react'
import { VideoPlayer } from '@refraction-ui/react-video-player'
import { dayPoster, nightPoster, sampleClip } from './sample-media'

interface VideoPlayerExamplesProps {
  section: 'basic' | 'pictures' | 'empty' | 'branded'
}

const brand = {
  '--rfr-video-player-radius': '0px',
  '--rfr-video-player-control-bg': 'hsl(var(--primary))',
  '--rfr-video-player-control-bg-hover': 'hsl(var(--primary) / 0.9)',
  '--rfr-video-player-control-fg': 'hsl(var(--primary-foreground))',
  '--rfr-video-player-control-border': 'transparent',
  '--rfr-video-player-control-radius': 'var(--button-radius)',
  '--rfr-video-player-play-size': '5rem',
} as React.CSSProperties

export function VideoPlayerExamples({ section }: VideoPlayerExamplesProps) {
  if (section === 'basic') {
    return (
      <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8">
        <VideoPlayer className="mx-auto max-w-2xl" src={sampleClip} poster={dayPoster} aria-label="Hills by day" />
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
        <VideoPlayer className="mx-auto max-w-md" src={sampleClip} poster={dayPoster} aria-label="Hills by day, branded" />
      </div>
    )
  }
  return (
    <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8">
      <VideoPlayer className="mx-auto max-w-md" aria-label="A video to come" />
    </div>
  )
}
