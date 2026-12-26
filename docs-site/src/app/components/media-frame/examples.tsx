'use client'

import { MediaFrame, type MediaFrameLabelAlignment } from '@refraction-ui/react-media-frame'
import { Scenery, type Scene } from '../scenery'

interface MediaFrameExamplesProps {
  section: 'ratios' | 'fit' | 'tone' | 'corners'
}

const ALT: Record<Scene, string> = {
  dawn: 'Hills at dawn',
  sea: 'The sea under a low sun',
  forest: 'Wooded hills',
  night: 'Hills under the moon',
  dunes: 'Dunes in the evening',
}

/** A picture drawn in the page, so the examples load nothing. `fit` chooses whether it covers the frame or is shown whole. */
export function Artwork({ scene = 'dawn', fit = 'cover' }: { scene?: Scene; fit?: 'cover' | 'contain' }) {
  return (
    <div role="img" aria-label={ALT[scene]} className="absolute inset-0 grid place-items-center">
      <Scenery scene={scene} className={fit === 'cover' ? 'size-full' : 'aspect-[16/10] w-full'} />
    </div>
  )
}

const CORNERS: MediaFrameLabelAlignment[] = ['top-start', 'top-end', 'bottom-start', 'bottom-end']

export function MediaFrameExamples({ section }: MediaFrameExamplesProps) {
  if (section === 'ratios') {
    return (
      <div className="rounded-lg border border-border bg-card p-8">
        <div className="flex flex-wrap items-start justify-center gap-6">
          <MediaFrame aspectRatio="1:1" label="1080×1080 · PNG" className="w-40">
            <Artwork scene="sea" />
          </MediaFrame>
          <MediaFrame aspectRatio="16:9" label="1920×1080 · MP4" className="w-64">
            <Artwork />
          </MediaFrame>
          <MediaFrame
            aspectRatio="9:16"
            label="00:09"
            labelAlignment="bottom-end"
            className="w-28"
          >
            <Artwork scene="dunes" />
          </MediaFrame>
        </div>
      </div>
    )
  }

  if (section === 'fit') {
    return (
      <div className="rounded-lg border border-border bg-card p-8">
        <div className="flex flex-wrap items-start justify-center gap-6">
          <figure className="space-y-2">
            <MediaFrame aspectRatio="4:5" label="object-cover" className="w-40">
              <Artwork fit="cover" />
            </MediaFrame>
            <figcaption className="max-w-40 text-xs text-muted-foreground">Fills the frame, its sides cut off</figcaption>
          </figure>
          <figure className="space-y-2">
            <MediaFrame aspectRatio="4:5" label="object-contain" className="w-40">
              <Artwork fit="contain" />
            </MediaFrame>
            <figcaption className="max-w-40 text-xs text-muted-foreground">Shown whole, on the frame’s surface</figcaption>
          </figure>
        </div>
      </div>
    )
  }

  if (section === 'tone') {
    return (
      <div className="rounded-lg border border-border bg-card p-8">
        <div className="flex flex-wrap items-start justify-center gap-6">
          <MediaFrame aspectRatio="16:9" label="Rendering…" className="w-56" />
          <MediaFrame
            aspectRatio="16:9"
            tone="tertiary"
            label="Rendering…"
            className="w-56"
          />
        </div>
      </div>
    )
  }

  if (section === 'corners') {
    return (
      <div className="rounded-lg border border-border bg-card p-8">
        <div className="grid grid-cols-2 gap-4 sm:grid-cols-4">
          {CORNERS.map((corner) => (
            <MediaFrame key={corner} aspectRatio="4:3" label={corner} labelAlignment={corner}>
              <Artwork />
            </MediaFrame>
          ))}
        </div>
      </div>
    )
  }

  return null
}
