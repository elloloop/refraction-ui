import { DropdownMenuExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const rootProps = [
  { name: 'open', type: 'boolean', description: 'Whether the menu is open (controlled).' },
  { name: 'defaultOpen', type: 'boolean', default: 'false', description: 'Whether the menu starts open (uncontrolled).' },
  { name: 'onOpenChange', type: '(open: boolean) => void', description: 'Called when the menu opens or closes.' },
  { name: 'children', type: 'ReactNode', description: 'A DropdownMenuTrigger and a DropdownMenuContent.' },
]

const triggerProps = [
  {
    name: 'asChild',
    type: 'boolean',
    default: 'false',
    description: 'Makes the one child, such as a `Button`, the trigger, instead of putting a `<button>` around it.',
  },
]

const contentProps = [
  {
    name: 'align',
    type: "'start' | 'center' | 'end'",
    default: "'start'",
    description: 'The edge of the trigger the menu lines up with. It opens above when only there is room, and scrolls when neither side has enough.',
  },
  { name: 'sideOffset', type: 'number', default: '4', description: 'Pixels between the trigger and the menu.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes, for example a width.' },
]

const itemProps = [
  { name: 'onSelect', type: '() => void', description: 'Called when the item is chosen, by click, Enter or Space. The menu then closes.' },
  { name: 'variant', type: "'default' | 'destructive'", default: "'default'", description: 'Tone. Use destructive for irreversible actions, and say so in the label.' },
  { name: 'disabled', type: 'boolean', default: 'false', description: 'The item cannot be chosen, and the arrow keys pass over it.' },
  { name: 'inset', type: 'boolean', default: 'false', description: 'Indents the text to line up with rows that have an icon or a check. A DropdownMenuLabel takes it too.' },
  { name: 'textValue', type: 'string', description: 'What typing finds the item by, in place of the text it shows.' },
]

const choiceProps = [
  { name: 'DropdownMenuGroup', type: 'div', description: 'Rows that belong together. Name it with aria-label, or aria-labelledby and the id of its label.' },
  { name: 'DropdownMenuShortcut', type: 'span', description: 'The keys that do the same, at the end of a row.' },
  { name: 'DropdownMenuCheckboxItem', type: 'checked, onCheckedChange', description: 'A row that is on or off. React only.' },
  { name: 'DropdownMenuRadioGroup', type: 'value, onValueChange', description: 'Rows of which one is chosen. React only.' },
  { name: 'DropdownMenuRadioItem', type: 'value', description: 'One of the rows of a DropdownMenuRadioGroup. React only.' },
  { name: 'DropdownMenuSub', type: 'div', description: 'A menu inside the menu, made of a DropdownMenuSubTrigger and a DropdownMenuSubContent. React only.' },
]

const usageCode = `import {
  Button,
  DropdownMenu,
  DropdownMenuTrigger,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuSeparator,
  DropdownMenuLabel,
} from '@refraction-ui/react'

interface AccountMenuProps {
  openProfile: () => void
  logOut: () => void
  deleteAccount: () => void
}

export function AccountMenu({ openProfile, logOut, deleteAccount }: AccountMenuProps) {
  return (
    <DropdownMenu>
      <DropdownMenuTrigger asChild>
        <Button variant="outline">Account</Button>
      </DropdownMenuTrigger>
      <DropdownMenuContent>
        <DropdownMenuLabel>My account</DropdownMenuLabel>
        <DropdownMenuItem onSelect={openProfile}>Profile</DropdownMenuItem>
        <DropdownMenuItem disabled>Billing</DropdownMenuItem>
        <DropdownMenuSeparator />
        <DropdownMenuItem onSelect={logOut}>Log out</DropdownMenuItem>
        <DropdownMenuItem variant="destructive" onSelect={deleteAccount}>Delete account</DropdownMenuItem>
      </DropdownMenuContent>
    </DropdownMenu>
  )
}`

const astroCode = `---
import {
  Button,
  DropdownMenu,
  DropdownMenuTrigger,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuSeparator,
  DropdownMenuLabel,
} from '@refraction-ui/astro'
---

<DropdownMenu>
  <DropdownMenuTrigger asChild>
    <Button variant="outline">Account</Button>
  </DropdownMenuTrigger>
  <DropdownMenuContent>
    <DropdownMenuLabel>My account</DropdownMenuLabel>
    <DropdownMenuItem id="profile">Profile</DropdownMenuItem>
    <DropdownMenuItem disabled>Billing</DropdownMenuItem>
    <DropdownMenuSeparator />
    <DropdownMenuItem id="log-out">Log out</DropdownMenuItem>
    <DropdownMenuItem id="delete-account" variant="destructive">Delete account</DropdownMenuItem>
  </DropdownMenuContent>
</DropdownMenu>

<script>
  document.querySelector('#log-out')?.addEventListener('click', () => {
    location.href = '/log-out'
  })
</script>`

const brandCode = `/* Once for the whole app: every menu, palette and list follows. */
:root {
  --rfr-menu-radius: 0;
  --rfr-menu-shadow: none;
  --rfr-menu-border: hsl(var(--foreground));
  --rfr-menu-item-height: 2.5rem;
  --rfr-menu-item-padding-x: 1rem;
  --rfr-menu-item-bg-active: hsl(var(--primary));
  --rfr-menu-item-fg-active: hsl(var(--primary-foreground));
}

/* Or one menu alone, through the className of its DropdownMenuContent. */
.dense-menu {
  --rfr-menu-item-height: 1.75rem;
}

/* A destructive item has two of its own. */
:root {
  --rfr-dropdown-menu-destructive-fg: hsl(var(--foreground));
  --rfr-dropdown-menu-destructive-bg-active: hsl(var(--foreground) / 0.1);
}

/* And the check or dot of a chosen row has one. */
:root {
  --rfr-dropdown-menu-indicator-fg: hsl(var(--primary));
}`

export default function DropdownMenuPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Dropdown Menu</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Actions that wait behind a button until they are needed, with headings, lines between groups, icons,
          shortcuts, checks and submenus.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          An account menu that starts at its button, and the actions of a document, which end at theirs.
        </p>
        <DropdownMenuExamples section="basic" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Choices and submenus</h2>
        <p className="text-sm text-muted-foreground">
          What a page shows, one choice of a few, and a menu inside the menu.
        </p>
        <DropdownMenuExamples section="choices" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Surface, rows, headings and shortcuts are custom properties, shared by every menu: this one, the context menu,
          the command palette and the lists of select and combobox. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">menuTokens</code> lists them all, and{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">dropdownMenuTokens</code> adds those of a destructive item and of a check.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>
            Opening with a key moves the focus to the first item, opening with a pointer to the menu, so no item looks
            chosen yet. The arrow keys, Home and End move it, and pass over disabled items.
          </li>
          <li>Typing the first letters of an item moves to it.</li>
          <li>The arrow that points away from the menu opens a submenu, the other one closes it. Both turn round where the text runs from right to left.</li>
          <li>Enter or Space chooses. Escape closes the menu, and the focus returns to the button.</li>
          <li>
            Give a button that shows only an icon an{' '}
            <code className="whitespace-nowrap text-xs bg-muted px-1 rounded-sm">aria-label</code>.
          </li>
        </ul>
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">DropdownMenu props</h2>
        <PropsTable props={rootProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">DropdownMenuTrigger props</h2>
        <PropsTable props={triggerProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">DropdownMenuContent props</h2>
        <PropsTable props={contentProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">DropdownMenuItem props</h2>
        <PropsTable props={itemProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">The other parts</h2>
        <PropsTable props={choiceProps} />
      </section>
    </div>
  )
}
