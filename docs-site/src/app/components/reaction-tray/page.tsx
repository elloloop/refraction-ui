import { ReactionTrayExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'text-xs bg-muted px-1 rounded'

const reactionTrayProps = [
  {
    name: 'options',
    type: 'ReactionTrayOption[]',
    description:
      'Every reaction in order, each with an `id`, a `glyph` to show, an emoji or your own picture, and a `label` that names it. `isActive` marks one that is yours.',
  },
  {
    name: 'onSelected',
    type: '(option: ReactionTrayOption) => void',
    description: 'Called with the reaction that was picked. Turn its `isActive` round to add it or take it back.',
  },
  {
    name: 'inlineCount',
    type: 'number',
    default: '6',
    description: 'How many show at first, or fewer in a narrow place. An arrow opens the rest; there is none when all of them fit.',
  },
  {
    name: 'initiallyExpanded',
    type: 'boolean',
    default: 'false',
    description: 'Starts with the rest open.',
  },
  {
    name: 'moreLabel',
    type: 'string',
    default: "'More reactions'",
    description: 'What the arrow is called while the rest is closed.',
  },
  {
    name: 'fewerLabel',
    type: 'string',
    default: "'Fewer reactions'",
    description: 'What the arrow is called while the rest is open.',
  },
  {
    name: 'cellSize',
    type: 'number',
    default: '44',
    description: 'Width and height of each place, in pixels. Never below 44. It grows with the text size a reader has set.',
  },
  {
    name: 'glyphSize',
    type: 'number',
    default: '24',
    description: 'Size of the emoji, in pixels. Never larger than its place.',
  },
  {
    name: 'autofocus',
    type: 'boolean',
    default: 'false',
    description: 'Moves the focus to the first reaction when the tray appears, for one that a long press opens.',
  },
  {
    name: 'renderGlyph',
    type: '(option: ReactionTrayOption) => React.ReactNode',
    default: 'option => option.glyph',
    description: 'Draws each reaction your way: a picture, an animation. A screen reader reads the `label` all the same.',
  },
  {
    name: 'aria-label',
    type: 'string',
    default: "'Reactions'",
    description: 'What the tray is called for a screen reader.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes for the tray.',
  },
]

const usageCode = `import { useState } from 'react'
import { ReactionTray, type ReactionTrayOption } from '@refraction-ui/react'

const initial: ReactionTrayOption[] = [
  { id: 'thumbs-up', glyph: '👍', label: 'Thumbs up' },
  { id: 'heart', glyph: '❤️', label: 'Heart', isActive: true },
  { id: 'joy', glyph: '😂', label: 'Tears of joy' },
  { id: 'party', glyph: '🎉', label: 'Party' },
  { id: 'rocket', glyph: '🚀', label: 'Rocket' },
]

export function MessageReactions() {
  const [options, setOptions] = useState(initial)

  return (
    <ReactionTray
      options={options}
      inlineCount={4}
      onSelected={(picked) =>
        setOptions((list) =>
          list.map((o) => (o.id === picked.id ? { ...o, isActive: !o.isActive } : o)),
        )
      }
      aria-label="React to message"
    />
  )
}`

const glyphCode = `<ReactionTray
  options={options}
  onSelected={toggle}
  renderGlyph={(option) => (
    <span className={option.isActive ? undefined : 'grayscale'}>{option.glyph}</span>
  )}
  aria-label="React to message"
/>`

const brandCode = `/* The surface is every menu's: set once, and all of them change. */
:root {
  --rfr-menu-radius: 2rem;
  --rfr-menu-padding-x: 0.5rem;
  --rfr-menu-padding-y: 0.5rem;

  /* The tray's alone. */
  --rfr-reaction-tray-cell-size: 3rem;
  --rfr-reaction-tray-glyph-size: 1.75rem;
  --rfr-reaction-tray-bg-selected: hsl(var(--foreground));
  --rfr-reaction-tray-border-selected: transparent;
}`

export default function ReactionTrayPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Reaction Tray</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          The reactions people use most, in one row, with the rest one press away. Open it from the toolbar of a
          message, or with a long press on it.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic</h2>
        <p className="text-sm text-muted-foreground">
          Six reactions show, and the arrow opens the rest. Pick one to add it, and once more to take it back.
        </p>
        <ReactionTrayExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand packageName="@refraction-ui/react" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock code={usageCode} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">All of them open</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>initiallyExpanded</code> starts with every reaction in sight. <code className={code}>inlineCount</code>{' '}
          sets how many stand in the first row, and so how wide the tray is.
        </p>
        <ReactionTrayExamples section="expanded" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sizes</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>cellSize</code> and <code className={code}>glyphSize</code> are in pixels. A place is never smaller
          than 44, so that a finger can hit it.
        </p>
        <ReactionTrayExamples section="sizes" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Your own pictures</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>renderGlyph</code> draws each reaction your way: a picture, an animation, or, as here,
          grey until it is yours.
        </p>
        <ReactionTrayExamples section="custom-glyph" />
        <CodeBlock code={glyphCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Colours, sizes and corners are custom properties. What you leave out follows the theme.{' '}
          <code className={code}>reactionTrayTokens</code> lists its own, and{' '}
          <code className={code}>menuTokens</code> those every menu shares.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>
            Tab stops once at the tray, a <code className={code}>role=&quot;grid&quot;</code>. The arrow keys move from
            reaction to reaction, the other way round where the page runs from right to left, Home and End to the ends of the row, and with Ctrl to the first and the last of all.
          </li>
          <li>
            Each reaction is a button with <code className={code}>aria-pressed</code>, called by its{' '}
            <code className={code}>label</code>. The emoji itself is not read, so nothing is heard twice.
          </li>
          <li>
            The arrow has <code className={code}>aria-expanded</code> and stays at the end of the first row, so the focus
            remains on it while the other rows open and close below.
          </li>
          <li>
            A reaction of yours has an outline as well as a tint, and each place is at least 44 pixels wide and high.
          </li>
          <li>
            Nothing moves for a reader who asks for that with <code className={code}>prefers-reduced-motion</code>.
          </li>
        </ul>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={reactionTrayProps} />
      </section>
    </div>
  )
}
