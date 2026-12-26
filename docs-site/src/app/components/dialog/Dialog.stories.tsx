import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import {
  Dialog,
  DialogTrigger,
  DialogOverlay,
  DialogContent,
  DialogHeader,
  DialogTitle,
  DialogDescription,
  DialogFooter,
  DialogClose,
  dialogContentVariants,
  overlayStyles,
} from '@refraction-ui/react-dialog'
import { Button, buttonVariants } from '@refraction-ui/react-button'
import { Input } from '@refraction-ui/react-input'
import { Textarea } from '@refraction-ui/react-textarea'

const meta: Meta<typeof Dialog> = {
  title: 'Feedback/Dialog',
  component: Dialog,
  argTypes: {},
}

export default meta

type Story = StoryObj<typeof Dialog>

const label = 'block text-sm font-medium text-foreground'

export const ConfirmDialog: Story = {
  render: (args) => (
    <Dialog {...args}>
      <DialogTrigger asChild>
        <Button variant="outline">Delete project</Button>
      </DialogTrigger>
      <DialogOverlay>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>Delete this project?</DialogTitle>
            <DialogDescription>
              Its 12 files and all of their comments are removed for everyone. This cannot be undone.
            </DialogDescription>
          </DialogHeader>
          <DialogFooter>
            <DialogClose className={buttonVariants({ variant: 'outline' })}>Cancel</DialogClose>
            <DialogClose className={buttonVariants({ variant: 'destructive' })}>Delete project</DialogClose>
          </DialogFooter>
        </DialogContent>
      </DialogOverlay>
    </Dialog>
  ),
}

export const FormDialog: Story = {
  render: (args) => (
    <Dialog {...args}>
      <DialogTrigger asChild>
        <Button>Edit profile</Button>
      </DialogTrigger>
      <DialogOverlay>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>Edit profile</DialogTitle>
            <DialogDescription>Everyone in the workspace can see this.</DialogDescription>
          </DialogHeader>
          <div className="space-y-4">
            <div className="space-y-1.5">
              <label htmlFor="dialog-story-name" className={label}>Display name</label>
              <Input id="dialog-story-name" defaultValue="Design team" />
            </div>
            <div className="space-y-1.5">
              <label htmlFor="dialog-story-email" className={label}>Email</label>
              <Input id="dialog-story-email" type="email" defaultValue="design@example.com" />
            </div>
            <div className="space-y-1.5">
              <label htmlFor="dialog-story-about" className={label}>About</label>
              <Textarea id="dialog-story-about" rows={3} placeholder="What should people know about you?" />
            </div>
          </div>
          <DialogFooter>
            <DialogClose className={buttonVariants({ variant: 'outline' })}>Cancel</DialogClose>
            <DialogClose className={buttonVariants()}>Save changes</DialogClose>
          </DialogFooter>
        </DialogContent>
      </DialogOverlay>
    </Dialog>
  ),
}

export const ChildTrigger = {
  render: () => (
    <Dialog>
      <DialogTrigger asChild><button type="button" className={buttonVariants({ variant: 'outline' })}>Open child trigger</button></DialogTrigger>
      <DialogOverlay />
      <DialogContent><DialogTitle>Child trigger dialog</DialogTitle></DialogContent>
    </Dialog>
  ),
}

/** Use Tab/Shift+Tab, then Escape: focus returns to the opening button. */
export const KeyboardFocus: Story = {
  render: () => (
    <Dialog>
      <DialogTrigger asChild><Button variant="outline">Open keyboard example</Button></DialogTrigger>
      <DialogOverlay />
      <DialogContent>
        <DialogTitle>Keyboard focus</DialogTitle>
        <button type="button" hidden>Hidden control</button>
        <Input aria-label="Display name" placeholder="Display name" />
        <DialogClose className={buttonVariants()}>Done</DialogClose>
      </DialogContent>
    </Dialog>
  ),
}

/** An open dialog's panel, laid out in place instead of over the page. The shade in front of it is `overlayStyles`. */
function Panel({ name, className = '', children }: { name: string; className?: string; children: React.ReactNode }) {
  return (
    <Dialog open modal={false}>
      <div
        role="dialog"
        aria-label={name}
        className={dialogContentVariants({ className: `relative! inset-auto! translate-none! ${className}` })}
      >
        {children}
      </div>
    </Dialog>
  )
}

const Actions = ({ main = 'Save changes', destructive = false }: { main?: string; destructive?: boolean }) => (
  <DialogFooter>
    <DialogClose className={buttonVariants({ variant: 'outline' })}>Cancel</DialogClose>
    <DialogClose className={buttonVariants({ variant: destructive ? 'destructive' : 'default' })}>{main}</DialogClose>
  </DialogFooter>
)

