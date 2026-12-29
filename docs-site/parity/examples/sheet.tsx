import * as React from 'react'
import { Button, buttonVariants } from '@refraction-ui/react-button'
import {
  Sheet,
  SheetBody,
  SheetClose,
  SheetContent,
  SheetDescription,
  SheetFooter,
  SheetHeader,
  SheetTitle,
  SheetTrigger,
} from '@refraction-ui/react-sheet'
import { Input } from '@refraction-ui/react-input'
import type { Examples } from '../main'

interface Shown {
  trigger: string
  title?: string
  description?: string
  main?: string
  side?: 'left' | 'right' | 'top' | 'bottom'
  handle?: boolean
  children: React.ReactNode
}

const Example = ({ trigger, title, description, main, side = 'right', handle = false, children }: Shown) => (
  <Sheet side={side}>
    <SheetTrigger asChild><Button variant="outline">{trigger}</Button></SheetTrigger>
    <SheetContent showDragHandle={handle}>
      {title && (
        <SheetHeader>
          <SheetTitle>{title}</SheetTitle>
          {description && <SheetDescription>{description}</SheetDescription>}
        </SheetHeader>
      )}
      <SheetBody>{children}</SheetBody>
      {main && (
        <SheetFooter>
          <SheetClose className={buttonVariants({ variant: 'outline' })}>Cancel</SheetClose>
          <SheetClose className={buttonVariants()}>{main}</SheetClose>
        </SheetFooter>
      )}
    </SheetContent>
  </Sheet>
)

const fields = (
  <div className="space-y-4">
    <Input aria-label="Owner" placeholder="Owner" />
    <Input aria-label="Label" placeholder="Label" />
  </div>
)

const examples: Examples = {
  right: () => (
    <Example trigger="Filters" title="Filters" description="Only what matches is listed." main="Apply filters">
      {fields}
    </Example>
  ),
  left: () => (
    <Example trigger="Open menu" title="Workspace" side="left">
      <p>Projects, members and settings of Ada Lovelace.</p>
    </Example>
  ),
  top: () => (
    <Example trigger="Show notice" title="Planned maintenance" description="Saturday from 02:00 to 03:00 UTC." side="top" handle main="Remind me">
      <p>Editing is paused for that hour.</p>
    </Example>
  ),
  bottom: () => (
    <Example trigger="Share" title="Share this project" description="Anyone with the link can read it." side="bottom" handle main="Copy link">
      {fields}
    </Example>
  ),
  long: () => (
    <Example trigger="Read terms" title="Terms of the workspace and everything that is kept in it" side="bottom" main="Accept">
      <div>
        {Array.from({ length: 32 }, (_, i) => (
          <p key={i}>{`${i + 1}. Members keep what they write.`}</p>
        ))}
      </div>
    </Example>
  ),
  bare: () => (
    <Example trigger="Details">
      <p>Grace Hopper joined on 9 December 2025.</p>
    </Example>
  ),
}
export default examples
