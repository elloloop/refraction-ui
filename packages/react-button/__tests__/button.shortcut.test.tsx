// @vitest-environment jsdom
import { afterEach, beforeEach, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { ShortcutProvider } from '@refraction-ui/react-keyboard-shortcut'
import { Button } from '../src/button.js'

Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true })

let host: HTMLElement
let root: Root

beforeEach(() => {
  host = document.body.appendChild(document.createElement('div'))
  root = createRoot(host)
})

afterEach(() => {
  act(() => root.unmount())
  host.remove()
})

const show = (element: React.ReactElement) => act(() => root.render(element))
const key = (type: 'keydown' | 'keyup', init: KeyboardEventInit) =>
  act(() => void document.dispatchEvent(new KeyboardEvent(type, { bubbles: true, cancelable: true, ...init })))
const altN = () => key('keydown', { key: 'n', code: 'KeyN', altKey: true })

it('is pressed by its keys, unless it is disabled or loading', () => {
  const onClick = vi.fn()
  for (const [props, presses] of [
    [{}, 1],
    [{ disabled: true }, 1],
    [{ loading: true }, 1],
    [{}, 2],
  ] as const) {
    show(
      <Button shortcut="Alt+N" onClick={onClick} {...props}>
        New
      </Button>,
    )
    altN()
    expect(onClick).toHaveBeenCalledTimes(presses)
  }
})

it('leaves its keys to the dialog in front of the page', () => {
  const page = vi.fn()
  const dialog = vi.fn()
  show(
    <>
      <div inert>
        <Button shortcut="Alt+N" onClick={page}>
          New
        </Button>
      </div>
      <Button shortcut="Alt+N" onClick={dialog}>
        New
      </Button>
    </>,
  )
  altN()
  expect(page).not.toHaveBeenCalled()
  expect(dialog).toHaveBeenCalledTimes(1)
})

it('tells a screen reader its keys, while they do something', () => {
  const told = () => host.querySelector('button')!.getAttribute('aria-keyshortcuts')
  show(<Button shortcut="Ctrl+Shift+N">New</Button>)
  expect(told()).toBe('Control+Shift+N')
  show(
    <Button shortcut="Ctrl+Shift+N" loading>
      New
    </Button>,
  )
  expect(told()).toBeNull()
  show(<Button>New</Button>)
  expect(told()).toBeNull()
})

it('shows its keys while Alt is held, if they do something', () => {
  const button = (disabled: boolean) => (
    <ShortcutProvider>
      <Button shortcut="Alt+N" disabled={disabled}>
        New
      </Button>
    </ShortcutProvider>
  )
  show(button(false))
  expect(host.querySelector('kbd')).toBeNull()
  key('keydown', { key: 'Alt', altKey: true })
  expect(host.querySelector('kbd')).not.toBeNull()
  show(button(true))
  expect(host.querySelector('kbd')).toBeNull()
  key('keyup', { key: 'Alt' })
})
