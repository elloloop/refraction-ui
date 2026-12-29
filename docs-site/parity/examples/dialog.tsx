import * as React from 'react'
import { Button, buttonVariants } from '@refraction-ui/react-button'
import {
  Dialog,
  DialogClose,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogOverlay,
  DialogTitle,
  DialogTrigger,
} from '@refraction-ui/react-dialog'
import { Input } from '@refraction-ui/react-input'
import type { Examples } from '../main'

interface Shown {
  trigger: string
  title: string
  description: string
  main: string
  destructive?: boolean
  children?: React.ReactNode
}

const Example = ({ trigger, title, description, main, destructive = false, children }: Shown) => (
  <Dialog>
    <DialogTrigger asChild><Button variant="outline">{trigger}</Button></DialogTrigger>
    <DialogOverlay />
    <DialogContent>
      <DialogHeader>
        <DialogTitle>{title}</DialogTitle>
        <DialogDescription>{description}</DialogDescription>
      </DialogHeader>
      {children}
      <DialogFooter>
        <DialogClose className={buttonVariants({ variant: 'outline' })}>Cancel</DialogClose>
        <DialogClose className={buttonVariants({ variant: destructive ? 'destructive' : 'default' })}>{main}</DialogClose>
      </DialogFooter>
    </DialogContent>
  </Dialog>
)

const examples: Examples = {
  confirm: () => (
    <Example
      trigger="Delete project"
      title="Delete this project?"
      description="Its 12 files and all of their comments are removed for everyone. This cannot be undone."
      main="Delete it"
      destructive
    />
  ),
  form: () => (
    <Example trigger="Edit profile" title="Edit profile" description="Everyone in the workspace can see this." main="Save changes">
      <div className="space-y-4">
        <Input aria-label="Display name" placeholder="Display name" />
        <Input aria-label="Email" placeholder="ada@example.com" />
      </div>
    </Example>
  ),
  long: () => (
    <Example
      trigger="Move documents"
      title="Move the quarterly planning documents and everything linked from them to another workspace?"
      description="People who can open them today keep their access until the end of the month. After that they need to be added by hand, one by one, by somebody who looks after the new workspace."
      main="Move documents and ask people to confirm"
    />
  ),
}
export default examples
