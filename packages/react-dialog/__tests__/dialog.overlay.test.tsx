// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { Dialog, DialogContent, DialogOverlay, DialogTitle, DialogTrigger } from '../src/dialog.js'

Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true })

let root: Root
let host: HTMLDivElement

beforeEach(() => {
  host = document.createElement('div')
  document.body.appendChild(host)
  root = createRoot(host)
})

afterEach(() => {
  act(() => root.unmount())
  host.remove()
  expect(document.body.childElementCount).toBe(0)
})

const render = (ui: React.ReactNode) => act(() => root.render(ui))
const overlay = () => document.querySelector<HTMLElement>('.shade')!
const panel = () => document.querySelector<HTMLElement>('[role="dialog"]')!
/** Of two elements with the same z-index the later one is on top. */
const isAbove = (upper: Element, lower: Element) =>
  Boolean(lower.compareDocumentPosition(upper) & Node.DOCUMENT_POSITION_FOLLOWING)

describe('DialogOverlay', () => {
  it('stands in <body>, where no margin around the dialog reaches it', () => {
    const ref = React.createRef<HTMLDivElement>()
    render(<div className="space-y-4"><Dialog defaultOpen><DialogOverlay ref={ref} className="shade" /></Dialog></div>)
    expect(overlay().parentElement).toBe(document.body)
    expect(ref.current).toBe(overlay())
  })

  const title = <DialogTitle>Settings</DialogTitle>
  it.each([
    ['before the panel', <><DialogOverlay className="shade" /><DialogContent>{title}</DialogContent></>],
    ['after the panel', <><DialogContent>{title}</DialogContent><DialogOverlay className="shade" /></>],
    ['around the panel', <DialogOverlay className="shade"><DialogContent>{title}</DialogContent></DialogOverlay>],
  ])('is under the panel when it is written %s, each time it opens', (_, parts) => {
    render(<Dialog><DialogTrigger>Open</DialogTrigger>{parts}</Dialog>)
    const trigger = host.querySelector('button')!
    for (let time = 0; time < 2; time++) {
      act(() => trigger.click())
      expect(isAbove(panel(), overlay())).toBe(true)
      act(() => trigger.click())
      expect(overlay()).toBeNull()
    }
  })

  it('covers the dialog that opened another one', () => {
    render(
      <Dialog defaultOpen>
        <DialogOverlay />
        <DialogContent>
          <DialogTitle>Outer</DialogTitle>
          <Dialog>
            <DialogTrigger>Inner</DialogTrigger>
            <DialogOverlay className="shade" />
            <DialogContent id="inner"><DialogTitle>Inner</DialogTitle></DialogContent>
          </Dialog>
        </DialogContent>
      </Dialog>,
    )
    act(() => panel().querySelector('button')!.click())
    expect(isAbove(overlay(), panel())).toBe(true)
    expect(isAbove(document.getElementById('inner')!, overlay())).toBe(true)
  })

  it('closes the dialog when it is clicked, not when something in it is', () => {
    const onOpenChange = vi.fn()
    render(<Dialog open onOpenChange={onOpenChange}><DialogOverlay className="shade"><i /></DialogOverlay></Dialog>)
    act(() => overlay().querySelector('i')!.click())
    expect(onOpenChange).not.toHaveBeenCalled()
    act(() => overlay().click())
    expect(onOpenChange.mock.calls).toEqual([[false]])
  })

  it('leaves the dialog open when that is told to stay', () => {
    const onOpenChange = vi.fn()
    render(<Dialog open closeOnPressOutside={false} onOpenChange={onOpenChange}><DialogOverlay className="shade" /></Dialog>)
    act(() => overlay().click())
    expect(onOpenChange).not.toHaveBeenCalled()
  })
})
