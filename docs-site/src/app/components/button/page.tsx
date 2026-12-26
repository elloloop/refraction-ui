import { ButtonExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const buttonProps = [
  {
    name: 'variant',
    type: "'default' | 'primary' | 'secondary' | 'outline' | 'ghost' | 'soft' | 'tertiary' | 'destructive' | 'link'",
    default: "'default'",
    description: 'How much the button stands out, and what for. `primary` is another name for `default`.',
  },
  {
    name: 'size',
    type: "'xs' | 'sm' | 'default' | 'lg' | 'icon' | 'icon-sm' | 'icon-xs'",
    default: "'default'",
    description: 'Height, room and text size. The three icon sizes are square, for a button that holds only an icon.',
  },
  {
    name: 'loading',
    type: 'boolean',
    default: 'false',
    description: 'Shows a spinner in the place of the content until the work is done. The button keeps its width, its name and the focus, and is announced as busy; a press does nothing and sends no form.',
  },
  {
    name: 'loadingLabel',
    type: 'string',
    description: 'Words beside the spinner, such as `Saving…`. They are the name of the button while it loads. An icon size has no room for them and only takes the name.',
  },
  {
    name: 'disabled',
    type: 'boolean',
    default: 'false',
    description: 'Dims the button and blocks it.',
  },
  {
    name: 'touchTarget',
    type: 'boolean',
    default: 'false',
    description: 'Lets a tap land within at least 44×44 CSS px, without a change to how the button looks or the room it takes.',
  },
  {
    name: 'asChild',
    type: 'boolean',
    default: 'false',
    description: 'React only. Gives the look of a button to its child, such as an `<a>` or the link of a router.',
  },
  {
    name: 'shortcut',
    type: 'string',
    description:
      'React only. Keys that press the button from anywhere on the page, such as `Alt+N`. `Mod` is ⌘ on a Mac and Ctrl elsewhere. Inside a `ShortcutProvider` they are shown on the button while Alt is held.',
  },
  {
    name: 'action',
    type: 'string',
    description: 'React only. The same by name: `save`, `search`, `submit` and others stand for the keys people expect.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Added to the classes of the button.',
  },
]

const usageCode = `import { Button } from '@refraction-ui/react'

export function Actions({ saving, onSave, onExport }) {
  return (
    <div className="flex gap-2">
      <Button loading={saving} loadingLabel="Saving…" onClick={onSave}>
        Save changes
      </Button>
      <Button variant="outline" onClick={onExport}>
        Export
      </Button>
      <Button variant="link" asChild>
        <a href="/plans">See all plans</a>
      </Button>
    </div>
  )
}`

const astroUsageCode = `---
import { Button, buttonVariants } from '@refraction-ui/astro'
---

<div class="flex gap-2">
  <Button type="submit">Save changes</Button>
  <Button variant="outline">Export</Button>
  <a href="/plans" class={buttonVariants({ variant: 'link' })}>
    See all plans
  </a>
</div>`

const brandCode = `/* Once for the whole app, or on any element around some buttons. */
:root {
  --rfr-button-radius: 9999px;
  --rfr-button-height: 2.75rem;
  --rfr-button-padding-x: 1.5rem;
  --rfr-button-font-weight: 600;
  --rfr-button-bg: hsl(var(--foreground));
  --rfr-button-bg-hover: hsl(var(--foreground) / 0.85);
  --rfr-button-fg: hsl(var(--background));
}`

export default function ButtonPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Button</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Does something when it is pressed. One component covers every weight and size, with an icon, a spinner while
          it works, and room for a finger.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Variants</h2>
        <p className="text-sm text-muted-foreground">
          Use <code className="text-xs bg-muted px-1 rounded-sm">default</code> for the one thing most people came to do, and
          quieter ones for the rest. <code className="text-xs bg-muted px-1 rounded-sm">primary</code> is another name for{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">default</code>.
        </p>
        <ButtonExamples section="variants" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          A link stays a link and only looks like a button: with{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">asChild</code> in React, with the classes from{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">buttonVariants</code> in Astro.
        </p>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sizes</h2>
        <p className="text-sm text-muted-foreground">
          Four sizes for text and three for a single icon. A button that holds only an icon needs an{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">aria-label</code>.
        </p>
        <ButtonExamples section="sizes" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">States</h2>
        <p className="text-sm text-muted-foreground">
          While it is loading, the button shows a spinner in the place of its content and cannot be pressed again. Its
          width, its name and the keyboard focus stay as they are. Give it a{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">loadingLabel</code> to show words beside the spinner.
        </p>
        <ButtonExamples section="states" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Shortcuts</h2>
        <p className="text-sm text-muted-foreground">
          With a <code className="text-xs bg-muted px-1 rounded-sm">shortcut</code>, or the name of a common{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">action</code>, keys press the button from anywhere on the
          page. Hold Alt to see them on it.
        </p>
        <ButtonExamples section="shortcut" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Touch targets</h2>
        <p className="text-sm text-muted-foreground">
          The icon sizes are 28 to 40px, and a finger needs 44. Add{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">touchTarget</code> and a tap lands anywhere within 44×44 CSS
          px, the target size of WCAG 2.5.5, while the button looks the same and takes the same room. Keep the centres of
          neighbouring buttons at least 44px apart, or their areas overlap.
        </p>
        <ButtonExamples section="touch-target" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Corners, height, room, type, the size of icons and the colours of every variant are custom properties. Each one left out follows
          the theme; <code className="text-xs bg-muted px-1 rounded-sm">buttonTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={buttonProps} />
      </section>
    </div>
  )
}
