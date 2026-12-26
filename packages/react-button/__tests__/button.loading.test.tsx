// @vitest-environment jsdom
import { afterEach, beforeEach, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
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
const press = (selector: string) => act(() => host.querySelector<HTMLElement>(selector)!.click())

it('keeps the focus when it starts to load', () => {
  show(<Button>Save</Button>)
  host.querySelector('button')!.focus()
  show(<Button loading>Save</Button>)
  expect(document.activeElement).toBe(host.querySelector('button'))
})

it('takes no press and sends no form while it loads', () => {
  const heard = vi.fn((event: React.SyntheticEvent) => event.preventDefault())
  const form = (loading: boolean) => (
    <form onSubmit={heard} onClick={heard}>
      <Button type="submit" loading={loading} onClick={heard}>
        Save
      </Button>
    </form>
  )
  show(form(true))
  press('button')
  expect(heard).not.toHaveBeenCalled()
  show(form(false))
  press('button')
  expect(heard).toHaveBeenCalled()
})

it('keeps what is in it when it starts to load', () => {
  for (const loadingLabel of [undefined, 'Saving…']) {
    const element = (loading: boolean) => (
      <Button key={loadingLabel} loading={loading} loadingLabel={loadingLabel}>
        <span data-inside="">Save</span>
      </Button>
    )
    show(element(false))
    const inside = host.querySelector('[data-inside]')
    show(element(true))
    expect(host.querySelector('[data-inside]')).toBe(inside)
  }
})

it('holds back a link that loads', () => {
  const heard = vi.fn()
  show(
    <Button asChild loading>
      <a href="#next" onClick={heard}>
        Next
      </a>
    </Button>,
  )
  press('a')
  expect(heard).not.toHaveBeenCalled()
  expect(window.location.hash).toBe('')
})
