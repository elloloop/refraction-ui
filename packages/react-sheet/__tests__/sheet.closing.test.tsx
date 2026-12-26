// @vitest-environment jsdom
import { afterEach, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { Sheet, SheetContent, SheetOverlay, SheetTrigger, type SheetSide } from '../src/index.js'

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
  Reflect.deleteProperty(window, 'visualViewport')
  vi.restoreAllMocks()
})

const panels = () => document.querySelectorAll<HTMLElement>('[role="dialog"]')
const escape = (on: Element) =>
  act(async () => void on.dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape', bubbles: true, cancelable: true })))
const press = (on: Element) => act(async () => void (on as HTMLElement).click())

it('closes on Escape and on a press on the shade, unless it is told not to', async () => {
  const ui = (stays: boolean, overlay: React.ReactNode = null) => (
    <Sheet defaultOpen closeOnEscape={!stays} closeOnPressOutside={!stays}>
      {overlay}
      <SheetContent withOverlay={!overlay} aria-label="Filters" />
    </Sheet>
  )
  const shade = () => document.querySelector('.inset-0[data-state="open"]')!

  await show(ui(true))
  await escape(panels()[0])
  await press(shade())
  expect(panels()).toHaveLength(1)
  await act(async () => root!.render(ui(false)))
  await escape(panels()[0])
  expect(panels()).toHaveLength(0)

  for (const overlay of [null, <SheetOverlay />]) {
    await act(async () => root!.render(<React.Fragment key={String(!overlay)}>{ui(true, overlay)}</React.Fragment>))
    await press(shade())
    expect(panels()).toHaveLength(1)
    await act(async () => root!.render(<React.Fragment key={String(!overlay)}>{ui(false, overlay)}</React.Fragment>))
    await press(shade())
    expect(panels()).toHaveLength(0)
  }
})

it('closes one thing for each press of Escape', async () => {
  await show(
    <Sheet defaultOpen>
      <SheetContent aria-label="Outer">
        <input aria-label="Name" onKeyDown={(event) => event.preventDefault()} />
        <Sheet defaultOpen>
          <SheetContent aria-label="Inner" />
        </Sheet>
      </SheetContent>
    </Sheet>,
  )
  // Something in it has used the key, as a list of suggestions does.
  await escape(document.querySelector('input')!)
  expect(panels()).toHaveLength(2)
  await escape(document.querySelector('[aria-label="Inner"]')!)
  expect([...panels()].map((panel) => panel.getAttribute('aria-label'))).toEqual(['Outer'])
  await escape(panels()[0])
  expect(panels()).toHaveLength(0)
})

it('is opened by the element inside its trigger, unless that keeps the click to itself', async () => {
  const onOpenChange = vi.fn()
  const ref = React.createRef<HTMLButtonElement>()
  const ui = (onClick?: React.MouseEventHandler) => (
    <Sheet onOpenChange={onOpenChange}>
      <SheetTrigger asChild ref={ref}>
        <a href="#filters" onClick={onClick}>
          Filters
        </a>
      </SheetTrigger>
      <SheetContent aria-label="Filters" />
    </Sheet>
  )
  await show(ui((event) => event.preventDefault()))
  const link = document.querySelector('a')!
  expect(document.querySelector('button')).toBeNull()
  expect(ref.current).toBe(link)
  expect(link.getAttribute('aria-haspopup')).toBe('dialog')
  await press(link)
  expect(onOpenChange).not.toHaveBeenCalled()
  await act(async () => root!.render(ui()))
  await press(link)
  expect(onOpenChange.mock.calls).toEqual([[true]])
  await escape(panels()[0])
  expect(document.activeElement).toBe(link)
})

it('is dragged back to its edge by its handle, which it has only when it is asked for', async () => {
  const ui = (side: SheetSide, showDragHandle: boolean) => (
    <Sheet defaultOpen side={side}>
      <SheetContent aria-label="Filters" showDragHandle={showDragHandle}>
        <p>Body</p>
      </SheetContent>
    </Sheet>
  )
  const handle = () => document.querySelector<HTMLElement>('.cursor-grab')
  await show(ui('bottom', false))
  expect(handle()).toBeNull()
  await act(async () => root!.render(ui('top', true)))
  expect(panels()[0].lastElementChild).toBe(handle())
  await act(async () => root!.render(ui('bottom', true)))
  expect(panels()[0].firstElementChild).toBe(handle())
  expect(handle()!.getAttribute('aria-hidden')).toBe('true')

  const point = async (type: string, y: number, time: number) => {
    const event = new MouseEvent(type, { bubbles: true, cancelable: true, clientY: y })
    Object.defineProperties(event, { pointerId: { value: 1 }, timeStamp: { value: time } })
    await act(async () => void handle()!.dispatchEvent(event))
  }
  panels()[0].getBoundingClientRect = () => ({ width: 400, height: 400 }) as DOMRect
  await point('pointerdown', 0, 0)
  await point('pointermove', 200, 1000)
  await point('pointerup', 200, 2000)
  expect(panels()).toHaveLength(0)
})

it('stands on an on-screen keyboard, not under it', async () => {
  const area = Object.assign(new EventTarget(), { height: 800, offsetTop: 0, scale: 1 })
  Object.defineProperty(window, 'visualViewport', { value: area, configurable: true })
  vi.spyOn(document.documentElement, 'clientHeight', 'get').mockReturnValue(800)
  await show(
    <Sheet defaultOpen side="bottom">
      <SheetContent aria-label="Reply" />
    </Sheet>,
  )
  const [panel] = panels()
  panel.getBoundingClientRect = () => {
    const bottom = 800 - (Number.parseFloat(panel.style.marginBottom) || 0)
    return { top: bottom - 200, bottom, height: 200 } as DOMRect
  }
  expect(panel.style.marginBottom).toBe('')
  area.height = 450
  area.dispatchEvent(new Event('resize'))
  expect(panel.getBoundingClientRect().bottom).toBe(450)
})