const Confirm = () => (
  <>
    <DialogHeader>
      <DialogTitle>Delete this project?</DialogTitle>
      <DialogDescription>Its 12 files and all of their comments are removed for everyone.</DialogDescription>
    </DialogHeader>
    <Actions main="Delete project" destructive />
  </>
)

/** Open over the page, with a form, with long words, longer than its room, and narrow. */
export const Everything: Story = {
  render: () => (
    <div className="space-y-8">
      <Dialog open modal={false}>
        <div className="relative flex min-h-72 items-center justify-center overflow-hidden rounded-lg border border-border p-6">
          <div className="absolute inset-0 space-y-3 p-6 text-sm text-foreground" aria-hidden="true">
            <p className="text-lg font-semibold">Projects</p>
            {['Website', 'Handbook', 'Research', 'Launch plan', 'Archive'].map((name) => (
              <p key={name} className="border-b border-border pb-3">{name}</p>
            ))}
          </div>
          <div className={`${overlayStyles} absolute!`} />
          <Panel name="Over the page"><Confirm /></Panel>
        </div>
      </Dialog>

      <Panel name="Form">
        <DialogHeader>
          <DialogTitle>Edit profile</DialogTitle>
          <DialogDescription>Everyone in the workspace can see this.</DialogDescription>
        </DialogHeader>
        <div className="space-y-4">
          <div className="space-y-1.5">
            <label htmlFor="dialog-all-name" className={label}>Display name</label>
            <Input id="dialog-all-name" defaultValue="Design team" />
          </div>
          <div className="space-y-1.5">
            <label htmlFor="dialog-all-about" className={label}>About</label>
            <Textarea id="dialog-all-about" rows={2} placeholder="What should people know about you?" />
          </div>
        </div>
        <Actions />
      </Panel>

      <Panel name="Long words">
        <DialogHeader>
          <DialogTitle>Move the quarterly planning documents and everything linked from them to another workspace?</DialogTitle>
          <DialogDescription>
            People who can open them today keep their access until the end of the month. After that they need to be
            added at https://example.com/workspaces/quarterly-planning-documents-and-everything-linked-from-them.
          </DialogDescription>
        </DialogHeader>
        <Actions main="Move documents and ask people to confirm" />
      </Panel>

      <Panel name="Longer than its room" className="max-h-64!">
        <DialogHeader>
          <DialogTitle>What changed</DialogTitle>
        </DialogHeader>
        <div className="space-y-3 text-sm">
          {['Files open where you left them.', 'Search looks inside attachments.', 'Comments can be resolved in bulk.', 'Exports keep their page numbers.', 'Links show who can open them.', 'Tables sort by any column.'].map((line) => (
            <p key={line}>{line}</p>
          ))}
        </div>
        <Actions main="Got it" />
      </Panel>

      <div className="flex flex-wrap items-start gap-6">
        <div className="w-72"><Panel name="Narrow" className="w-full!"><Confirm /></Panel></div>
        <div className="w-72">
          <Panel name="Title only" className="w-full!">
            <DialogTitle>Link copied</DialogTitle>
            <DialogClose className={buttonVariants()}>Done</DialogClose>
          </Panel>
        </div>
      </div>
    </div>
  ),
}

/** A brand's own dialog, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      style={{
        '--rfr-dialog-overlay-bg': 'hsl(var(--primary) / 0.35)',
        '--rfr-dialog-radius': '0px',
        '--rfr-dialog-border': 'hsl(var(--foreground))',
        '--rfr-dialog-border-width': '2px',
        '--rfr-dialog-shadow': '8px 8px 0 hsl(var(--foreground))',
        '--rfr-dialog-width': '26rem',
        '--rfr-dialog-padding-x': '2rem',
        '--rfr-dialog-padding-y': '1.75rem',
        '--rfr-dialog-title-font-size': '1.5rem',
        '--rfr-dialog-title-font-weight': '800',
        '--rfr-dialog-description-fg': 'hsl(var(--foreground))',
        '--rfr-dialog-footer-gap': '1rem',
        '--rfr-button-radius': '0px',
      } as React.CSSProperties}
    >
      <Dialog open modal={false}>
        <div className="relative flex items-center justify-center p-10">
          <div className={`${overlayStyles} absolute!`} />
          <Panel name="Branded"><Confirm /></Panel>
        </div>
      </Dialog>
    </div>
  ),
}
