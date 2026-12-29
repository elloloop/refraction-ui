import { Button } from '@refraction-ui/react-button'
import {
  Sheet,
  SheetBody,
  SheetClose,
  SheetContent,
  SheetDescription,
  SheetFooter,
  SheetHeader,
  SheetOverlay,
  SheetTitle,
  SheetTrigger,
} from '@refraction-ui/react-sheet'
import type { Pair } from '../to-astro'

/** In Astro the panel has the side; in React the `Sheet` may have it too. */
const sheet = (defaultOpen: boolean) => (
  <Sheet defaultOpen={defaultOpen}>
    <SheetTrigger asChild>
      <Button variant="outline">Edit team</Button>
    </SheetTrigger>
    <SheetOverlay />
    <SheetContent side="bottom" withOverlay={false} showDragHandle>
      <SheetHeader>
        <SheetTitle>Edit team</SheetTitle>
        <SheetDescription>Everyone can see this.</SheetDescription>
      </SheetHeader>
      <SheetBody>
        <p>The name shows on every page.</p>
      </SheetBody>
      <SheetFooter>
        <SheetClose>Cancel</SheetClose>
        <Button>Save changes</Button>
      </SheetFooter>
    </SheetContent>
  </Sheet>
)

/** Without a title, named by the page, with the shade that comes with it. */
const plain = (
  <Sheet defaultOpen modal={false}>
    <SheetTrigger className="underline">Help</SheetTrigger>
    <SheetContent aria-label="Help">
      <p>Write to us.</p>
    </SheetContent>
  </Sheet>
)

const fromTheTop = (
  <Sheet defaultOpen>
    <SheetTrigger>News</SheetTrigger>
    <SheetContent side="top" showDragHandle aria-label="News">
      <p>The new library is open.</p>
    </SheetContent>
  </Sheet>
)

const pair = (example: typeof plain): Pair => ({ react: example, astro: example, unwrap: '[data-rfr-sheet]' })

export default pair(sheet(true))

export const closed = pair(sheet(false))

export const named = pair(plain)

export const top = pair(fromTheTop)
