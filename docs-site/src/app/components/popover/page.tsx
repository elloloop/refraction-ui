import { PopoverExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const popoverProps = [
  { name: 'open', type: 'boolean', description: 'Whether it is open, when you keep that yourself. Use it together with `onOpenChange`.' },
  { name: 'defaultOpen', type: 'boolean', default: 'false', description: 'Whether it starts open.' },
  { name: 'onOpenChange', type: '(open: boolean) => void', description: 'Called when it wants to open or close.' },
  { name: 'placement', type: "'top' | 'bottom' | 'left' | 'right'", default: "'bottom'", description: 'The side of the trigger it opens on. Where that side has no room, it opens on the opposite one.' },
  { name: 'closeOnPressOutside', type: 'boolean', default: 'true', description: 'Whether a press outside closes it.' },
  { name: 'focusOnOpen', type: 'boolean', default: 'true', description: 'Whether opening moves the focus to the first control in it, or to the popover itself when it has none.' },
  { name: 'returnFocus', type: 'boolean', default: 'true', description: 'Whether closing gives the focus back to the trigger.' },
  { name: 'children', type: 'React.ReactNode', description: 'A `PopoverTrigger` and a `PopoverContent`.' },
]

const popoverTriggerProps = [
  { name: 'asChild', type: 'boolean', default: 'false', description: 'Makes the one element inside it the trigger, such as a `Button`, in place of a button around it.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes.' },
]

const popoverContentProps = [
  { name: 'aria-label', type: 'string', description: 'What a screen reader calls the popover. Or name its heading with `aria-labelledby`.' },
  { name: 'side', type: "'top' | 'bottom' | 'left' | 'right'", description: 'The side it opens on, in place of `placement`. In Astro this is where the side is set.' },
  { name: 'align', type: "'start' | 'center' | 'end'", default: "'center'", description: 'Which of its edges lines up with the trigger. `start` is the right edge where the text runs from right to left.' },
  { name: 'sideOffset', type: 'number', default: '8', description: 'The gap between the two, in pixels.' },
  { name: 'sheetOnPhone', type: 'boolean', default: 'false', description: 'On a screen narrower than 40rem, shows it as a sheet at the bottom, which stays above the on-screen keyboard.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes, for example another width.' },
]

const usageCode = `import {
  Button,
  Popover,
  PopoverClose,
  PopoverContent,
  PopoverTrigger,
  buttonVariants,
} from '@refraction-ui/react'

export function ShareDocument({ copyLink }) {
  return (
    <Popover>
      <PopoverTrigger asChild>
        <Button variant="outline">Share</Button>
      </PopoverTrigger>
      <PopoverContent aria-label="Share">
        <p className="text-sm font-medium">Share this document</p>
        <p className="text-sm text-muted-foreground">Anyone with the link can read it.</p>
        <div className="mt-3 flex gap-2">
          <Button size="sm" onClick={copyLink}>Copy link</Button>
          <PopoverClose className={buttonVariants({ variant: 'ghost', size: 'sm' })}>Close</PopoverClose>
        </div>
      </PopoverContent>
    </Popover>
  )
}`

const astroCode = `---
import {
  Button,
  Popover,
  PopoverClose,
  PopoverContent,
  PopoverTrigger,
  buttonVariants,
} from '@refraction-ui/astro'
---

<Popover>
  <PopoverTrigger asChild>
    <Button variant="outline">Share</Button>
  </PopoverTrigger>
  <PopoverContent aria-label="Share">
    <p class="text-sm font-medium">Share this document</p>
    <p class="text-sm text-muted-foreground">Anyone with the link can read it.</p>
    <div class="mt-3 flex gap-2">
      <Button size="sm">Copy link</Button>
      <PopoverClose class={buttonVariants({ variant: 'ghost', size: 'sm' })}>Close</PopoverClose>
    </div>
  </PopoverContent>
</Popover>`

const controlledCode = `const [open, setOpen] = useState(false)

<Popover open={open} onOpenChange={setOpen}>
  <PopoverTrigger className={buttonVariants({ variant: 'ghost', size: 'sm' })}>Rename</PopoverTrigger>
  <PopoverContent aria-label="Rename the document">
    <form
      onSubmit={(event) => {
        event.preventDefault()
        save(new FormData(event.currentTarget).get('name'))
        setOpen(false)
      }}
    >
      {/* the field and the two buttons */}
    </form>
  </PopoverContent>
</Popover>`

const sheetCode = `<PopoverContent aria-label="Filter" sheetOnPhone>
  {/* what to filter by */}
</PopoverContent>`

const brandCode = `/* Once for the whole app, or in a class on one PopoverContent. */
:root {
  --rfr-popover-radius: 0px;
  --rfr-popover-border: hsl(var(--foreground));
  --rfr-popover-shadow: none;
  --rfr-popover-width: 22rem;
  --rfr-popover-padding-x: 1.5rem;
  --rfr-popover-padding-y: 1.25rem;
}`

export default function PopoverPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Popover</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A small panel that opens beside the button that opened it, for a few details or a short form. The page
          behind it stays in use.
        </p>
      </div>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">Press Share. A press outside or Escape closes it again.</p>
        <PopoverExamples section="basic" />
      </section>

      {/* Install */}
      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">With a form</h2>
        <p className="text-sm text-muted-foreground">
          Opening moves the focus to the first field. Keep{' '}
          <code className="text-xs bg-muted px-1 rounded">open</code> yourself to close the popover once the form is
          saved.
        </p>
        <PopoverExamples section="form" />
        <CodeBlock frameworks={{ react: controlledCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sides</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">placement</code> says on which side it opens. Where that
          side has no room, it opens on the opposite one.{' '}
          <code className="text-xs bg-muted px-1 rounded">align</code> on the content lines up one of its edges with
          the trigger, and <code className="text-xs bg-muted px-1 rounded">sideOffset</code> sets the gap.
        </p>
        <PopoverExamples section="sides" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A sheet on a phone</h2>
        <p className="text-sm text-muted-foreground">
          With <code className="text-xs bg-muted px-1 rounded">sheetOnPhone</code> it comes up from the bottom of a
          narrow screen, as wide as the screen. Elsewhere it opens beside its trigger, as always.
        </p>
        <PopoverExamples section="sheet" />
        <CodeBlock frameworks={{ react: sheetCode, astro: sheetCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Every part of the surface is a custom property. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded">popoverTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Popover props</h2>
        <PropsTable props={popoverProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">PopoverTrigger props</h2>
        <PropsTable props={popoverTriggerProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">PopoverContent props</h2>
        <PropsTable props={popoverContentProps} />
      </section>
    </div>
  )
}
