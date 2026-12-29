import { SheetExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const sheetProps = [
  {
    name: 'open',
    type: 'boolean',
    description: 'Whether it is open, when your page keeps that. Goes with `onOpenChange`.',
  },
  {
    name: 'defaultOpen',
    type: 'boolean',
    default: 'false',
    description: 'Whether it is open at first, when the sheet keeps that itself.',
  },
  {
    name: 'onOpenChange',
    type: '(open: boolean) => void',
    description: 'Called when it opens or closes.',
  },
  {
    name: 'side',
    type: "'top' | 'right' | 'bottom' | 'left'",
    default: "'right'",
    description: 'The edge it slides in from. In Astro, `SheetContent` takes it.',
  },
  {
    name: 'modal',
    type: 'boolean',
    default: 'true',
    description:
      'The sheet is a dialog of its own: Tab stays inside until it closes, and the page behind does not scroll. With `false` the page around it stays in reach, which goes with `withOverlay={false}`.',
  },
  {
    name: 'closeOnPressOutside',
    type: 'boolean',
    default: 'true',
    description: 'Whether a press on the shade closes it. Set it to `false` where something typed could be lost.',
  },
  {
    name: 'closeOnEscape',
    type: 'boolean',
    default: 'true',
    description: 'Whether Escape closes it. With both off, give it a `SheetClose`: nothing else lets people out.',
  },
  {
    name: 'children',
    type: 'React.ReactNode',
    description: '`SheetTrigger` and `SheetContent`.',
  },
]

const contentProps = [
  {
    name: 'aria-label',
    type: 'string',
    description: 'What a screen reader calls a sheet without a `SheetTitle`.',
  },
  {
    name: 'side',
    type: "'top' | 'right' | 'bottom' | 'left'",
    description: 'The edge, instead of the one the `Sheet` has.',
  },
  {
    name: 'withOverlay',
    type: 'boolean',
    default: 'true',
    description: 'Shades the page behind it. A click there closes the sheet.',
  },
  {
    name: 'showDragHandle',
    type: 'boolean',
    default: 'false',
    description: 'A handle on the free edge, by which a finger or a mouse drags the sheet away.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes for the panel. Other attributes of a `div` go to it too.',
  },
]

const usageCode = `import {
  Sheet,
  SheetTrigger,
  SheetContent,
  SheetHeader,
  SheetTitle,
  SheetDescription,
  SheetBody,
  SheetFooter,
  SheetClose,
  Button,
  Input,
  buttonVariants,
} from '@refraction-ui/react'

const field = 'flex flex-col gap-1.5 text-sm font-medium'

export function EditTeam() {
  return (
    <Sheet>
      <SheetTrigger asChild>
        <Button variant="outline">Edit team</Button>
      </SheetTrigger>
      <SheetContent>
        <SheetHeader>
          <SheetTitle>Edit team</SheetTitle>
          <SheetDescription>Everyone at Northwind can see this.</SheetDescription>
        </SheetHeader>
        <SheetBody className="flex flex-col gap-4">
          <label className={field}>
            Name
            <Input defaultValue="Harbour office" />
          </label>
          <label className={field}>
            Email
            <Input type="email" defaultValue="harbour@example.com" />
          </label>
        </SheetBody>
        <SheetFooter>
          <SheetClose className={buttonVariants({ variant: 'outline' })}>Cancel</SheetClose>
          <SheetClose className={buttonVariants()}>Save changes</SheetClose>
        </SheetFooter>
      </SheetContent>
    </Sheet>
  )
}`

const astroUsageCode = `---
import {
  Sheet,
  SheetTrigger,
  SheetContent,
  SheetHeader,
  SheetTitle,
  SheetDescription,
  SheetBody,
  SheetFooter,
  SheetClose,
  Button,
  Input,
  buttonVariants,
} from '@refraction-ui/astro'

const field = 'flex flex-col gap-1.5 text-sm font-medium'
---

<Sheet>
  <SheetTrigger asChild>
    <Button variant="outline">Edit team</Button>
  </SheetTrigger>
  <SheetContent side="right">
    <SheetHeader>
      <SheetTitle>Edit team</SheetTitle>
      <SheetDescription>Everyone at Northwind can see this.</SheetDescription>
    </SheetHeader>
    <SheetBody>
    <form id="team" class="flex flex-col gap-4">
      <label class={field}>
        Name
        <Input name="name" value="Harbour office" />
      </label>
      <label class={field}>
        Email
        <Input name="email" type="email" value="harbour@example.com" />
      </label>
    </form>
    </SheetBody>
    <SheetFooter>
      <SheetClose class={buttonVariants({ variant: 'outline' })}>Cancel</SheetClose>
      <Button type="submit" form="team">Save changes</Button>
    </SheetFooter>
  </SheetContent>
</Sheet>`

const brandCode = `/* Once for the whole app, or on one sheet through its style or class. */
:root {
  --rfr-sheet-width: 28rem;
  --rfr-sheet-radius: 1rem;
  --rfr-sheet-radius-side: 1rem;
  --rfr-sheet-padding-x: 2rem;
  --rfr-sheet-border: hsl(var(--primary));
  --rfr-sheet-shadow: none;
  --rfr-sheet-title-font-weight: 700;
  --rfr-sheet-overlay-bg: hsl(var(--primary) / 0.4);
}`

export default function SheetPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Sheet</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A panel that slides in from any edge of the screen, for a form or some details that should not take you away
          from the page.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic</h2>
        <p className="text-sm text-muted-foreground">
          While it is open, Tab stays inside. Escape, a click beside it or a{' '}
          <code className="text-xs bg-muted px-1 rounded">SheetClose</code> closes it, and the focus goes back to the
          button that opened it.
        </p>
        <SheetExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A long sheet</h2>
        <p className="text-sm text-muted-foreground">
          Put what is between the header and the footer in a{' '}
          <code className="text-xs bg-muted px-1 rounded">SheetBody</code>. Where there is more of it than room, it
          scrolls, and the title and the buttons stay in view.
        </p>
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sides</h2>
        <p className="text-sm text-muted-foreground">
          Pass <code className="text-xs bg-muted px-1 rounded">side</code> to slide in from{' '}
          <code className="text-xs bg-muted px-1 rounded">top</code>,{' '}
          <code className="text-xs bg-muted px-1 rounded">right</code>,{' '}
          <code className="text-xs bg-muted px-1 rounded">bottom</code>, or{' '}
          <code className="text-xs bg-muted px-1 rounded">left</code>. One from the bottom stands on the on-screen
          keyboard, and with <code className="text-xs bg-muted px-1 rounded">showDragHandle</code> a finger drags it
          away.
        </p>
        <SheetExamples section="sides" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Fill, line, corners, shadow, width, room, type and the shade behind it are custom properties. Each one left out
          follows the theme; <code className="text-xs bg-muted px-1 rounded">sheetTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sheet props</h2>
        <PropsTable props={sheetProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">SheetContent props</h2>
        <PropsTable props={contentProps} />
      </section>
    </div>
  )
}
