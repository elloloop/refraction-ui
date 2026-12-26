// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { Collapsible, CollapsibleContent, CollapsibleTrigger } from '../src/collapsible.js'

// React 19 expects this flag when running outside a browser bundler.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
;(globalThis as any).IS_REACT_ACT_ENVIRONMENT = true

let container: HTMLDivElement
let root: Root

beforeEach(() => {
  container = document.createElement('div')
  document.body.appendChild(container)
  root = createRoot(container)
})

afterEach(() => {
  act(() => root.unmount())
  container.remove()
})

/** Clicks the trigger, whose own handler is `onClick`, and gives the steps that followed. */
function click(onClick: (event: React.MouseEvent) => void): string[] {
  const steps: string[] = []
  act(() =>
    root.render(
      <Collapsible onOpenChange={(open) => steps.push(`open ${open}`)}>
        <CollapsibleTrigger
          onClick={(event) => {
            steps.push('click')
            onClick(event)
          }}
        >
          More
        </CollapsibleTrigger>
        <CollapsibleContent>Content</CollapsibleContent>
      </Collapsible>,
    ),
  )
  act(() => container.querySelector('button')!.click())
  return steps
}

describe("CollapsibleTrigger with the caller's own onClick", () => {
  it('calls it first and opens all the same', () => {
    expect(click(() => {})).toEqual(['click', 'open true'])
    expect(container.textContent).toContain('Content')
  })

  it('stays closed when it prevents the default', () => {
    expect(click((event) => event.preventDefault())).toEqual(['click'])
    expect(container.textContent).not.toContain('Content')
  })
})

describe('CollapsibleContent that closes', () => {
  const press = () => act(() => container.querySelector('button')!.click())
  const content = () => container.querySelector<HTMLElement>('[role="region"]')

  it('leaves the page at once where nothing moves', () => {
    click(() => {})
    press()
    expect(content()).toBeNull()
  })

  it('stays until it has closed, hidden from a screen reader', async () => {
    click(() => {})
    let finish = () => {}
    const finished = new Promise<void>((resolve) => {
      finish = resolve
    })
    content()!.getAnimations = () => [{ finished }] as unknown as Animation[]
    press()
    expect(content()!.hidden).toBe(true)
    await act(async () => {
      finish()
      await finished
    })
    expect(content()).toBeNull()
  })

  it('stays when it is opened again while it closes', async () => {
    click(() => {})
    let finish = () => {}
    const finished = new Promise<void>((resolve) => {
      finish = resolve
    })
    content()!.getAnimations = () => [{ finished }] as unknown as Animation[]
    press()
    press()
    await act(async () => {
      finish()
      await finished
    })
    expect(content()!.hidden).toBe(false)
  })
})
