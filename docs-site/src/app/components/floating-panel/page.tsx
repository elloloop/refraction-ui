import { FloatingPanelExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'text-xs bg-muted px-1 rounded-sm'

const cornerType = "'top-left' | 'top-right' | 'bottom-left' | 'bottom-right'"

const floatingPanelProps = [
  {
    name: 'label',
    type: 'string',
    description: 'Required accessible name of the panel region (e.g. "Design review call").',
  },
  {
    name: 'header',
    type: 'React.ReactNode',
    description: 'Visible header content next to the drag handle (caller name, timer).',
  },
  {
    name: 'children',
    type: 'React.ReactNode',
    description:
      'The collapsible body. It stays mounted (hidden) while collapsed, and scrolls when it is taller than the screen.',
  },
  {
    name: 'corner',
    type: cornerType,
    description: 'Controlled corner.',
  },
  {
    name: 'defaultCorner',
    type: cornerType,
    default: "'bottom-right'",
    description: 'Initial corner for uncontrolled usage.',
  },
  {
    name: 'onCornerChange',
    type: '(corner: FloatingPanelCorner) => void',
    description: 'Called with the corner the user moved the panel to (drop or arrow key).',
  },
  {
    name: 'collapsed',
    type: 'boolean',
    description: 'Controlled collapsed state.',
  },
  {
    name: 'defaultCollapsed',
    type: 'boolean',
    default: 'false',
    description: 'Initial collapsed state for uncontrolled usage.',
  },
  {
    name: 'onCollapsedChange',
    type: '(collapsed: boolean) => void',
    description: 'Called when the collapse control is toggled.',
  },
  {
    name: 'margin',
    type: 'number',
    default: '16',
    description: 'Gap between the panel and the viewport edges, in CSS pixels.',
  },
  {
    name: 'handleLabel',
    type: 'string',
    default: "'Move panel'",
    description: 'Accessible name of the drag handle.',
  },
  {
    name: 'handleDescription',
    type: 'string',
    default: "'Use the arrow keys to move the panel to another corner.'",
    description: 'Screen-reader hint on the drag handle (its `aria-describedby`).',
  },
  {
    name: 'collapseLabel',
    type: 'string',
    default: "'Collapse panel'",
    description: 'Accessible name of the collapse control while expanded.',
  },
  {
    name: 'expandLabel',
    type: 'string',
    default: "'Expand panel'",
    description: 'Accessible name of the collapse control while collapsed.',
  },
  {
    name: 'formatCornerAnnouncement',
    type: '(corner: FloatingPanelCorner) => string',
    default: '"Panel moved to bottom right"',
    description: 'Live-region text announced after the panel lands in a new corner.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes, e.g. a width other than the usual `w-72`.',
  },
]

const usageCode = `import { useState } from 'react'
import { FloatingPanel, VideoTile, type FloatingPanelCorner } from '@refraction-ui/react'

export function CallPreview() {
  const [corner, setCorner] = useState<FloatingPanelCorner>('bottom-right')

  return (
    <FloatingPanel
      label="Design review call"
      header="Design review · 04:12"
      corner={corner}
      onCornerChange={setCorner}
      className="w-80"
    >
      <VideoTile name="Maya Goldberg" speaking />
    </FloatingPanel>
  )
}`

const brandCode = `/* Once for the whole app, or on one panel through its style or class. */
:root {
  --rfr-floating-panel-radius: 1rem;
  --rfr-floating-panel-shadow: none;
  --rfr-floating-panel-border: hsl(var(--primary));
  --rfr-floating-panel-header-bg: hsl(var(--muted));
}`

export default function FloatingPanelPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Floating Panel</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A small window that rests in a corner of the screen, such as a call that goes on while people work elsewhere.
          Drag it by its handle and it snaps to the nearest corner; it stays on screen when the browser is resized.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic</h2>
        <p className="text-sm text-muted-foreground">
          It starts in <code className={code}>defaultCorner</code>, the bottom right, and remembers where it is moved
          to. The chevron folds it down to its header.
        </p>
        <FloatingPanelExamples section="basic" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Mini call window</h2>
        <p className="text-sm text-muted-foreground">
          Put a <code className={code}>VideoTile</code> in it to keep a call in sight.
        </p>
        <FloatingPanelExamples section="call" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Controlled</h2>
        <p className="text-sm text-muted-foreground">
          Pass <code className={code}>corner</code> + <code className={code}>onCornerChange</code>{' '}
          and <code className={code}>collapsed</code> +{' '}
          <code className={code}>onCollapsedChange</code> to keep the state yourself, for example to open it in the same
          corner next time. <code className={code}>margin</code> sets the gap to the edges.
        </p>
        <FloatingPanelExamples section="controlled" />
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
          Fill, line, corners, shadow, header, drag handle and the time it takes to reach its corner are custom
          properties. Each one left out follows the theme;{' '}
          <code className={code}>floatingPanelTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>
            The panel is a <code className={code}>role=&quot;region&quot;</code> named by{' '}
            <code className={code}>label</code>, not a dialog: it never takes focus when it
            appears, traps nothing, has no <code className={code}>aria-modal</code> and leaves the
            page behind it fully interactive. Being a named landmark, screen-reader users can
            still jump straight to it.
          </li>
          <li>
            The drag handle is a native button named &quot;Move panel&quot;, reachable with Tab,
            with a 44 × 44 px target and a visible focus ring. Arrow keys move the panel to the
            adjacent corner (Up/Down change the top/bottom edge, Left/Right the side); at an edge
            the key does nothing rather than wrapping, and with Alt, Ctrl, ⌘ or Shift it is the browser&apos;s. Every move is announced in a polite live
            region (&quot;Panel moved to top left&quot;).
          </li>
          <li>
            The collapse control is an <code className={code}>IconButton</code> with{' '}
            <code className={code}>aria-expanded</code> and{' '}
            <code className={code}>aria-controls</code>; its name switches between
            &quot;Collapse panel&quot; and &quot;Expand panel&quot;, and the chevron flips, so the
            state is not shown by colour.
          </li>
          <li>
            The snap glides into place only after a user move and is instant under{' '}
            <code className={code}>prefers-reduced-motion: reduce</code>. Text selection is
            suspended while dragging, and touch dragging does not scroll the page.
          </li>
        </ul>
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={floatingPanelProps} />
      </section>
    </div>
  )
}
