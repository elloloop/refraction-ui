'use client'

import { useState } from 'react'
import {
  Sheet,
  SheetTrigger,
  SheetOverlay,
  SheetContent,
  SheetHeader,
  SheetFooter,
  SheetTitle,
  SheetDescription,
  SheetClose,
  sheetContentVariants,
  type SheetSide,
} from '@refraction-ui/react-sheet'
import { Button, buttonVariants } from '@refraction-ui/react-button'
import { Input } from '@refraction-ui/react-input'
import { Letter } from '../cast'

interface SheetExamplesProps {
  section: 'basic' | 'sides'
}

const field = 'flex flex-col gap-1.5 text-sm font-medium text-foreground'

const Form = () => (
  <>
    <SheetHeader>
      <SheetTitle>Edit team</SheetTitle>
      <SheetDescription>Everyone at Northwind can see this.</SheetDescription>
    </SheetHeader>
    <div className="flex flex-col gap-4">
      <label className={field}>
        Name
        <Input defaultValue="Harbour office" />
      </label>
      <label className={field}>
        Email
        <Input type="email" defaultValue="harbour@example.com" />
      </label>
    </div>
    <SheetFooter>
      <SheetClose className={buttonVariants({ variant: 'outline' })}>Cancel</SheetClose>
      <SheetClose className={buttonVariants()}>Save changes</SheetClose>
    </SheetFooter>
  </>
)

/** An open sheet against the edge of a small page, where a real one lies over the whole of it. */
function InPlace() {
  const [open, setOpen] = useState(true)
  return (
    <Sheet open={open} onOpenChange={setOpen} modal={false}>
      <div className="relative h-[26rem] overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-background">
        <div className="p-6">
          <div className="mb-4 flex items-center justify-between gap-4">
            <p className="font-semibold text-foreground">Harbour office</p>
            <Button variant="outline" size="sm" onClick={() => setOpen(true)}>
              Edit team
            </Button>
          </div>
          <Letter who="grace" line="Runs the office and holds the keys" />
          <Letter who="alan" line="Keeps the tide tables" />
          <Letter who="margaret" line="Looks after both lights" />
          <Letter who="edsger" line="Plans who moors where" />
        </div>
        <SheetOverlay className="absolute!" />
        {open && (
          <div
            role="dialog"
            aria-label="Edit team"
            className={sheetContentVariants({ side: 'right', className: 'absolute!' })}
          >
            <Form />
          </div>
        )}
      </div>
    </Sheet>
  )
}

export function SheetExamples({ section }: SheetExamplesProps) {
  if (section === 'basic') {
    return (
      <div className="space-y-4 rounded-xl border border-border bg-card p-4 sm:p-8">
        <InPlace />
        <div className="flex justify-center">
          <Sheet>
            <SheetTrigger className={buttonVariants()}>Open it over this page</SheetTrigger>
            <SheetContent>
              <Form />
            </SheetContent>
          </Sheet>
        </div>
      </div>
    )
  }

  const sides: SheetSide[] = ['top', 'right', 'bottom', 'left']
  return (
    <div className="rounded-xl border border-border bg-card p-8">
      <div className="flex flex-wrap justify-center gap-3">
        {sides.map((side) => (
          <Sheet key={side} side={side}>
            <SheetTrigger className={buttonVariants({ variant: 'outline' })}>From the {side}</SheetTrigger>
            <SheetContent>
              <Form />
            </SheetContent>
          </Sheet>
        ))}
      </div>
    </div>
  )
}
