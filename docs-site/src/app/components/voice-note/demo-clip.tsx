'use client'

import * as React from 'react'
import { VoiceNote, type VoiceNoteProps } from '@refraction-ui/react-voice-note'

/*
 * The docs ship no audio files, so the demo synthesises a short "voice-like"
 * clip in the browser: a tone shaped into syllables, encoded as 16-bit PCM
 * WAV. Its peaks are measured from the same samples, the way an app would
 * pre-compute them on upload.
 */
const DEMO_SAMPLE_RATE = 8000
export const DEMO_SECONDS = 12
const DEMO_TONE_HZ = 220
const DEMO_GAIN = 0.6
const WAV_HEADER_BYTES = 44
const PCM_BYTES_PER_SAMPLE = 2
const PCM_MAX = 0x7fff

/** How loud each syllable is, in four sentences with a breath after each. */
const SYLLABLES = [
  0.35, 0.7, 0.95, 0.6, 0.3, 0.8, 0.55, 0.9, 0.4, 0.18, 0.05,
  0.3, 0.65, 1, 0.75, 0.45, 0.85, 0.35, 0.6, 0.38, 0.12, 0.04,
  0.5, 0.9, 0.7, 0.35, 0.55, 0.8, 0.5, 0.95, 0.65, 0.3, 0.7, 0.42, 0.14, 0.04,
  0.28, 0.55, 0.4, 0.75, 1, 0.8, 0.5, 0.62, 0.3, 0.48, 0.22, 0.06,
  0.6, 0.85, 0.5, 0.7, 0.35, 0.9, 0.6, 0.42, 0.55, 0.3, 0.4, 0.2, 0.1, 0.04,
]

/** The loudness at a time: each syllable swells and fades. */
function envelope(t: number): number {
  const place = (t / DEMO_SECONDS) * SYLLABLES.length
  const loudness = SYLLABLES[Math.floor(place)] ?? 0
  return loudness * Math.sin(Math.PI * (place % 1))
}

function synthesise(seconds: number): Float32Array {
  const samples = new Float32Array(Math.round(seconds * DEMO_SAMPLE_RATE))
  for (let i = 0; i < samples.length; i += 1) {
    const t = i / DEMO_SAMPLE_RATE
    samples[i] = Math.sin(2 * Math.PI * DEMO_TONE_HZ * t) * envelope(t) * DEMO_GAIN
  }
  return samples
}

/** One peak for each syllable; the loudest is 1. */
function measurePeaks(samples: Float32Array): number[] {
  const window = Math.floor(samples.length / SYLLABLES.length)
  const peaks = SYLLABLES.map((_, bar) =>
    samples.subarray(bar * window, (bar + 1) * window).reduce((peak, sample) => Math.max(peak, Math.abs(sample)), 0),
  )
  const loudest = Math.max(...peaks)
  return peaks.map((peak) => peak / loudest)
}

function encodeWav(samples: Float32Array): Blob {
  const dataBytes = samples.length * PCM_BYTES_PER_SAMPLE
  const view = new DataView(new ArrayBuffer(WAV_HEADER_BYTES + dataBytes))
  const writeText = (offset: number, text: string) => {
    for (let i = 0; i < text.length; i += 1) view.setUint8(offset + i, text.charCodeAt(i))
  }
  writeText(0, 'RIFF')
  view.setUint32(4, WAV_HEADER_BYTES - 8 + dataBytes, true)
  writeText(8, 'WAVE')
  writeText(12, 'fmt ')
  view.setUint32(16, 16, true) // fmt chunk size
  view.setUint16(20, 1, true) // PCM
  view.setUint16(22, 1, true) // mono
  view.setUint32(24, DEMO_SAMPLE_RATE, true)
  view.setUint32(28, DEMO_SAMPLE_RATE * PCM_BYTES_PER_SAMPLE, true)
  view.setUint16(32, PCM_BYTES_PER_SAMPLE, true)
  view.setUint16(34, PCM_BYTES_PER_SAMPLE * 8, true)
  writeText(36, 'data')
  view.setUint32(40, dataBytes, true)
  samples.forEach((sample, i) => {
    view.setInt16(WAV_HEADER_BYTES + i * PCM_BYTES_PER_SAMPLE, Math.round(sample * PCM_MAX), true)
  })
  return new Blob([view], { type: 'audio/wav' })
}

interface DemoClip {
  src: string
  /** How loud each syllable is, for the waveform. */
  bars: number[]
}

/** Build the clip after mount (Blob URLs are browser-only) and revoke it on unmount. */
export function useDemoClip(): DemoClip | null {
  const [clip, setClip] = React.useState<DemoClip | null>(null)
  React.useEffect(() => {
    const samples = synthesise(DEMO_SECONDS)
    const src = URL.createObjectURL(encodeWav(samples))
    setClip({ src, bars: measurePeaks(samples) })
    return () => URL.revokeObjectURL(src)
  }, [])
  return clip
}

type DemoVoiceNoteProps = Omit<VoiceNoteProps, 'src' | 'samples' | 'peaks' | 'duration'> & {
  /** Where the note stands, in seconds, as if someone had paused it there. */
  startAt?: number
}

/** A voice note with the demo clip; it keeps its room free while the clip is made. */
export function DemoVoiceNote({ startAt = 0, ...props }: DemoVoiceNoteProps) {
  const clip = useDemoClip()
  const box = React.useRef<HTMLDivElement>(null)

  React.useEffect(() => {
    const audio = box.current?.querySelector('audio')
    if (!clip || !audio || startAt === 0) return
    const seek = () => {
      audio.currentTime = startAt
    }
    if (audio.readyState > 0) seek()
    else audio.addEventListener('loadedmetadata', seek, { once: true })
    return () => audio.removeEventListener('loadedmetadata', seek)
  }, [clip, startAt])

  return (
    <div ref={box} className="min-h-[4.875rem]">
      {clip && <VoiceNote src={clip.src} samples={clip.bars} duration={DEMO_SECONDS} {...props} />}
    </div>
  )
}
