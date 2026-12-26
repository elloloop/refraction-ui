import { SlideViewerExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const slideProps = [
  { name: 'slides', type: 'SlideData[]', description: 'The deck: `{ id, type, content }`. The type is `lesson`, `quiz`, `exercise`, `intro` or `summary`. The content is HTML, and has to be HTML you trust.' },
  { name: 'initialSlide', type: 'number', default: '0', description: 'The first slide shown, counted from 0.' },
  { name: 'onSlideChange', type: '(index: number) => void', description: 'Called with the slide that was gone to. In Astro, listen for `slidechange` on the viewer: `event.detail.index`.' },
  { name: 'onComplete', type: '() => void', description: 'Called when Complete is pressed on the last slide. In Astro, listen for `complete`.' },
  { name: 'renderSlide', type: '(slide: SlideData, index: number) => ReactNode', description: 'Draws a slide in your own way instead of from its HTML. React only.' },
  { name: 'size', type: "'compact' | 'default' | 'full'", default: "'default'", description: 'How wide it gets at most: 672 px, 896 px, or all the room there is. It fills the height it is given.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes.' },
]
const usageCode = `import { SlideViewer, type SlideData } from '@refraction-ui/react'

const slides: SlideData[] = [
  { id: 'intro', type: 'intro', content: '<h2>Photosynthesis</h2><p>How a leaf makes sugar out of light.</p>' },
  { id: 'quiz', type: 'quiz', content: '<h2>Which gas does the leaf give off?</h2>' },
]

export function Lesson({ onDone }: { onDone: () => void }) {
  return (
    <div className="h-80 max-w-lg">
      <SlideViewer slides={slides} onComplete={onDone} />
    </div>
  )
}`

const astroUsageCode = `---
import { SlideViewer } from '@refraction-ui/astro'

const slides = [
  { id: 'intro', type: 'intro', content: '<h2>Photosynthesis</h2><p>How a leaf makes sugar out of light.</p>' },
  { id: 'quiz', type: 'quiz', content: '<h2>Which gas does the leaf give off?</h2>' },
]
---

<div class="h-80 max-w-lg">
  <SlideViewer data-lesson slides={slides} />
</div>

<script>
  document.querySelector('[data-lesson]')?.addEventListener('complete', () => {
    location.href = '/lessons'
  })
</script>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-slide-viewer-radius: 1.25rem;
  --rfr-slide-viewer-padding-x: 2rem;
  --rfr-slide-viewer-progress-height: 0.5rem;
  --rfr-slide-viewer-progress-bg: hsl(var(--foreground));
  --rfr-slide-viewer-badge-radius: 4px;
}`

export default function SlideViewerPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Slide Viewer</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Shows a deck one slide at a time, with how far you are, a bookmark, and buttons to go on and back.
        </p>
      </div>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">Go through the slides with the buttons or with the left and right arrow keys, which follow the reading direction.</p>
        <SlideViewerExamples section="basic" />
      </section>
      {/* Install */}
      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The surface, the room in it, the progress bar, the type badge and the bookmark are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded">slideViewerTokens</code> lists them all. The two buttons follow the properties of Button.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={slideProps} />
      </section>
    </div>
  )
}
