import { CollapsibleRailExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const hookOptions = [
  {
    name: 'storageKey',
    type: 'string',
    description:
      'The name the width is kept under in `localStorage`. Without it, the width lasts as long as the component. Where the browser keeps nothing, the rail works all the same.',
  },
  {
    name: 'defaultCollapsed',
    type: 'boolean',
    default: 'false',
    description: 'Whether the rail starts folded, on the server and until something is remembered.',
  },
  {
    name: 'onCollapsedChange',
    type: '(collapsed: boolean) => void',
    description: 'Called when a person folds or widens the rail of a wide screen, so that you can remember it in a place of your own.',
  },
]

const hookResult = [
  {
    name: 'state',
    type: '{ collapsed: boolean; open: boolean; mobile: boolean }',
    description:
      'Pass these to the parts. `open` is false until the width of the screen is known, so that the server never draws an open rail over the page.',
  },
  {
    name: 'toggle',
    type: '() => void',
    description: 'Switches the width. On a narrow screen it opens a closed rail.',
  },
  { name: 'expand / collapse', type: '() => void', description: 'Set the width to full or folded.' },
  {
    name: 'open / close',
    type: '() => void',
    description: 'Open and close the rail on a narrow screen. They do nothing on a wide one. Their old names `openMobile` and `closeMobile` still work.',
  },
  {
    name: 'onChromeClick',
    type: '(event: React.MouseEvent) => void',
    description:
      'Pass it as the `onClick` of the rail. A click where the rail is empty switches the width; one on a link or a control in it does not.',
  },
]

const railProps = [
  { name: 'collapsed', type: 'boolean', description: 'Whether the rail is folded to its icons.' },
  {
    name: 'open',
    type: 'boolean',
    description: 'Whether the rail is on screen, which it always is on a wide one.',
  },
  {
    name: 'mobile',
    type: 'boolean',
    default: 'false',
    description:
      'Whether the screen is narrow. Nothing in a closed rail can then be reached; opening it moves the focus to its first control, and closing it gives the focus back.',
  },
  { name: 'expandedWidth', type: 'string', default: "'14rem'", description: 'Full width, any CSS length.' },
  { name: 'collapsedWidth', type: 'string', default: "'4rem'", description: 'Folded width, any CSS length.' },
  {
    name: 'className',
    type: 'string',
    description: 'The rail’s surface, such as a background and a border.',
  },
]

const edgeToggleProps = [
  { name: 'collapsed', type: 'boolean', description: 'Whether the rail is folded; the control then offers to open it to full width.' },
  { name: 'open', type: 'boolean', description: 'Whether the rail is on screen. The control hides with a closed rail.' },
  {
    name: 'tone',
    type: "'default' | 'tertiary'",
    default: "'default'",
    description: 'The surface the rail is drawn on: the card surface, or the theme’s tertiary accent.',
  },
  { name: 'expandLabel', type: 'string', default: "'Expand navigation'", description: 'What the control says while the rail is folded.' },
  { name: 'collapseLabel', type: 'string', default: "'Collapse navigation'", description: 'What the control says while the rail is at full width.' },
]

const backdropProps = [
  {
    name: 'aria-label',
    type: 'string',
    description: 'Required. The name of the dismiss action, such as “Close navigation”.',
  },
  { name: 'onClick', type: '() => void', description: 'Close the rail: pass `close`.' },
]

const usageCode = `import { Calendar, Home, Inbox } from 'lucide-react'
import { CollapsibleRail, RailBackdrop, RailEdgeToggle, useCollapsibleRail } from '@refraction-ui/react'

const links = [
  { label: 'Home', href: '/', Icon: Home },
  { label: 'Inbox', href: '/inbox', Icon: Inbox },
  { label: 'Calendar', href: '/calendar', Icon: Calendar },
]

export function Layout({ children }: { children: React.ReactNode }) {
  const rail = useCollapsibleRail({ storageKey: 'rail-collapsed' })
  const { collapsed, open, mobile } = rail.state

  return (
    <div className="flex h-dvh">
      {mobile && open && <RailBackdrop aria-label="Close navigation" onClick={rail.close} />}
      <CollapsibleRail
        collapsed={collapsed}
        open={open}
        mobile={mobile}
        className="border-e bg-card"
        onClick={rail.onChromeClick}
      >
        <RailEdgeToggle collapsed={collapsed} open={open} onClick={rail.toggle} />
        <nav aria-label="Main" className="flex flex-col p-2 pt-12">
          {links.map(({ label, href, Icon }) => (
            <a key={href} href={href} title={collapsed ? label : undefined} className="flex gap-3 rounded-md p-3 text-sm">
              <Icon className="size-5 shrink-0" />
              <span className={collapsed ? 'sr-only' : 'truncate'}>{label}</span>
            </a>
          ))}
        </nav>
      </CollapsibleRail>
      <main className="flex-1">
        {mobile && <button onClick={rail.open}>Open navigation</button>}
        {children}
      </main>
    </div>
  )
}`

const tertiaryCode = `<CollapsibleRail className="bg-tertiary text-tertiary-foreground" {...rail.state} onClick={rail.onChromeClick}>
  <RailEdgeToggle tone="tertiary" collapsed={collapsed} open={open} onClick={rail.toggle} />
  …
</CollapsibleRail>`

const brandCode = `/* On :root for every rail, or on any element around one. */
:root {
  --rfr-collapsible-rail-toggle-size: 1.75rem;
  --rfr-collapsible-rail-toggle-radius: 0.5rem;
  --rfr-collapsible-rail-toggle-bg: hsl(var(--primary));
  --rfr-collapsible-rail-toggle-fg: hsl(var(--primary-foreground));
}`

export default function CollapsibleRailPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Collapsible Rail</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          The navigation beside a page, at full width or folded to its icons. It remembers the choice on the device, and on
          a narrow screen it slides in over the page.
        </p>
      </div>

      <section className="space-y-4">
        <CollapsibleRailExamples section="default" />
        <p className="text-sm text-muted-foreground">
          The round control on the edge switches the width, and so does a click where the rail is empty.
        </p>
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          The hook holds the state, and the parts draw it. Keep the label of each link while the rail is folded, with{' '}
          <code className="text-xs bg-muted px-1 rounded">sr-only</code>, so that a screen reader still says it.
        </p>
        <CodeBlock code={usageCode} language="tsx" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">In a colour</h2>
        <p className="text-sm text-muted-foreground">
          The surface of the rail is its <code className="text-xs bg-muted px-1 rounded">className</code>. On the
          theme’s tertiary colour, give the control{' '}
          <code className="text-xs bg-muted px-1 rounded">tone=&quot;tertiary&quot;</code> to match.
        </p>
        <CollapsibleRailExamples section="tertiary" />
        <CodeBlock code={tertiaryCode} language="tsx" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Narrow screens</h2>
        <p className="text-sm text-muted-foreground">
          Below 768px the rail leaves the layout. It stays closed until a control of yours calls{' '}
          <code className="text-xs bg-muted px-1 rounded">open</code>; it then slides in over a backdrop, at its
          folded width, and takes the focus. The backdrop, Escape or{' '}
          <code className="text-xs bg-muted px-1 rounded">close</code> closes it, and the focus returns to the
          control that opened it. The width remembered for a wide screen stays as it was.
        </p>
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The control on the edge, the overlay and the backdrop are drawn from custom properties. Each one left out
          follows the theme; <code className="text-xs bg-muted px-1 rounded-sm">collapsibleRailTokens</code> lists them all. The rail’s own surface is your{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">className</code>.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <h3 className="pt-2 text-base font-semibold tracking-tight text-foreground">useCollapsibleRail options</h3>
        <PropsTable props={hookOptions} />
      </section>

      <section className="space-y-4">
        <h3 className="text-base font-semibold tracking-tight text-foreground">useCollapsibleRail result</h3>
        <PropsTable props={hookResult} />
      </section>

      <section className="space-y-4">
        <h3 className="text-base font-semibold tracking-tight text-foreground">CollapsibleRail</h3>
        <PropsTable props={railProps} />
      </section>

      <section className="space-y-4">
        <h3 className="text-base font-semibold tracking-tight text-foreground">RailEdgeToggle</h3>
        <PropsTable props={edgeToggleProps} />
      </section>

      <section className="space-y-4">
        <h3 className="text-base font-semibold tracking-tight text-foreground">RailBackdrop</h3>
        <PropsTable props={backdropProps} />
      </section>
    </div>
  )
}
