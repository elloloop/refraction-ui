import { LiveCursorsExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'rounded-sm bg-muted px-1 font-mono text-xs'

const liveCursorsProps = [
  { name: 'cursors', type: 'CursorData[]', description: 'One entry for each person, with what the next table lists.' },
  { name: 'className', type: 'string', description: 'Classes for the layer the cursors are in.' },
]

const cursorProps = [
  { name: 'id', type: 'string', description: 'Required. Stays the same for a person, so their cursor glides to its next place.' },
  { name: 'name', type: 'string', description: 'Required. Shown beside the arrow.' },
  { name: 'x', type: 'number', description: 'Required. Pixels from the left edge to the tip of the arrow.' },
  { name: 'y', type: 'number', description: 'Required. Pixels from the top edge to the tip of the arrow.' },
  {
    name: 'color',
    type: 'string',
    default: 'one that is free',
    description: 'Color of the arrow and the name, as hex. The text on it turns black or white, whichever reads better.',
  },
]

const usageCode = `import type { ReactNode } from 'react'
import { LiveCursors } from '@refraction-ui/react'

const cursors = [
  { id: 'maya', name: 'Maya', x: 252, y: 34 },
  { id: 'kwame', name: 'Kwame', x: 156, y: 214 },
  { id: 'camille', name: 'Camille', x: 560, y: 148 },
]

export function SharedPage({ children }: { children: ReactNode }) {
  return (
    <div className="relative">
      {children}
      <LiveCursors cursors={cursors} />
    </div>
  )
}`

const astroCode = `---
import { LiveCursors } from '@refraction-ui/astro'

const cursors = [
  { id: 'maya', name: 'Maya', x: 252, y: 34 },
  { id: 'kwame', name: 'Kwame', x: 156, y: 214 },
  { id: 'camille', name: 'Camille', x: 560, y: 148 },
]
---

<div class="relative">
  <slot />
  <LiveCursors cursors={cursors} />
</div>`

const colorCode = `import { assignCursorColor, LiveCursors, type CursorData } from '@refraction-ui/react'

export function Cursors({ people }: { people: CursorData[] }) {
  return (
    <LiveCursors
      cursors={people.map((person) => ({ ...person, color: assignCursorColor(person.id) }))}
    />
  )
}`

const brandCode = `/* Once for the whole app, or on any element around some cursors. */
:root {
  --rfr-live-cursors-radius: 0px;
  --rfr-live-cursors-padding-x: 0.75rem;
  --rfr-live-cursors-font-weight: 700;
  --rfr-live-cursors-size: 1.75rem;
  --rfr-live-cursors-shadow: none;
}`

export default function LiveCursorsPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Live Cursors</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Shows where everybody else is on a shared page or board: an arrow for each person, in a color of their own, with
          their name beside it.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">On a shared page</h2>
        <p className="text-sm text-muted-foreground">
          The cursors lie over the whole page and let every click through to what is under them.
        </p>
        <LiveCursorsExamples section="labeled" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          Put it last in a box with <code className={code}>position: relative</code>. The Astro version draws the cursors
          once, with the page.
        </p>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Moving</h2>
        <p className="text-sm text-muted-foreground">
          Send new places as often as you like: each cursor glides to the next one. For people who asked for less motion
          it goes there at once.
        </p>
        <LiveCursorsExamples section="canvas" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Colors</h2>
        <p className="text-sm text-muted-foreground">
          There are eight colors. Everybody gets one that is free and keeps it while others come and go; from the ninth
          person on, two share one. For the same color on every screen, set <code className={code}>color</code>{' '}
          yourself, or take it from <code className={code}>assignCursorColor</code>, which always answers the same for the
          same <code className={code}>id</code>. Two people may then share one sooner.
        </p>
        <LiveCursorsExamples section="color-assignment" />
        <CodeBlock code={colorCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <p className="text-sm text-muted-foreground">
          Screen readers skip the cursors, which never stand still. Say who is here in another place as well, such as a
          row of avatars.
        </p>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The name, corners, room, arrow and how fast a cursor glides are custom properties; the color stays the
          person’s own. Each one left out follows the theme;{' '}
          <code className={code}>liveCursorsTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">LiveCursors props</h2>
        <PropsTable props={liveCursorsProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">CursorData</h2>
        <PropsTable props={cursorProps} />
      </section>
    </div>
  )
}
