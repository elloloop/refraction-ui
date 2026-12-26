import * as React from 'react'
import { ImageViewer, type ImageViewerProps } from '@refraction-ui/react-image-viewer'
import { IconButton } from '@refraction-ui/react-icon-button'
import { DownloadIcon, IMAGES, ImageViewerExamples } from './examples'

// Curated from the docs-site examples (real props/content).
const meta = { title: 'Overlays/ImageViewer' }
export default meta

export const Basic = { render: () => <ImageViewerExamples section="basic" /> }
export const Gallery = { render: () => <ImageViewerExamples section="gallery" /> }
export const Localised = { render: () => <ImageViewerExamples section="localised" /> }

/** An open viewer laid over a box of the page instead of over the window, so that several can be seen at once. */
function InPlace({ width = '100%', height, style, ...props }: ImageViewerProps & { width?: number | string; height: number }) {
  const room = React.useRef<HTMLDivElement>(null)
  const [place, setPlace] = React.useState<React.CSSProperties>()
  React.useLayoutEffect(() => {
    const measure = () => {
      const box = room.current!.getBoundingClientRect()
      setPlace({
        position: 'absolute',
        width: box.width,
        height: box.height,
        marginTop: box.top + window.scrollY,
        marginLeft: box.left + window.scrollX,
      })
    }
    measure()
    const observer = new ResizeObserver(measure)
    observer.observe(document.body)
    return () => observer.disconnect()
  }, [])
  return (
    <div ref={room} style={{ width, maxWidth: '100%', height }}>
      {place ? <ImageViewer open style={{ ...place, ...style }} {...props} /> : null}
    </div>
  )
}

const BROKEN = [{ src: 'data:image/png;base64,', alt: 'The harbour on Sunday morning' }, ...IMAGES.slice(1)]

/** In the middle of a set, at its start with an action, narrow with a long caption, one that did not load, and a small image alone. */
export const Everything = {
  render: () => (
    <div className="space-y-6">
      <InPlace height={520} images={IMAGES} defaultIndex={1} />
      <div className="flex flex-wrap gap-6">
        <InPlace
          width={320}
          height={480}
          images={[
            {
              ...IMAGES[0],
              caption:
                'Sunrise from the cabin after a night of rain, with the lamp still lit from the evening before and the first smoke above the roof.',
            },
            ...IMAGES.slice(1),
          ]}
          actions={<IconButton variant="ghost" icon={<DownloadIcon />} label="Download" />}
        />
        <InPlace width={320} height={480} images={BROKEN} />
        <InPlace width={320} height={480} images={[{ ...IMAGES[2], caption: undefined, width: 160, height: 100 }]} />
      </div>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded = {
  render: () => (
    <InPlace
      height={480}
      images={IMAGES}
      defaultIndex={2}
      style={{
        '--rfr-image-viewer-bg': 'hsl(var(--primary))',
        '--rfr-image-viewer-bar-bg': 'hsl(var(--card))',
        '--rfr-image-viewer-bar-padding-x': '1rem',
        '--rfr-image-viewer-bar-padding-y': '0.75rem',
        '--rfr-image-viewer-border': 'transparent',
        '--rfr-image-viewer-caption-font-size': '1rem',
        '--rfr-image-viewer-caption-padding-y': '1.25rem',
        '--rfr-image-viewer-nav-bg': 'hsl(var(--card))',
        '--rfr-image-viewer-nav-radius': '9999px',
        '--rfr-image-viewer-nav-shadow': 'var(--shadow-lg)',
        '--rfr-icon-button-radius': '9999px',
      } as React.CSSProperties}
    />
  ),
}
