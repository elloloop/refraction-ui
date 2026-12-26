import { Button } from '@refraction-ui/react-button'
import { Popover, PopoverClose, PopoverContent, PopoverTrigger } from '@refraction-ui/react-popover'
import type { Pair } from '../to-astro'

const popover = (open: boolean) => (
  <Popover defaultOpen={open}>
    <PopoverTrigger className="rounded-md border px-3">Share</PopoverTrigger>
    <PopoverContent aria-label="Share" className="w-60">
      <p>Anyone with the link can look.</p>
      <PopoverClose>Done</PopoverClose>
    </PopoverContent>
  </Popover>
)

/** Its trigger is the button inside, and on a phone it is a sheet. */
const asSheet = (open: boolean) => (
  <Popover defaultOpen={open}>
    <PopoverTrigger asChild className="mt-2">
      <Button variant="outline">Filter</Button>
    </PopoverTrigger>
    <PopoverContent aria-label="Filter" sheetOnPhone>
      <label>
        Owner <input name="owner" />
      </label>
      <PopoverClose>Apply</PopoverClose>
    </PopoverContent>
  </Popover>
)

/** It lines up with the start of its trigger, stays at a press outside, and leaves the focus alone. */
const staying = (
  <Popover closeOnPressOutside={false} focusOnOpen={false} returnFocus={false}>
    <PopoverTrigger className="rounded-md border px-3">Notes</PopoverTrigger>
    <PopoverContent aria-label="Notes" align="start" sideOffset={20}>
      <PopoverClose>Hide</PopoverClose>
    </PopoverContent>
  </Popover>
)

const pair = (example: typeof popover, open: boolean): Pair => ({
  react: example(open),
  astro: example(open),
  unwrap: '[data-rfr-popover]',
  floats: true,
})

export default pair(popover, true)

export const closed = pair(popover, false)

export const sheet = pair(asSheet, true)

export const closedSheet = pair(asSheet, false)

export const closedStaying = pair(() => staying, false)
