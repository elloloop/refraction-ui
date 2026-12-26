import { MascotExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const mascotProps = [
  { name: 'mood', type: "'happy' | 'think' | 'wave'", default: "'happy'", description: 'Its face, its pose and its colours.' },
  { name: 'animation', type: "'none' | 'bounce' | 'float'", default: "'none'", description: 'How it moves: it stands still, jumps or floats.' },
  { name: 'size', type: "'sm' | 'md' | 'lg' | 'xl'", default: "'md'", description: '96, 144, 192 or 256 pixels wide. The height follows, and it is never wider than its container.' },
  { name: 'animate', type: 'boolean', default: 'true', description: 'Whether it moves, sways, waves and blinks, where the three below do not say otherwise.' },
  { name: 'animateBobbing', type: 'boolean', description: 'Whether it jumps or floats, as `animation` says. Left out, it is `animate`.' },
  { name: 'animateBlinking', type: 'boolean', description: 'Whether it blinks. Left out, it is `animate`.' },
  { name: 'animateSprout', type: 'boolean', description: 'Whether the sprout sways while it jumps or floats. Left out, it is `animate`.' },
  { name: 'aria-label', type: 'string', description: 'What a screen reader says. Left out, it is the mood, in English.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes.' },
]

const usageCode = `import { Mascot } from '@refraction-ui/react'

export function NothingToReview() {
  return (
    <div className="flex flex-col items-center gap-4">
      <Mascot mood="wave" animation="float" aria-label="A turtle that waves" />
      <p>You have seen everything there is.</p>
    </div>
  )
}`

const astroUsageCode = `---
import { Mascot } from '@refraction-ui/astro'
---

<div class="flex flex-col items-center gap-4">
  <Mascot mood="wave" animation="float" aria-label="A turtle that waves" />
  <p>You have seen everything there is.</p>
</div>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-mascot-shell-bg: hsl(var(--primary));
  --rfr-mascot-shell-rim-bg: color-mix(in srgb, hsl(var(--primary)), black 30%);
  --rfr-mascot-scute-bg: color-mix(in srgb, hsl(var(--primary)), white 45%);
  --rfr-mascot-scute-alt-bg: color-mix(in srgb, hsl(var(--primary)), white 25%);
}`

export default function MascotPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Mascot</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A small drawn turtle for the moments with nothing else to look at: an empty list, a greeting, a goal that is
          reached. One is enough for a screen.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">Three moods, each with a face, a pose and colours of its own.</p>
        <MascotExamples section="moods" />
      </section>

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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Animations</h2>
        <p className="text-sm text-muted-foreground">
          It blinks now and then, and stands still otherwise unless it is told to float or to jump. Motion that never ends
          draws the eye away from the words beside it, so keep it for a screen with little to read. For somebody who asked
          for less motion nothing moves.
        </p>
        <MascotExamples section="animations" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sizes</h2>
        <MascotExamples section="sizes" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Its colours are its character and stay the same in every theme. Each part takes a colour of yours, which then
          holds in every mood; widths, outlines and pace are custom properties too.{' '}
          <code className="text-xs bg-muted px-1 rounded">mascotTokens</code> lists them all.
        </p>
        <MascotExamples section="brand" />
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={mascotProps} />
      </section>
    </div>
  )
}
