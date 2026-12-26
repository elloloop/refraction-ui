import {
  imageViewerCaptionClass,
  imageViewerFigureClass,
  imageViewerFrameClass,
  imageViewerNavVariants,
} from '@refraction-ui/react-image-viewer'
import { IconButton } from '@refraction-ui/react-icon-button'
import { Scenery } from '../scenery'

const Chevron = ({ d }: { d: string }) => (
  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2} strokeLinecap="round" strokeLinejoin="round">
    <path d={d} />
  </svg>
)

/** What the components page shows for ImageViewer: its parts in place, so nothing covers the page. */
export default function Preview() {
  return (
    <figure className={`${imageViewerFigureClass} w-full max-w-72 overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border`}>
      <div className={`${imageViewerFrameClass} w-full`}>
        <Scenery scene="night" className="h-36 w-full" />
        <div className={imageViewerNavVariants({ side: 'start' })}>
          <IconButton size="xs" variant="ghost" icon={<Chevron d="m15 18-6-6 6-6" />} label="Previous image" />
        </div>
        <div className={imageViewerNavVariants({ side: 'end' })}>
          <IconButton size="xs" variant="ghost" icon={<Chevron d="m9 18 6-6-6-6" />} label="Next image" />
        </div>
      </div>
      <figcaption className={imageViewerCaptionClass}>Full moon over the hills, 3 of 12</figcaption>
    </figure>
  )
}
