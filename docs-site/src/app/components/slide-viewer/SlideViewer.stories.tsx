import * as React from 'react'
import { SlideViewer } from '@refraction-ui/react-slide-viewer'
import { SlideViewerExamples } from './examples'
import { deck } from './sample-deck'

const meta = { title: 'Data Display/SlideViewer' }
export default meta

export const Basic = { render: () => <SlideViewerExamples section="basic" /> }

const long = [
  {
    id: 'long',
    type: 'lesson' as const,
    content: `<h1>A slide with more on it than the viewer has room for, and a heading that needs two lines</h1>${'<p>What does not fit scrolls between the header and the buttons, which stay where they are.</p>'.repeat(8)}`,
  },
  deck[1],
]

/** A bookmark is made by hand, so this makes one. */
function Bookmarked() {
  const box = React.useRef<HTMLDivElement>(null)
  React.useEffect(() => {
    box.current?.querySelector<HTMLButtonElement>('[aria-pressed="false"]')?.click()
  }, [])
  return (
    <div ref={box} className="h-60">
      <SlideViewer slides={deck} initialSlide={3} />
    </div>
  )
}

/** Every type and place in a deck, every size, a long slide, a bookmark, own content, one slide and none. */
export const Everything = {
  render: () => (
    <div className="grid gap-6">
      <div className="grid gap-6 md:grid-cols-2">
        {deck.map((slide, index) => (
          <div key={slide.id} className="h-72">
            <SlideViewer slides={deck} initialSlide={index} />
          </div>
        ))}
        <div className="h-72">
          <SlideViewer slides={long} />
        </div>
        <div className="h-60">
          <SlideViewer slides={deck.slice(0, 1)} />
        </div>
        <div className="h-60">
          <SlideViewer slides={[]} />
        </div>
        <Bookmarked />
      </div>
      <SlideViewer
        size="compact"
        slides={deck}
        initialSlide={2}
        renderSlide={(slide, index) => (
          <p className="text-sm text-muted-foreground">
            Own content for slide {index + 1}, a {slide.type}, in the compact size.
          </p>
        )}
      />
      <SlideViewer size="full" slides={deck} initialSlide={4} />
      <div className="w-60">
        <SlideViewer slides={deck} initialSlide={3} />
      </div>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="h-80 max-w-lg"
      style={{
        '--rfr-slide-viewer-radius': '1.25rem',
        '--rfr-slide-viewer-shadow': 'var(--shadow-lg)',
        '--rfr-slide-viewer-border': 'transparent',
        '--rfr-slide-viewer-padding-x': '2rem',
        '--rfr-slide-viewer-padding-y': '1rem',
        '--rfr-slide-viewer-progress-height': '0.5rem',
        '--rfr-slide-viewer-progress-bg': 'hsl(var(--foreground))',
        '--rfr-slide-viewer-badge-radius': '4px',
        '--rfr-slide-viewer-badge-lesson-bg': 'hsl(var(--foreground))',
        '--rfr-slide-viewer-badge-lesson-fg': 'hsl(var(--background))',
        '--rfr-button-radius': '9999px',
        '--rfr-button-bg': 'hsl(var(--foreground))',
        '--rfr-button-fg': 'hsl(var(--background))',
      } as React.CSSProperties}
    >
      <SlideViewer slides={deck} initialSlide={1} />
    </div>
  ),
}
