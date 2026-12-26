import { LiveCaptionsExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'rounded-sm bg-muted px-1 font-mono text-xs'

const liveCaptionsProps = [
  { name: 'cues', type: 'CaptionCue[]', description: 'Everything said so far, the oldest first. Only the last lines are shown.' },
  { name: 'maxLines', type: 'number', default: '2', description: 'How many of the last captions to show.' },
  {
    name: 'position',
    type: "'static' | 'absolute'",
    default: "'static'",
    description: '`absolute` lays the captions over the box around them, which needs `position: relative`.',
  },
  { name: 'className', type: 'string', description: 'Classes for the box, such as `inset-x-4 bottom-4` to place it.' },
]

const captionCueProps = [
  { name: 'id', type: 'string', description: 'Required. Keep it the same while the words of a caption still change.' },
  { name: 'text', type: 'string', description: 'Required. What was said.' },
  { name: 'speaker', type: 'string', description: 'Who said it, shown in front of the words.' },
  { name: 'final', type: 'boolean', description: '`false` while the person is still speaking: the line is softer and in italics.' },
]

const usageCode = `import { LiveCaptions } from '@refraction-ui/react'

const cues = [
  { id: '1', speaker: 'Mina', text: 'Is that the lighthouse?', final: true },
  { id: '2', speaker: 'Theo', text: 'No, that is the moon.', final: true },
]

export function Film() {
  return (
    <div className="relative">
      <video src="/film.mp4" className="w-full" />
      <LiveCaptions cues={cues} position="absolute" className="inset-x-4 bottom-4" />
    </div>
  )
}`

const astroCode = `---
import { LiveCaptions } from '@refraction-ui/astro'

const cues = [
  { id: '1', speaker: 'Mina', text: 'Is that the lighthouse?', final: true },
  { id: '2', speaker: 'Theo', text: 'No, that is the moon.', final: true },
]
---

<div class="relative">
  <video src="/film.mp4" class="w-full"></video>
  <LiveCaptions cues={cues} position="absolute" class="inset-x-4 bottom-4" />
</div>`

const brandCode = `/* Once for the whole app, or on any element around some captions. */
:root {
  --rfr-live-captions-bg: hsl(var(--foreground));
  --rfr-live-captions-fg: hsl(var(--background));
  --rfr-live-captions-speaker-fg: hsl(var(--background));
  --rfr-live-captions-interim-fg: hsl(var(--background)/0.75);
  --rfr-live-captions-radius: 0px;
  --rfr-live-captions-font-size: 1.125rem;
}`

export default function LiveCaptionsPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Live Captions</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          The words of a call or a film, as they are spoken. The last lines stay in view with the name of the speaker,
          and a line is softer while the person is still talking.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Over a film</h2>
        <p className="text-sm text-muted-foreground">
          Lay the captions over the picture and set how far they stay from its edges.
        </p>
        <LiveCaptionsExamples section="two-speakers" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          Add each new caption to the end of <code className={code}>cues</code>. The Astro version draws the captions it
          is given once, with the page.
        </p>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">While somebody speaks</h2>
        <p className="text-sm text-muted-foreground">
          Send the words heard so far with <code className={code}>final: false</code>, under the same{' '}
          <code className={code}>id</code> each time, and with <code className={code}>final: true</code> once they are
          certain.
        </p>
        <LiveCaptionsExamples section="interim" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">One line, no names</h2>
        <p className="text-sm text-muted-foreground">
          Leave out <code className={code}>speaker</code> and set <code className={code}>maxLines</code> to 1 for
          subtitles.
        </p>
        <LiveCaptionsExamples section="single-line" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <p className="text-sm text-muted-foreground">
          A screen reader reads each new caption when it is done with what it was saying. The box is on the page before
          the first words are, though it draws nothing yet, so none of them is missed.
        </p>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The surface, outline, corners, room and type are custom properties. Each one left out follows the theme;{' '}
          <code className={code}>liveCaptionsTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">LiveCaptions props</h2>
        <PropsTable props={liveCaptionsProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">CaptionCue</h2>
        <PropsTable props={captionCueProps} />
      </section>
    </div>
  )
}
