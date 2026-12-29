import { ToastExamples, ToastActionExamples, ToastLooks } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const toastHookReturn = [
  { name: 'toast', type: '(message: string, opts?: ToastOptions) => string', description: 'Shows a toast and returns its id. `toast(message)` is enough for most.' },
  { name: 'dismiss', type: '(id: string) => void', description: 'Closes the toast with this id.' },
  { name: 'toasts', type: 'ReadonlyArray<ToastEntry>', description: 'The toasts that show now.' },
]

const toastVariantInfo = [
  { name: 'variant', type: "'default' | 'success' | 'error' | 'warning'", default: "'default'", description: 'Its tint and its icon.' },
  { name: 'duration', type: 'number', default: '4000', description: 'Milliseconds until it closes by itself. With `0` it stays. The countdown pauses while the toast is hovered or holds focus.' },
  { name: 'title', type: 'string', description: 'A few words above the message, announced first.' },
  { name: 'icon', type: 'ReactNode | false', description: 'Drawn in place of the icon that `success`, `error` and `warning` have. `false` leaves it out: then say the status in the words, because color alone does not tell it to everyone.' },
  { name: 'action', type: '{ label: string; onClick: () => void }', description: 'An action button such as Undo. Choosing it closes the toast, then runs `onClick` once. Give these toasts a longer `duration`, or `0`, so there is time to reach the button.' },
]

const toasterProps = [
  { name: 'aria-label', type: 'string', default: "'Notifications'", description: 'Name of the landmark region that the toaster is while it holds toasts. Translate it with the rest of your UI.' },
  { name: 'dismissLabel', type: 'string', default: "'Dismiss'", description: "Accessible name of each toast's dismiss button." },
]

const usageCode = `import { Button, ToastProvider, Toaster, useToast } from '@refraction-ui/react'

// Once, around the app
export function App() {
  return (
    <ToastProvider>
      <Drafts />
      <Toaster />
    </ToastProvider>
  )
}

function Drafts() {
  const { toast } = useToast()

  const save = async () => {
    await saveDraft()
    toast('Draft saved.', { variant: 'success' })
  }

  const remove = async () => {
    await deleteDraft()
    toast('It is no longer in your list.', {
      title: 'Draft deleted',
      duration: 6000,
      action: { label: 'Undo', onClick: restoreDraft },
    })
  }

  return (
    <>
      <Button onClick={save}>Save</Button>
      <Button variant="outline" onClick={remove}>Delete</Button>
    </>
  )
}`

const astroCode = `---
// The Toaster stands once on the page, best in the layout.
import { Button, Toaster } from '@refraction-ui/astro'
---

<Button id="delete">Delete</Button>
<Toaster />

<script>
  document.getElementById('delete')?.addEventListener('click', async () => {
    await deleteDraft()
    window.__rfr_toast?.({
      title: 'Draft deleted',
      message: 'It is no longer in your list.',
      duration: 6000,
      action: { label: 'Undo', onClick: restoreDraft },
    })
  })
</script>`

const brandCode = `/* Once for the whole app, or on any element around the toaster. */
:root {
  --rfr-toast-bg: hsl(var(--foreground));
  --rfr-toast-fg: hsl(var(--background));
  --rfr-toast-description-fg: hsl(var(--background) / 0.8);
  --rfr-toast-close-fg: hsl(var(--background));
  --rfr-toast-radius: 0;
  --rfr-toast-border-width: 0px;
  --rfr-toast-padding-x: 1.25rem;
  --rfr-toast-duration: 400ms;
}`

export default function ToastPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
          <span className="inline-flex items-center rounded-md bg-muted px-2 py-0.5 text-xs font-medium text-muted-foreground">Hook</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Toast</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A short message in the corner that says how something went, may offer a way back, and leaves by itself.
        </p>
      </div>

      {/* Live Example — first */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          Press a button to show a toast. It leaves after 4 seconds, but not while the pointer or the focus is on it.
        </p>
        <ToastExamples />
      </section>

      {/* Install */}
      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      {/* Code */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Variants</h2>
        <p className="text-sm text-muted-foreground">
          Each has its own icon, so the status does not hang on colour. These four are drawn in place.
        </p>
        <ToastLooks section="variants" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A way back</h2>
        <p className="text-sm text-muted-foreground">Delete a draft, then choose Undo in the toast to bring it back.</p>
        <ToastActionExamples />
      </section>

      {/* Branding */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Fill, tints, outline, corners, room, type, shadow and motion are custom properties. Each one left out follows the
          theme; <code className="text-xs bg-muted px-1 rounded-sm">toastTokens</code> lists them all.
        </p>
        <ToastLooks section="branded" />
        <CodeBlock code={brandCode} language="css" />
      </section>

      {/* Accessibility */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>The Toaster is a labelled landmark region, so screen-reader users can jump to it.</li>
          <li>Each new toast is announced once through a live region that is present from the start: errors interrupt (assertive), everything else waits its turn (polite). The announcement reads the title, the message and the action label.</li>
          <li>Success, error and warning each have an icon of their own, so a status is recognised without color. The icon is hidden from assistive technology; the words carry the message.</li>
          <li>The countdown pauses while a toast is hovered or holds keyboard focus, and resumes with the time it had left.</li>
          <li>Escape closes the focused toast. When a focused toast closes, focus returns to where it was before it entered the toasts.</li>
          <li>The action and dismiss buttons are native buttons with a visible focus ring for keyboard focus only. The dismiss glyph is hidden from assistive technology; the button is named by <code className="text-xs bg-muted px-1 rounded">dismissLabel</code>.</li>
          <li>Motion is turned off for users who prefer reduced motion.</li>
        </ul>
      </section>

      <div className="h-px bg-border" />

      {/* useToast return */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">What useToast() returns</h2>
        <PropsTable props={toastHookReturn} />
      </section>

      {/* Toast options */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Options of toast()</h2>
        <PropsTable props={toastVariantInfo} />
      </section>

      {/* Toaster props */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Toaster props</h2>
        <PropsTable props={toasterProps} />
      </section>
    </div>
  )
}
