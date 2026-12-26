'use client'

import * as React from 'react'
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
} from '@refraction-ui/react-dialog'
import { Button, buttonVariants } from '@refraction-ui/react-button'
import { Input } from '@refraction-ui/react-input'
import { Textarea } from '@refraction-ui/react-textarea'
import { Face, Glyph } from '../cast'

const label = 'block text-sm font-medium text-foreground'

const CHANGES = [
  { name: 'Files', lines: ['They open where you left them.', 'The list sorts by any column.', 'Exports keep their page numbers.'] },
  { name: 'Search', lines: ['It looks inside attachments.', 'Results show who changed a file last.', 'A search can be saved and shared.'] },
  { name: 'Comments', lines: ['Several can be resolved at once.', 'A reply can hold a picture.', 'Links to a comment open at its place in the text.'] },
  { name: 'Sharing', lines: ['Links show who can open them.', 'Access can end on a date.', 'Guests see only the folder they were asked to.'] },
]

/** One thing with its button, as on a settings page. */
function Row({ picture, name, line, children }: { picture: React.ReactNode; name: string; line: string; children: React.ReactNode }) {
  return (
    <li className="flex flex-wrap items-center gap-x-4 gap-y-3 px-5 py-4">
      <span className="grid size-10 shrink-0 place-items-center">{picture}</span>
      <span className="min-w-0 flex-1">
        <span className="block truncate text-sm font-medium text-foreground">{name}</span>
        <span className="block truncate text-sm text-muted-foreground">{line}</span>
      </span>
      {children}
    </li>
  )
}

const Tile = ({ children }: { children: React.ReactNode }) => (
  <span className="grid size-10 place-items-center rounded-md bg-muted text-muted-foreground">{children}</span>
)

/** It is told when to be open, so that it closes once the form is sent, and not with an empty name. */
function EditProfile({ name, onSave }: { name: string; onSave: (name: string) => void }) {
  const [open, setOpen] = React.useState(false)

  const save = (event: React.FormEvent<HTMLFormElement>) => {
    event.preventDefault()
    onSave(String(new FormData(event.currentTarget).get('name')))
    setOpen(false)
  }

  return (
    <Dialog open={open} onOpenChange={setOpen}>
      <DialogTrigger asChild>
        <Button variant="outline" size="sm">Edit profile</Button>
      </DialogTrigger>
      <DialogOverlay />
      <DialogContent>
        <DialogHeader>
          <DialogTitle>Edit profile</DialogTitle>
          <DialogDescription>Everyone in the workspace can see this.</DialogDescription>
        </DialogHeader>
        <form onSubmit={save} className="space-y-5">
          <div className="space-y-4">
            <div className="space-y-1.5">
              <label htmlFor="dialog-example-name" className={label}>Name</label>
              <Input id="dialog-example-name" name="name" required defaultValue={name} />
            </div>
            <div className="space-y-1.5">
              <label htmlFor="dialog-example-about" className={label}>About</label>
              <Textarea id="dialog-example-about" name="about" rows={3} placeholder="What should people know about you?" />
            </div>
          </div>
          <DialogFooter>
            <DialogClose className={buttonVariants({ variant: 'outline' })}>Cancel</DialogClose>
            <Button type="submit">Save changes</Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  )
}

export function DialogExample() {
  const [name, setName] = React.useState('Ada Lovelace')

  return (
    <ul className="divide-y divide-border rounded-lg border border-border bg-card">
      <Row picture={<Face who="ada" size="md" />} name={name} line="ada@example.com">
        <EditProfile name={name} onSave={setName} />
      </Row>

      <Row picture={<Tile><Glyph name="folder" className="size-5" /></Tile>} name="Autumn campaign" line="12 files, shared with the team">
        <Dialog>
          <DialogTrigger asChild>
            <Button variant="outline" size="sm">Delete project</Button>
          </DialogTrigger>
          <DialogOverlay />
          <DialogContent>
            <DialogHeader>
              <DialogTitle>Delete Autumn campaign?</DialogTitle>
              <DialogDescription>
                Its 12 files and all of their comments are removed for everyone. This cannot be undone.
              </DialogDescription>
            </DialogHeader>
            <DialogFooter>
              <DialogClose className={buttonVariants({ variant: 'outline' })}>Cancel</DialogClose>
              <DialogClose className={buttonVariants({ variant: 'destructive' })}>Delete project</DialogClose>
            </DialogFooter>
          </DialogContent>
        </Dialog>
      </Row>

      <Row picture={<Tile><Glyph name="bolt" className="size-5" /></Tile>} name="Version 2.4" line="Installed on June 4">
        <Dialog>
          <DialogTrigger asChild>
            <Button variant="outline" size="sm">What changed</Button>
          </DialogTrigger>
          <DialogOverlay />
          <DialogContent>
            <DialogHeader>
              <DialogTitle>What changed in version 2.4</DialogTitle>
              <DialogDescription>Your files and links stay as they are.</DialogDescription>
            </DialogHeader>
            {/* It can have the focus, so that the arrow keys scroll it. */}
            <div
              role="region"
              aria-label="Changes"
              tabIndex={0}
              className="max-h-64 space-y-5 overflow-y-auto rounded-md border border-border p-4 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ring"
            >
              {CHANGES.map((group) => (
                <section key={group.name}>
                  <h3 className="text-sm font-semibold">{group.name}</h3>
                  <ul className="mt-2 list-disc space-y-1.5 pl-5 text-sm text-muted-foreground">
                    {group.lines.map((line) => (
                      <li key={line}>{line}</li>
                    ))}
                  </ul>
                </section>
              ))}
            </div>
            <DialogFooter>
              <DialogClose className={buttonVariants()}>Got it</DialogClose>
            </DialogFooter>
          </DialogContent>
        </Dialog>
      </Row>
    </ul>
  )
}
