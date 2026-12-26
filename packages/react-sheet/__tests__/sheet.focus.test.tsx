// @vitest-environment jsdom
import { afterEach, expect, it } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createPortal } from 'react-dom'
import { createRoot, type Root } from 'react-dom/client'
import { Sheet, SheetClose, SheetContent, SheetTitle, SheetTrigger } from '../src/sheet.js'

Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true })
let root: Root | undefined

async function show(ui: React.ReactNode) {
  const host = document.body.appendChild(document.createElement('div'))
  root = createRoot(host)
  await act(async () => root!.render(ui))
}

afterEach(async () => {
  if (root) await act(async () => root!.unmount())
  root = undefined
  document.body.replaceChildren()
})

function element<T extends HTMLElement = HTMLElement>(selector: string): T {
  const found = document.querySelector<T>(selector)
  if (!found) throw new Error(`Missing ${selector}`)
  return found
}

async function press(key: string, shiftKey = false) {
  const event = new KeyboardEvent('keydown', { key, shiftKey, bubbles: true, cancelable: true })
  await act(async () => void document.activeElement!.dispatchEvent(event))
  return event
}

async function open() {
  const trigger = element<HTMLButtonElement>('[aria-haspopup="dialog"]')
  await act(async () => trigger.click())
  return trigger
}

it('keeps Tab in a modal sheet, and gives the focus back to its trigger', async () => {
  await show(
    <Sheet>
      <SheetTrigger>Open</SheetTrigger>
      <SheetContent>
        <SheetTitle>Edit profile</SheetTitle>
        <input aria-label="Name" />
        <SheetClose>Done</SheetClose>
      </SheetContent>
    </Sheet>,
  )
  const trigger = await open()
  const panel = element('[role="dialog"]')
  expect(document.activeElement).toBe(panel)
  expect((await press('Tab', true)).defaultPrevented).toBe(true)
  expect(document.activeElement?.textContent).toBe('Done')
  await press('Tab')
  expect(document.activeElement).toBe(element('input'))
  trigger.focus()
  expect(document.activeElement).toBe(panel)
  await press('Escape')
  expect(document.querySelector('[role="dialog"]')).toBeNull()
  expect(document.activeElement).toBe(trigger)
})

it('leaves the focus where something in the sheet has put it', async () => {
  await show(
    <Sheet>
      <SheetTrigger>Open</SheetTrigger>
      <SheetContent>
        <SheetClose>Done</SheetClose>
        <input aria-label="Name" autoFocus />
      </SheetContent>
    </Sheet>,
  )
  await open()
  expect(document.activeElement).toBe(element('input'))
})

it('lets a list drawn elsewhere on the page by something in the sheet have the focus', async () => {
  const Menu = () => createPortal(<button data-menu>Menu item</button>, document.body)
  await show(
    <Sheet>
      <SheetTrigger>Open</SheetTrigger>
      <SheetContent>
        <Menu />
      </SheetContent>
    </Sheet>,
  )
  await open()
  element('[data-menu]').focus()
  expect(document.activeElement).toBe(element('[data-menu]'))
})

it('gives the focus back when a sheet without a trigger goes away', async () => {
  const before = document.body.appendChild(document.createElement('button'))
  before.focus()
  await show(
    <Sheet open>
      <SheetContent>Body</SheetContent>
    </Sheet>,
  )
  expect(document.activeElement).toBe(element('[role="dialog"]'))
  await act(async () => root!.unmount())
  root = undefined
  expect(document.activeElement).toBe(before)
})

it('does not hold the focus in a sheet that is not modal', async () => {
  await show(
    <Sheet modal={false}>
      <SheetTrigger>Open</SheetTrigger>
      <SheetContent>
        <SheetClose>Done</SheetClose>
      </SheetContent>
    </Sheet>,
  )
  const trigger = await open()
  expect(document.activeElement).toBe(element('[role="dialog"]'))
  expect((await press('Tab')).defaultPrevented).toBe(false)
  trigger.focus()
  expect(document.activeElement).toBe(trigger)
  await press('Escape')
  expect(document.querySelector('[role="dialog"]')).not.toBeNull()
})

it('names itself after a title inside a component of its own, for as long as it is there', async () => {
  const Heading = () => <SheetTitle>Filters</SheetTitle>
  const ui = (titled: boolean) => <Sheet defaultOpen><SheetContent>{titled && <Heading />}</SheetContent></Sheet>
  await show(ui(true))
  const panel = element('[role="dialog"]')
  expect(document.getElementById(panel.getAttribute('aria-labelledby')!)?.textContent).toBe('Filters')
  expect(panel.hasAttribute('aria-describedby')).toBe(false)
  await act(async () => root!.render(ui(false)))
  expect(panel.hasAttribute('aria-labelledby')).toBe(false)
})

it('keeps the page behind it still while it is open, and only if it is modal', async () => {
  const ui = (open: boolean, modal = true) => <Sheet open={open} modal={modal}><SheetContent aria-label="Filters" /></Sheet>
  await show(ui(true))
  expect(document.body.style.overflow).toBe('hidden')
  await act(async () => root!.render(ui(false)))
  expect(document.body.style.overflow).toBe('')
  await act(async () => root!.render(ui(true, false)))
  expect(document.body.style.overflow).toBe('')
})
