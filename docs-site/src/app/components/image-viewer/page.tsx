import { ImageViewerExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'text-xs bg-muted px-1 rounded-sm'

const imageViewerProps = [
  {
    name: 'images',
    type: 'ImageViewerImage[]',
    description:
      'The pictures: each has a `src`, an `alt`, and an optional `caption`. With its own `width` and `height` in pixels, its place is right before it has loaded.',
  },
  { name: 'index', type: 'number', description: 'The picture shown, counted from 0, when your code keeps track of it.' },
  { name: 'defaultIndex', type: 'number', default: '0', description: 'The picture shown first, when the viewer keeps track itself.' },
  {
    name: 'onIndexChange',
    type: '(index: number) => void',
    description: 'Called when the reader goes to another picture.',
  },
  { name: 'open', type: 'boolean', description: 'Whether the viewer is open, when your code keeps track of it.' },
  { name: 'defaultOpen', type: 'boolean', default: 'false', description: 'Whether it starts open, when the viewer keeps track itself.' },
  {
    name: 'onOpenChange',
    type: '(open: boolean) => void',
    description: 'Called when the viewer opens or closes.',
  },
  {
    name: 'trigger',
    type: 'React.ReactElement',
    description:
      'A button that opens the viewer. A component of your own has to pass its ref and its props on to that button.',
  },
  {
    name: 'loop',
    type: 'boolean',
    default: 'false',
    description: 'After the last picture comes the first again. Without it, next stops at the last one.',
  },
  {
    name: 'actions',
    type: 'React.ReactNode | ((image: ImageViewerImage, index: number) => React.ReactNode)',
    description: 'Buttons of your own in the bar, such as Download. A function gets the picture shown.',
  },
  {
    name: 'labels',
    type: 'Partial<ImageViewerLabels>',
    description:
      'Your own words, or another language: `dialog`, `close`, `zoomIn`, `zoomOut`, `resetZoom`, `previous`, `next`, `position(index, count)`, `zoom(percent)`.',
  },
  { name: 'className', type: 'string', description: 'Classes for the viewer.' },
]

const usageCode = `import { useState } from 'react'
import { IconButton, ImageViewer } from '@refraction-ui/react'
import { ExternalLink } from 'lucide-react'

const images = [
  { src: '/photos/sunrise.jpg', alt: 'A cabin at sunrise', caption: 'Sunrise from the cabin' },
  { src: '/photos/harbour.jpg', alt: 'A sailing boat in the bay', caption: 'The Margaret crossing the bay' },
]

export function Photos() {
  const [open, setOpen] = useState(false)
  const [index, setIndex] = useState(0)

  return (
    <>
      {images.map((image, i) => (
        <button
          key={image.src}
          type="button"
          onClick={() => {
            setIndex(i)
            setOpen(true)
          }}
        >
          <img src={image.src} alt={image.alt} width={160} />
        </button>
      ))}
      <ImageViewer
        images={images}
        open={open}
        onOpenChange={setOpen}
        index={index}
        onIndexChange={setIndex}
        actions={(image) => (
          <IconButton
            icon={<ExternalLink />}
            label="Open original"
            onClick={() => window.open(image.src)}
          />
        )}
      />
    </>
  )
}`

const brandCode = `/* Once for the whole app. */
:root {
  --rfr-image-viewer-bg: #101014;
  --rfr-image-viewer-border: transparent;
  --rfr-image-viewer-caption-font-size: 1rem;
  --rfr-image-viewer-nav-radius: 9999px;
}`

export default function ImageViewerPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Image Viewer</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Opens a picture over the whole page, to look at it closely. Zoom in up to eight times with the wheel, two
          fingers, the keyboard or a double-click, drag it around, and go on to the next one.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A picture in a message</h2>
        <p className="text-sm text-muted-foreground">
          The small picture is the <code className={code}>trigger</code>. Double-click the large one to zoom in where
          you clicked, and once more to see all of it again.
        </p>
        <ImageViewerExamples section="basic" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Several pictures</h2>
        <p className="text-sm text-muted-foreground">
          Your code says which picture is <code className={code}>open</code>, so any of them can start the set. The
          buttons in <code className={code}>actions</code> are your own, here Download and Open original.
        </p>
        <ImageViewerExamples section="gallery" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Another language</h2>
        <p className="text-sm text-muted-foreground">
          Every word is yours to set with <code className={code}>labels</code>. With{' '}
          <code className={code}>loop</code> the last picture leads to the first again.
        </p>
        <ImageViewerExamples section="localised" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The bar, the stage, the caption and the previous and next buttons are custom properties. Each one left out
          follows the theme; <code className={code}>imageViewerTokens</code> lists them all. The viewer opens at the end
          of the page, so set them on <code className={code}>:root</code> or on the viewer itself through{' '}
          <code className={code}>style</code>.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Loading and broken images</h2>
        <p className="text-sm text-muted-foreground">
          A picture that takes a moment shows a turning ring. One that does not load shows its{' '}
          <code className={code}>alt</code> text instead, and you can still go on to the next.
        </p>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Keyboard and gestures</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>
            <code className={code}>+</code> / <code className={code}>=</code> zoom in,{' '}
            <code className={code}>-</code> zooms out, <code className={code}>0</code> resets.
            The zoom goes from 1× to 8×.
          </li>
          <li>
            The left and right arrow keys go to the other pictures, in the reading direction. Once you have zoomed in, all four move the
            picture instead.
          </li>
          <li>
            The wheel zooms where the pointer is, and two fingers zoom between them, on a trackpad or a screen.
            Drag to move the picture; it cannot leave the view.
          </li>
          <li>A double-click zooms to 2× and back. Esc closes the viewer.</li>
          <li>The browser&apos;s own shortcuts still work, and so does typing in a field among your actions.</li>
        </ul>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>
            The viewer is a dialog. The focus goes to its Close button, stays inside while it is open, and returns to
            the button that opened it.
          </li>
          <li>
            Every button has a name, a tooltip, and at least 44 × 44 pixels to press. One with nothing left to do,
            such as Next on the last picture, keeps the focus and says that it is off.
          </li>
          <li>
            A screen reader reads the picture&apos;s <code className={code}>alt</code> text, and the caption that
            belongs to it.
          </li>
          <li>
            It also hears which picture this is, &ldquo;Image 2 of 5&rdquo;, and each new zoom,
            &ldquo;Zoom 200%&rdquo;.
          </li>
          <li>
            For people who ask for less motion, the zoom jumps instead of gliding.
          </li>
        </ul>
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={imageViewerProps} />
      </section>
    </div>
  )
}
