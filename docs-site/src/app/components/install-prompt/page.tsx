import { InstallPromptExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const installProps = [
  { name: 'message', type: 'string', default: "'Install this app for a better experience'", description: 'The text of the banner.' },
  { name: 'installLabel', type: 'string', default: "'Install'", description: 'Label of the button that asks the browser to install.' },
  { name: 'dismissLabel', type: 'string', default: "'Dismiss'", description: 'Label of the button that closes the banner for good.' },
  { name: 'delay', type: 'number', default: '3000', description: 'Milliseconds to wait before the banner may show. It never shows before the browser offers to install, and with 0 it shows right then.' },
  { name: 'storageKey', type: 'string', default: "'rfr-install-dismissed'", description: 'Key in `localStorage` that remembers a dismissed banner.' },
  { name: 'onInstall', type: '() => void', description: 'Called when the install button is pressed. Astro sends `rfr-install-prompt-install`.' },
  { name: 'onDismiss', type: '() => void', description: 'Called when the banner is dismissed. Astro sends `rfr-install-prompt-dismiss`.' },
  { name: 'aria-label', type: 'string', default: "'Install application'", description: 'What a screen reader calls the banner.' },
  { name: 'className', type: 'string', description: 'Classes for the banner.' },
]

const usageCode = `import { InstallPrompt } from '@refraction-ui/react'

export function App() {
  return (
    <>
      <main>…</main>
      <InstallPrompt
        message="Install Northwind to read your walks and maps without a connection"
        dismissLabel="Not now"
      />
    </>
  )
}`

const astroCode = `---
import { InstallPrompt } from '@refraction-ui/astro'
---

<InstallPrompt
  message="Install Northwind to read your walks and maps without a connection"
  dismissLabel="Not now"
/>`

const brandCode = `/* Once for the whole app. The buttons follow --rfr-button-*. */
:root {
  --rfr-install-prompt-bg: hsl(var(--primary-soft));
  --rfr-install-prompt-fg: hsl(var(--primary-soft-foreground));
  --rfr-install-prompt-border: transparent;
  --rfr-install-prompt-width: 48rem;
  --rfr-install-prompt-padding-y: 1.25rem;
}`

export default function InstallPromptPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Install Prompt</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A banner along the bottom of the screen that offers to install your web app. It waits until the browser allows it,
          and stays away once it was dismissed.
        </p>
      </div>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">At the foot of the page</h2>
        <p className="text-sm text-muted-foreground">
          In your app the banner sits at the bottom of the window. Here it stays inside the frame, and shows without waiting
          for the browser.
        </p>
        <InstallPromptExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          Put it once in the layout of your site. Some browsers never offer to install, and there it never shows.
        </p>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Color, line, room, width and type of the banner are custom properties. Each one left out follows the theme;{' '}
          <code className="rounded-sm bg-muted px-1 font-mono text-xs">installPromptTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={installProps} />
      </section>
    </div>
  )
}
