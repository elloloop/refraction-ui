import type * as React from 'react'
import {
  Sheet,
  SheetClose,
  SheetDescription,
  SheetFooter,
  SheetHeader,
  SheetTitle,
  sheetContentVariants,
} from '@refraction-ui/react-sheet'
import { buttonVariants } from '@refraction-ui/react-button'
import { Scenery } from '../scenery'

/** What the components page shows for Sheet: a sheet from the bottom of a small screen, in place, so nothing covers the page. */
export default function Preview() {
  return (
    <Sheet open modal={false}>
      <div className="w-full max-w-72 overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-background">
        <Scenery scene="sea" wide className="h-16 w-full" />
        <div
          className={sheetContentVariants({ side: 'bottom', className: 'relative! inset-auto! z-auto! -mt-4 w-full! max-w-full!' })}
          style={
            {
              '--rfr-sheet-padding-x': '1.125rem',
              '--rfr-sheet-padding-y': '1rem',
              '--rfr-sheet-gap': '0.875rem',
            } as React.CSSProperties
          }
        >
          <SheetHeader className="text-start!">
            <SheetTitle>Share this picture</SheetTitle>
            <SheetDescription>Anyone with the link can see it.</SheetDescription>
          </SheetHeader>
          <SheetFooter className="flex-row! justify-end">
            <SheetClose className={buttonVariants({ variant: 'outline', size: 'sm' })}>Cancel</SheetClose>
            <SheetClose className={buttonVariants({ size: 'sm' })}>Copy link</SheetClose>
          </SheetFooter>
        </div>
      </div>
    </Sheet>
  )
}
