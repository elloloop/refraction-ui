import { Button } from '@refraction-ui/react-button'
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
import type { Pair } from '../to-astro'

const dialog = (defaultOpen: boolean) => (
  <Dialog defaultOpen={defaultOpen}>
    <DialogTrigger asChild>
      <Button variant="outline">Delete project</Button>
    </DialogTrigger>
    <DialogOverlay />
    <DialogContent>
      <DialogHeader>
        <DialogTitle>Delete this project?</DialogTitle>
        <DialogDescription>Its files go with it.</DialogDescription>
      </DialogHeader>
      <DialogFooter>
        <DialogClose>Keep it</DialogClose>
        <Button variant="destructive">Delete</Button>
      </DialogFooter>
    </DialogContent>
  </Dialog>
)

/** Without a title, named by the page. */
const plain = (
  <Dialog defaultOpen modal={false}>
    <DialogTrigger className="underline">Help</DialogTrigger>
    <DialogContent aria-label="Help">
      <p>Write to us.</p>
    </DialogContent>
  </Dialog>
)

const pair = (example: typeof plain): Pair => ({ react: example, astro: example, unwrap: '[data-rfr-dialog]' })

export default pair(dialog(true))

export const closed = pair(dialog(false))

export const named = pair(plain)
