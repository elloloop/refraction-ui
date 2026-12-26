import { DialogExample } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const dialogProps = [
  {
    name: 'open',
    type: 'boolean',
    description: 'Whether it is open, when your own state decides. Give it `onOpenChange` too.',
  },
  {
    name: 'defaultOpen',
    type: 'boolean',
    default: 'false',
    description: 'Whether it starts open, when it looks after itself.',
  },
  {
    name: 'onOpenChange',
    type: '(open: boolean) => void',
    description: 'Called when the trigger, a close button, the shade or Escape opens or closes it.',
  },
  {
    name: 'modal',
    type: 'boolean',
    default: 'true',
    description:
      'Whether the focus moves into the panel, stays there, and returns to the trigger when it closes. The page behind does not scroll in the meantime.',
  },
]

const parts = [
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
    description: 'Whether Escape closes it. With both off, give it a `DialogClose`: nothing else lets people out.',
  },
  {
    name: 'DialogTrigger',
    type: 'button',
    description: 'Opens the dialog. With `asChild` your own button is the trigger, instead of one inside another.',
  },
  {
    name: 'DialogOverlay',
    type: 'div',
    description: 'The shade over the window. A click on it closes the dialog. The panel may stand next to it or in it.',
  },
  {
    name: 'DialogContent',
    type: 'div',
    description:
      'The panel, in the middle of the window, or of what a phone’s keyboard leaves of it. It scrolls when it is higher than that.',
  },
  { name: 'DialogHeader', type: 'div', description: 'Title and description, one above the other.' },
  { name: 'DialogTitle', type: 'h2', description: 'What the dialog is about. A screen reader says it when the dialog opens.' },
  { name: 'DialogDescription', type: 'p', description: 'One or two sentences more, read after the title.' },
  { name: 'DialogFooter', type: 'div', description: 'The buttons: side by side, or on a phone one above the other with the main one first.' },
  { name: 'DialogClose', type: 'button', description: 'Closes the dialog. Give it the looks of a button with `buttonVariants`.' },
]

const usageCode = `import {
  Dialog,
  DialogTrigger,
  DialogOverlay,
  DialogContent,
  DialogHeader,
  DialogTitle,
  DialogDescription,
  DialogFooter,
  DialogClose,
  Button,
  buttonVariants,
} from '@refraction-ui/react'

export function DeleteProject({ onDelete }: { onDelete: () => void }) {
  return (
    <Dialog>
      <DialogTrigger asChild>
        <Button variant="outline">Delete project</Button>
      </DialogTrigger>
      <DialogOverlay />
      <DialogContent>
        <DialogHeader>
          <DialogTitle>Delete this project?</DialogTitle>
          <DialogDescription>
            Its files are removed for everyone. This cannot be undone.
          </DialogDescription>
        </DialogHeader>
        <DialogFooter>
          <DialogClose className={buttonVariants({ variant: 'outline' })}>
            Cancel
          </DialogClose>
          <DialogClose
            className={buttonVariants({ variant: 'destructive' })}
            onClick={onDelete}
          >
            Delete project
          </DialogClose>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  )
}`

const astroUsageCode = `---
import {
  Button,
  Dialog,
  DialogTrigger,
  DialogOverlay,
  DialogContent,
  DialogHeader,
  DialogTitle,
  DialogDescription,
  DialogFooter,
  DialogClose,
  buttonVariants,
} from '@refraction-ui/astro'
---

<Dialog>
  <DialogTrigger asChild>
    <Button variant="outline">Delete project</Button>
  </DialogTrigger>
  <DialogOverlay />
  <DialogContent>
    <DialogHeader>
      <DialogTitle>Delete this project?</DialogTitle>
      <DialogDescription>
        Its files are removed for everyone. This cannot be undone.
      </DialogDescription>
    </DialogHeader>
    <DialogFooter>
      <DialogClose class={buttonVariants({ variant: 'outline' })}>
        Cancel
      </DialogClose>
      <DialogClose
        id="delete-project"
        class={buttonVariants({ variant: 'destructive' })}
      >
        Delete project
      </DialogClose>
    </DialogFooter>
  </DialogContent>
</Dialog>`

const controlledCode = `import { useState, type FormEvent } from 'react'
import {
  Button,
  Dialog,
  DialogTrigger,
  DialogOverlay,
  DialogContent,
  DialogTitle,
  DialogFooter,
  DialogClose,
  Input,
  buttonVariants,
} from '@refraction-ui/react'

export function EditProfile({ onSave }: { onSave: (data: FormData) => void }) {
  const [open, setOpen] = useState(false)

  const save = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault()
    onSave(new FormData(event.currentTarget))
    setOpen(false)
  }

  return (
    <Dialog open={open} onOpenChange={setOpen}>
      <DialogTrigger asChild>
        <Button variant="outline">Edit profile</Button>
      </DialogTrigger>
      <DialogOverlay />
      <DialogContent>
        <DialogTitle>Edit profile</DialogTitle>
        <form onSubmit={save} className="space-y-5">
          <Input name="name" aria-label="Name" required />
          <DialogFooter>
            <DialogClose className={buttonVariants({ variant: 'outline' })}>
              Cancel
            </DialogClose>
            <Button type="submit">Save changes</Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  )
}`

const brandCode = `/* Once for the whole app, or on one dialog through its style or class. */
:root {
  --rfr-dialog-radius: 0;
  --rfr-dialog-width: 28rem;
  --rfr-dialog-padding-x: 2rem;
  --rfr-dialog-padding-y: 2rem;
  --rfr-dialog-border: hsl(var(--foreground));
  --rfr-dialog-shadow: none;
  --rfr-dialog-title-font-weight: 700;
  --rfr-dialog-overlay-bg: hsl(var(--primary) / 0.4);
}`

function Code({ children }: { children: React.ReactNode }) {
  return <code className="whitespace-nowrap text-xs bg-muted px-1 rounded-sm">{children}</code>
}

export default function DialogPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
          <span className="inline-flex items-center rounded-md bg-muted px-2 py-0.5 text-xs font-medium text-muted-foreground">
            Compound
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Dialog</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A panel over the page that asks one question or takes one small form, and waits for the answer.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          Each button opens one: a small form, a question before something is lost, and a long text that scrolls
          between its title and its button.
        </p>
        <DialogExample />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Closing it yourself</h2>
        <p className="text-sm text-muted-foreground">
          <Code>DialogClose</Code> closes at once. A form should close only once it is sent, so keep <Code>open</Code> in
          your own state.
        </p>
        <CodeBlock code={controlledCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Fill, outline, corners, shadow, width, room, type and the shade behind it are custom properties. Each one left
          out follows the theme; <Code>dialogTokens</Code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>Opening moves the focus to the first control in the panel. Tab stays inside until it closes.</li>
          <li>Escape or a click on the shade closes it, unless you turn that off, and the focus returns to the button that opened it.</li>
          <li>
            <Code>DialogTitle</Code> names the dialog for a screen reader. Without one, give <Code>DialogContent</Code> an{' '}
            <Code>aria-label</Code>.
          </li>
        </ul>
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Dialog props</h2>
        <PropsTable props={dialogProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Parts</h2>
        <p className="text-sm text-muted-foreground">Each takes the attributes of the element it is.</p>
        <PropsTable props={parts} />
      </section>
    </div>
  )
}
