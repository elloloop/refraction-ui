import { KeyboardShortcutExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'
const code = 'rounded-sm bg-muted px-1 font-mono text-xs'

const badgeProps = [
  { name: 'keys', type: 'string[]', description: "The keys, as in `['Ctrl', 'K']`." },
  { name: 'platform', type: 'boolean', default: 'true', description: 'Writes the keys with the signs of a Mac on a Mac, as in ⌘K. `false` writes words everywhere.' },
  { name: 'className', type: 'string', description: 'Classes for the badge.' },
]
const listenerProps = [
  { name: 'keys', type: 'string[]', description: 'Any of `Ctrl`, `Alt`, `Shift` and `Meta`, and one key.' },
  { name: 'onTrigger', type: '() => void', description: 'Called when the keys are pressed together. In Astro, listen for `rfr-shortcut-trigger`.' },
  { name: 'enabled', type: 'boolean', default: 'true', description: 'Whether the keys are listened for.' },
  { name: 'preventDefault', type: 'boolean', default: 'true', description: 'Keeps the browser from acting on the same keys.' },
]
const hintProps = [
  { name: 'shortcut', type: 'string', description: 'The keys in one string, as in `Alt+N`.' },
  { name: 'action', type: 'string', description: 'In place of `shortcut`: a common action, such as `save`, `search` or `undo`, with its usual keys.' },
  { name: 'platform', type: 'boolean', default: 'true', description: 'As for ShortcutBadge.' },
  { name: 'className', type: 'string', description: 'Classes for the box that holds the badge, to put it elsewhere.' },
]

const usageCode = `import { useState } from 'react'
import { Button, KeyboardShortcut, ShortcutBadge } from '@refraction-ui/react'

export function StarButton() {
  const [starred, setStarred] = useState(false)
  const toggle = () => setStarred(!starred)

  return (
    <>
      <KeyboardShortcut keys={['S']} onTrigger={toggle} />
      <Button variant="ghost" onClick={toggle}>
        {starred ? 'Remove star' : 'Star'} <ShortcutBadge keys={['S']} />
      </Button>
    </>
  )
}`
const astroUsageCode = `---
import { Button, KeyboardShortcut, ShortcutBadge } from '@refraction-ui/astro'
---

<KeyboardShortcut keys={['S']} />
<Button id="star" variant="ghost">
  Star <ShortcutBadge keys={['S']} />
</Button>

<script>
  const star = document.querySelector('#star')
  document.addEventListener('rfr-shortcut-trigger', (event) => {
    if (event.detail.keys[0] === 'S') star.click()
  })
</script>`
const hintsCode = `import { Button, ShortcutHint, ShortcutProvider, useShortcut } from '@refraction-ui/react'

function NewFolder({ onCreate }: { onCreate: () => void }) {
  useShortcut({ shortcut: 'Alt+N', onTrigger: onCreate, description: 'New folder' })

  return (
    <Button variant="outline" className="relative w-full justify-start" onClick={onCreate}>
      New folder
      <ShortcutHint shortcut="Alt+N" />
    </Button>
  )
}

export function Actions({ onCreate }: { onCreate: () => void }) {
  return (
    <ShortcutProvider>
      <NewFolder onCreate={onCreate} />
    </ShortcutProvider>
  )
}`
const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-keyboard-shortcut-bg: hsl(var(--foreground));
  --rfr-keyboard-shortcut-fg: hsl(var(--background));
  --rfr-keyboard-shortcut-border: transparent;
  --rfr-keyboard-shortcut-radius: 9999px;
  --rfr-keyboard-shortcut-font-family: var(--font-mono);
}`
export default function KeyboardShortcutPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Keyboard Shortcut</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Shows which keys to press, and listens for them. A Mac gets its own signs, everyone else gets words.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Beside a command</h2>
        <p className="text-sm text-muted-foreground">
          A badge says how to do the same thing from the keyboard. It is hidden from screen readers, so the command
          needs a name of its own.
        </p>
        <KeyboardShortcutExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>KeyboardShortcut</code> draws nothing and listens on the whole page. Press S, U or E to
          act on this message. A letter on its own is left alone while someone types in a field.
        </p>
        <KeyboardShortcutExamples section="listening" />
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
        <p className="text-sm text-muted-foreground">
          <code className={code}>Meta</code> is ⌘ on a Mac and the Windows key elsewhere, so give{' '}
          <code className={code}>Ctrl</code> to everyone who is not on a Mac.
        </p>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Only while Alt is held</h2>
        <p className="text-sm text-muted-foreground">
          Hold Alt, or Option on a Mac, to see the keys. A <code className={code}>ShortcutHint</code> stands at the end
          of the nearest positioned element and shows inside a <code className={code}>ShortcutProvider</code>. Both are
          for React, as is the <code className={code}>useShortcut</code> hook.
        </p>
        <KeyboardShortcutExamples section="hints" />
        <CodeBlock code={hintsCode} language="tsx" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The look of a key and of the plus sign are custom properties. Each one left out follows the theme;{' '}
          <code className={code}>keyboardShortcutTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">ShortcutBadge props</h2>
        <PropsTable props={badgeProps} />
      </section>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">KeyboardShortcut props</h2>
        <PropsTable props={listenerProps} />
      </section>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">ShortcutHint props</h2>
        <PropsTable props={hintProps} />
      </section>
    </div>
  )
}
