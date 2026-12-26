'use client'

import { useState, type FormEvent } from 'react'
import { Popover, PopoverTrigger, PopoverContent, PopoverClose } from '@refraction-ui/react-popover'
import { Button, buttonVariants } from '@refraction-ui/react-button'
import { Input } from '@refraction-ui/react-input'
import { Glyph } from '../cast'
import { ShareContent } from './share'

interface PopoverExamplesProps {
  section: 'basic' | 'form' | 'sides' | 'sheet'
}

const SIDES = ['top', 'right', 'bottom', 'left'] as const

export function PopoverExamples({ section }: PopoverExamplesProps) {
  if (section === 'basic') return <Share />
  if (section === 'form') return <Rename />
  if (section === 'sheet') return <Filter />
  if (section === 'sides') {
    return (
      <div className="flex flex-wrap justify-center gap-3 rounded-xl border border-border bg-card p-8">
        {SIDES.map((side) => (
          <Popover key={side} placement={side}>
            <PopoverTrigger className={`${buttonVariants({ variant: 'outline' })} capitalize`}>{side}</PopoverTrigger>
            <PopoverContent aria-label="Storage" className="w-52">
              <p className="text-sm font-medium leading-5">12 GB of 15 GB used</p>
              <p className="text-sm leading-5 text-muted-foreground">Photos take the most room.</p>
            </PopoverContent>
          </Popover>
        ))}
      </div>
    )
  }

  return null
}

function Share() {
  const [copied, setCopied] = useState(false)

  return (
    <div className="flex justify-center rounded-xl border border-border bg-card p-8">
      <Popover onOpenChange={() => setCopied(false)}>
        <PopoverTrigger className={buttonVariants({ variant: 'outline' })}>Share</PopoverTrigger>
        <PopoverContent aria-label="Share">
          <ShareContent
            copied={copied}
            onCopy={() => setCopied(true)}
            action={<PopoverClose className={buttonVariants({ variant: 'ghost', size: 'sm' })}>Close</PopoverClose>}
          />
        </PopoverContent>
      </Popover>
    </div>
  )
}

function Filter() {
  return (
    <div className="flex justify-center rounded-xl border border-border bg-card p-8">
      <Popover>
        <PopoverTrigger asChild>
          <Button variant="outline">Filter</Button>
        </PopoverTrigger>
        <PopoverContent aria-label="Filter" sheetOnPhone>
          <div className="space-y-3">
            <label htmlFor="popover-owner" className="block text-sm font-medium">
              Owner
            </label>
            <Input id="popover-owner" placeholder="Anyone" autoComplete="off" />
            <PopoverClose className={buttonVariants({ size: 'sm' })}>Apply</PopoverClose>
          </div>
        </PopoverContent>
      </Popover>
    </div>
  )
}

function Rename() {
  const [name, setName] = useState('Plan for the spring')
  const [open, setOpen] = useState(false)

  const save = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault()
    const typed = String(new FormData(event.currentTarget).get('name')).trim()
    if (typed) setName(typed)
    setOpen(false)
  }

  return (
    <div className="rounded-xl border border-border bg-card p-8">
      <div className="mx-auto flex h-14 max-w-md items-center gap-3 rounded-lg border border-border bg-background pe-2 ps-4 text-sm">
        <Glyph name="file" className="size-4 shrink-0 text-muted-foreground" />
        <span className="min-w-0 flex-1 truncate font-medium text-foreground">{name}</span>
        <Popover open={open} onOpenChange={setOpen}>
          <PopoverTrigger className={buttonVariants({ variant: 'ghost', size: 'sm' })}>Rename</PopoverTrigger>
          <PopoverContent aria-label="Rename the document">
            <form className="space-y-3" onSubmit={save}>
              <div className="space-y-1.5">
                <label htmlFor="popover-rename" className="block text-sm font-medium">
                  Name
                </label>
                <Input id="popover-rename" name="name" autoComplete="off" defaultValue={name} />
              </div>
              <div className="flex gap-2">
                <Button type="submit" size="sm">
                  Save
                </Button>
                <PopoverClose className={buttonVariants({ variant: 'ghost', size: 'sm' })}>Cancel</PopoverClose>
              </div>
            </form>
          </PopoverContent>
        </Popover>
      </div>
    </div>
  )
}
