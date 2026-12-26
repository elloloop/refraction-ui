import type * as React from 'react'
import { MediaFrame } from '@refraction-ui/react-media-frame'
import { Artwork, MediaFrameExamples } from './examples'

const meta = { title: 'Data Display/MediaFrame' }
export default meta

export const Ratios = { render: () => <MediaFrameExamples section="ratios" /> }
export const FittingMedia = { render: () => <MediaFrameExamples section="fit" /> }
export const Tone = { render: () => <MediaFrameExamples section="tone" /> }
export const CaptionCorners = { render: () => <MediaFrameExamples section="corners" /> }

/** Both tones, empty and filled, every corner, no caption, a caption too long for its frame, and a tiny frame. */
export const Everything = {
  render: () => (
    <div className="flex flex-wrap items-start gap-4">
      {(['default', 'tertiary'] as const).map((tone) => (
        <div key={tone} className="flex flex-wrap items-start gap-4">
          <MediaFrame aspectRatio="16:9" tone={tone} className="w-48" />
          <MediaFrame aspectRatio="16:9" tone={tone} label="Rendering…" className="w-48" />
          {(['top-start', 'top-end', 'bottom-start', 'bottom-end'] as const).map((corner) => (
            <MediaFrame key={corner} aspectRatio="4:3" tone={tone} label={corner} labelAlignment={corner} className="w-40">
              <Artwork fit={corner === 'top-start' ? 'contain' : 'cover'} />
            </MediaFrame>
          ))}
          <MediaFrame aspectRatio="1:1" tone={tone} label="A caption that is wider than its frame" className="w-32">
            <Artwork />
          </MediaFrame>
          <MediaFrame aspectRatio="1:1" tone={tone} label="0:09" labelAlignment="bottom-end" className="w-14" />
        </div>
      ))}
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="flex flex-wrap items-start gap-4"
      style={{
        '--rfr-media-frame-radius': '1.25rem',
        '--rfr-media-frame-border': 'hsl(var(--primary))',
        '--rfr-media-frame-border-width': '2px',
        '--rfr-media-frame-label-bg': 'hsl(var(--primary))',
        '--rfr-media-frame-label-fg': 'hsl(var(--primary-foreground))',
        '--rfr-media-frame-label-radius': 'var(--radius-pill,9999px)',
        '--rfr-media-frame-label-font-size': '0.75rem',
      } as React.CSSProperties}
    >
      <MediaFrame aspectRatio="16:9" label="1920×1080" className="w-64">
        <Artwork />
      </MediaFrame>
      <MediaFrame aspectRatio="1:1" label="0:09" labelAlignment="bottom-end" className="w-36">
        <Artwork />
      </MediaFrame>
    </div>
  ),
}
