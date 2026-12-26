import { PinnedBarExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'text-xs bg-muted px-1 rounded'

const pinnedBarProps = [
  {
    name: 'items',
    type: 'PinnedBarItem[]',
    description:
      'The pinned messages in order, each with an `id` that stays the same, an `author` and a `snippet`. With none, there is no bar.',
  },
  {
    name: 'index',
    type: 'number',
    description: 'Which pin is shown, when you keep it yourself. A number past the end shows the last one.',
  },
  {
    name: 'defaultIndex',
    type: 'number',
    default: '0',
    description:
      'Which pin is shown first, when the bar keeps it. It stays on that pin when others are added or removed.',
  },
  {
    name: 'onIndexChange',
    type: '(index: number) => void',
    description: 'Called with the new index when previous or next is pressed.',
  },
  {
    name: 'onOpen',
    type: '(item: PinnedBarItem) => void',
    description:
      'Called when the message is pressed, to jump to it. Without it the message is plain text.',
  },
  {
    name: 'onOpenList',
    type: '() => void',
    description: 'Shows the "Show all pinned messages" button.',
  },
  {
    name: 'onUnpin',
    type: '(item: PinnedBarItem) => void',
    description: 'Shows the unpin button, and is called with the pin on show. Take it out of `items` yourself.',
  },
  {
    name: 'collapsed',
    type: 'boolean',
    description: 'Whether the bar is collapsed, when you keep it yourself.',
  },
  {
    name: 'defaultCollapsed',
    type: 'boolean',
    default: 'false',
    description: 'Starts collapsed, when the bar keeps it.',
  },
  {
    name: 'onCollapsedChange',
    type: '(collapsed: boolean) => void',
    description: 'Called when the bar is collapsed or opened.',
  },
  {
    name: 'labels',
    type: 'Partial<PinnedBarLabels>',
    description:
      'Override any string: `region`, `previous`, `next`, `openList`, `unpin`, `collapse`, `expand`, and the functions `position(current, total)` ("2 of 5"), `collapsedSummary(total)` and `announcement(item, position)`.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes for the root. Other `div` attributes are forwarded too.',
  },
]

const usageCode = `import { PinnedBar } from '@refraction-ui/react'

const pins = [
  { id: 'p1', author: 'Ada Lovelace', snippet: 'Standup moves to 10:30 from Monday. The invite is updated.' },
  { id: 'p2', author: 'Alan Turing', snippet: 'Migration plan for the auth service is ready for review.' },
]

export function ChannelPins({ goToMessage, openPins }) {
  return <PinnedBar items={pins} onOpen={(pin) => goToMessage(pin.id)} onOpenList={openPins} />
}`

const brandCode = `/* Once for the whole app, or on any element around the bar. */
:root {
  --rfr-pinned-bar-bg: hsl(var(--primary-soft));
  --rfr-pinned-bar-accent-border-width: 4px;
  --rfr-pinned-bar-icon-fg: hsl(var(--primary-text));
  --rfr-pinned-bar-bg-hover: hsl(var(--primary) / 0.12);
  --rfr-pinned-bar-fg-hover: hsl(var(--primary-soft-foreground));
  --rfr-pinned-bar-text-font-size: 0.8125rem;
}`

const controlledCode = `import { useState } from 'react'
import { PinnedBar, locatePinnedBarIndex } from '@refraction-ui/react'

export function ChannelPins({ initialPins }) {
  const [pins, setPins] = useState(initialPins)
  const [index, setIndex] = useState(initialPins.length - 1)

  return (
    <PinnedBar
      items={pins}
      index={index}
      onIndexChange={setIndex}
      onUnpin={(pin) => {
        const remaining = pins.filter((p) => p.id !== pin.id)
        setPins(remaining)
        setIndex(Math.max(locatePinnedBarIndex(remaining, { id: pin.id, index }), 0))
      }}
    />
  )
}`

export default function PinnedBarPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Pinned Bar</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          The strip above a conversation that keeps its pinned messages one click away. It shows one pin at a
          time, who wrote it and its first line, with buttons to step through the others.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic</h2>
        <p className="text-sm text-muted-foreground">
          Next on the last pin goes back to the first. Pressing the message calls{' '}
          <code className={code}>onOpen</code>, so you can jump to it, and the list button calls{' '}
          <code className={code}>onOpenList</code>. Where they would leave the message too little room, the
          buttons go under it.
        </p>
        <PinnedBarExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Unpin</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>onUnpin</code> hands you the current pin; remove it from{' '}
          <code className={code}>items</code>. This example starts on the last pin: unpinning it
          moves to the new last pin rather than jumping back to the first.
        </p>
        <PinnedBarExamples section="unpin" />
        <p className="text-sm text-muted-foreground">
          The bar does this by itself while it keeps the index. When you keep it, in{' '}
          <code className={code}>index</code>, let <code className={code}>locatePinnedBarIndex</code> find the
          place.
        </p>
        <CodeBlock frameworks={{ react: controlledCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Collapsed</h2>
        <p className="text-sm text-muted-foreground">
          Collapsed, the bar shows only how many pins there are. Keep the state yourself with{' '}
          <code className={code}>collapsed</code> and <code className={code}>onCollapsedChange</code>, or say
          how it starts with <code className={code}>defaultCollapsed</code>.
        </p>
        <PinnedBarExamples section="collapsed" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Single pin</h2>
        <p className="text-sm text-muted-foreground">
          With one pin there is nothing to step through, so there are no previous and next buttons.
        </p>
        <PinnedBarExamples section="single" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Your own words</h2>
        <p className="text-sm text-muted-foreground">
          Every word comes from <code className={code}>labels</code>: the names of the buttons, the way the
          position is written and what a screen reader says.
        </p>
        <PinnedBarExamples section="labels" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Every colour, corner, line, size and room is a custom property. What you do not set follows
          the theme. The controls follow <code className={code}>Button</code> and{' '}
          <code className={code}>IconButton</code>.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>
            The bar is a <code className={code}>role=&quot;region&quot;</code> landmark named
            &quot;Pinned messages&quot; (<code className={code}>labels.region</code>), so screen
            reader users can jump to it.
          </li>
          <li>
            When the current pin changes (previous / next, or the shown pin is removed) a polite{' '}
            <code className={code}>role=&quot;status&quot;</code> live region announces its
            position, author and snippet. Nothing is announced on first render. Long snippets are
            shortened in the announcement only.
          </li>
          <li>
            Every control is a native button reachable with Tab. Icon controls are{' '}
            <code className={code}>IconButton</code>s: named, with a tooltip and a 44 × 44 px hit
            area. Because navigation wraps, previous / next never become disabled, so focus stays
            on the button you pressed.
          </li>
          <li>
            The snippet button is described by the position text
            (<code className={code}>aria-describedby</code>) and has a 44 px minimum height. The
            snippet truncates to one line visually but its full text stays available to assistive
            tech.
          </li>
          <li>
            The collapse toggle is a disclosure: <code className={code}>aria-expanded</code> and{' '}
            <code className={code}>aria-controls</code>, with the chevron direction and label
            changing too, so nothing rests on colour alone.
          </li>
          <li>
            Text grows with the reader&apos;s own text size, focus is always visible, and the only motion, a
            change of colour, stops under <code className={code}>prefers-reduced-motion</code>.
          </li>
        </ul>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={pinnedBarProps} />
      </section>
    </div>
  )
}
