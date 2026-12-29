import { TooltipExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const tooltipProps = [
  { name: 'open', type: 'boolean', description: 'React only. Whether it shows, when you keep that yourself.' },
  { name: 'defaultOpen', type: 'boolean', default: 'false', description: 'Whether it shows at first.' },
  { name: 'onOpenChange', type: '(open: boolean) => void', description: 'React only. Called when it shows or hides.' },
  { name: 'placement', type: "'top' | 'bottom' | 'left' | 'right'", default: "'top'", description: 'Side of the trigger it shows on; the other side when only there is space. In Astro it is the `side` of `TooltipContent`, which React takes too.' },
  { name: 'sideOffset', type: 'number', default: '6', description: 'On `TooltipContent`. Pixels between the tip and the trigger.' },
  { name: 'delayDuration', type: 'number', default: '300', description: 'Milliseconds the pointer rests on the trigger before it shows. The keyboard focus shows it at once, and a press hides it.' },
  { name: 'closeOnEscape', type: 'boolean', default: 'true', description: 'Whether Escape hides it, wherever the focus is.' },
  { name: 'children', type: 'ReactNode', description: 'A `TooltipTrigger` around the control, and a `TooltipContent` with the words.' },
]

const usageCode = `import { Button, Tooltip, TooltipTrigger, TooltipContent } from '@refraction-ui/react'

export function RemindButton() {
  return (
    <Tooltip>
      <TooltipTrigger>
        <Button variant="ghost" size="icon" aria-label="Remind me">
          <BellIcon />
        </Button>
      </TooltipTrigger>
      <TooltipContent>Remind me on Monday</TooltipContent>
    </Tooltip>
  )
}`

const astroCode = `---
import { Button, Tooltip, TooltipTrigger, TooltipContent } from '@refraction-ui/astro'
import BellIcon from './BellIcon.astro'
---

<Tooltip>
  <TooltipTrigger>
    <Button variant="ghost" size="icon" aria-label="Remind me">
      <BellIcon />
    </Button>
  </TooltipTrigger>
  <TooltipContent>Remind me on Monday</TooltipContent>
</Tooltip>`

const brandCode = `/* Once for the whole app, or in a class on one TooltipContent. */
:root {
  --rfr-tooltip-bg: hsl(var(--popover));
  --rfr-tooltip-fg: hsl(var(--popover-foreground));
  --rfr-tooltip-border: hsl(var(--foreground));
  --rfr-tooltip-border-width: 2px;
  --rfr-tooltip-radius: 0;
  --rfr-tooltip-font-weight: 600;
}`

export default function TooltipPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Tooltip</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A few words about a control, shown while the pointer or the focus rests on it.
        </p>
      </div>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          Rest the pointer on a button, or move to it with Tab. Escape hides the tip. On a touch screen people may never see
          it, so say nothing here that they cannot do without.
        </p>
        <TooltipExamples section="basic" />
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

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sides</h2>
        <p className="text-sm text-muted-foreground">Where there is no room, it shows on the opposite side.</p>
        <TooltipExamples section="sides" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Delay</h2>
        <p className="text-sm text-muted-foreground">
          The default of 300 ms keeps tips from flashing up under a pointer that is only passing.
        </p>
        <TooltipExamples section="delay" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Every part of the tip is a custom property. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">tooltipTokens</code> lists them all. Below, the theme&apos;s own and
          one with these properties.
        </p>
        <TooltipExamples section="branded" />
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={tooltipProps} />
      </section>
    </div>
  )
}
