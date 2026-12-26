import Link from 'next/link'
import { CommandExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'text-xs bg-muted px-1 rounded-sm'
const partHeading = 'pt-2 text-base font-semibold tracking-tight text-foreground'

const commandProps = [
  {
    name: 'filter',
    type: '(value: string, search: string) => boolean',
    description:
      'Whether a row stays for what was typed. By default its `value` has to contain it, in capitals or not. React only.',
  },
  {
    name: 'onOpenChange',
    type: '(open: boolean) => void',
    description:
      'Called with `false` when Escape is pressed, so that you can put the palette away. Without it, Escape is for what the palette stands in, such as a dialog. In Astro, listen for `rfr-command-close`, and call `preventDefault()` on it to keep that open.',
  },
  {
    name: 'open',
    type: 'boolean',
    default: 'true',
    description: 'What assistive tech is told about the list. The palette is always drawn: show and hide it yourself.',
  },
  { name: 'className', type: 'string', description: 'Classes for the palette. In Astro, `class`.' },
]

const inputProps = [
  {
    name: 'placeholder',
    type: 'string',
    default: "'Type a command or search...'",
    description: 'Shown while the field is empty.',
  },
  {
    name: 'aria-label',
    type: 'string',
    description: 'What the field is for. Give it one: a placeholder is gone as soon as somebody types.',
  },
  {
    name: 'value / onChange',
    type: "React.ComponentProps<'input'>",
    description: 'Only when you keep the text yourself. Every other prop of an input works too.',
  },
]

const groupProps = [
  { name: 'heading', type: 'string', description: 'Name of the group, above its rows and read out with them.' },
]

const itemProps = [
  {
    name: 'value',
    type: 'string',
    description: 'What the search looks at, one of its own for every row. A row of plain text can go without; one with an icon or a shortcut needs it.',
  },
  {
    name: 'onSelect',
    type: '() => void',
    description: 'Called when the row is clicked, or when Enter is pressed on it. In Astro, listen for `rfr-command-select`.',
  },
  {
    name: 'disabled',
    type: 'boolean',
    default: 'false',
    description: 'Shows the row, but it cannot be chosen.',
  },
]

const usageCode = `import {
  Command,
  CommandEmpty,
  CommandGroup,
  CommandInput,
  CommandItem,
  CommandList,
  CommandSeparator,
  CommandShortcut,
} from '@refraction-ui/react'
import { Copy, Pencil, Settings } from 'lucide-react'

interface DocumentCommandsProps {
  onRename: () => void
  onDuplicate: () => void
  onOpenSettings: () => void
}

export function DocumentCommands({ onRename, onDuplicate, onOpenSettings }: DocumentCommandsProps) {
  return (
    <Command className="border border-border shadow-md">
      <CommandInput placeholder="Type a command or search…" aria-label="Command" />
      <CommandList>
        <CommandEmpty>No results found.</CommandEmpty>
        <CommandGroup heading="Document">
          <CommandItem value="Rename" onSelect={onRename}>
            <Pencil />
            Rename
            <CommandShortcut>⌘R</CommandShortcut>
          </CommandItem>
          <CommandItem value="Duplicate" onSelect={onDuplicate}>
            <Copy />
            Duplicate
            <CommandShortcut>⌘D</CommandShortcut>
          </CommandItem>
        </CommandGroup>
        <CommandSeparator />
        <CommandGroup heading="Go to">
          <CommandItem value="Settings" onSelect={onOpenSettings}>
            <Settings />
            Settings
          </CommandItem>
        </CommandGroup>
      </CommandList>
    </Command>
  )
}`

const astroCode = `---
import {
  Command,
  CommandEmpty,
  CommandGroup,
  CommandInput,
  CommandItem,
  CommandList,
  CommandSeparator,
  CommandShortcut,
} from '@refraction-ui/astro'
---

<Command class="border border-border shadow-md">
  <CommandInput placeholder="Type a command or search…" aria-label="Command" />
  <CommandList>
    <CommandEmpty>No results found.</CommandEmpty>
    <CommandGroup heading="Document">
      <CommandItem value="rename">
        Rename
        <CommandShortcut>⌘R</CommandShortcut>
      </CommandItem>
      <CommandItem value="duplicate">Duplicate</CommandItem>
    </CommandGroup>
    <CommandSeparator />
    <CommandGroup heading="Go to">
      <CommandItem value="settings">Settings</CommandItem>
    </CommandGroup>
  </CommandList>
</Command>

<script>
  document.addEventListener('rfr-command-select', (event) => {
    const { value } = (event as CustomEvent<{ value: string }>).detail
    if (value === 'settings') location.assign('/settings')
  })
</script>`

const brandCode = `/* The rows are every menu's: set once, and dropdown, select and palette change together. */
:root {
  --rfr-menu-radius: 0;
  --rfr-menu-item-height: 2.5rem;
  --rfr-menu-item-bg-active: hsl(var(--foreground));
  --rfr-menu-item-fg-active: hsl(var(--background));

  /* The palette's alone. */
  --rfr-command-field-height: 3.25rem;
  --rfr-command-list-height: 24rem;
}`

export default function CommandPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Command</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A list of commands with a search field above it. Typing narrows the list, the arrow keys move through it and
          Enter runs the highlighted command.
        </p>
      </div>

      <section className="space-y-4">
        <CommandExamples section="basic" />
        <p className="text-sm text-muted-foreground">
          Type a few letters, such as “set”. This one stands on the page. For one that opens over it with a shortcut, use{' '}
          <Link href="/components/command-dialog" className="text-primary underline underline-offset-4">
            Command Dialog
          </Link>
          .
        </p>
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          The palette fills the place it is put in and has no edge of its own, so it draws no second one inside a dialog
          or a popover. On a page, give it a border and a shadow, as here.
        </p>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>
            Focus stays in the search field. The highlighted row is told through{' '}
            <code className={code}>aria-activedescendant</code>, so what is typed always goes into the field.
          </li>
          <li>
            <kbd className="font-sans font-medium text-foreground">↑</kbd> and{' '}
            <kbd className="font-sans font-medium text-foreground">↓</kbd> move through the rows, pass over disabled ones
            and go round at the ends. <kbd className="font-sans font-medium text-foreground">Enter</kbd> chooses and{' '}
            <kbd className="font-sans font-medium text-foreground">Esc</kbd> asks to close. With a modifier held, or
            while a word is being composed in Japanese or Chinese, these keys are the field&apos;s.
          </li>
          <li>
            When a search finds nothing, the text of <code className={code}>CommandEmpty</code> is read out. With{' '}
            <code className={code}>aria-live=&quot;off&quot;</code> it is not, for a page that says so itself.
          </li>
        </ul>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Colours, corners and sizes are custom properties. Each one left out follows the theme;{' '}
          <code className={code}>commandTokens</code> lists the palette&apos;s own, and{' '}
          <code className={code}>menuTokens</code> those every menu shares.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <h3 className={partHeading}>Command</h3>
        <PropsTable props={commandProps} />
        <h3 className={partHeading}>CommandInput</h3>
        <PropsTable props={inputProps} />
        <h3 className={partHeading}>CommandGroup</h3>
        <PropsTable props={groupProps} />
        <h3 className={partHeading}>CommandItem</h3>
        <PropsTable props={itemProps} />
        <p className="text-sm text-muted-foreground">
          <code className={code}>CommandList</code>, <code className={code}>CommandEmpty</code> and{' '}
          <code className={code}>CommandSeparator</code> take the props of a <code className={code}>div</code>, and{' '}
          <code className={code}>CommandShortcut</code>, the keys at the end of a row, those of a{' '}
          <code className={code}>span</code>. The line between groups goes away while somebody searches.
        </p>
      </section>
    </div>
  )
}
