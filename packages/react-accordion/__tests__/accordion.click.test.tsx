// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { Accordion, AccordionContent, AccordionItem, AccordionTrigger } from '../src/accordion.js'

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

/** Clicks the only heading, whose own handler is `onClick`, and gives the steps that followed. */
function click(onClick: (event: React.MouseEvent) => void): string[] {
  const steps: string[] = []
  act(() =>
    root.render(
      <Accordion onValueChange={(value) => steps.push(`open ${value}`)}>
        <AccordionItem value="a">
          <AccordionTrigger
            onClick={(event) => {
              steps.push('click')
              onClick(event)
            }}
          >
            A
          </AccordionTrigger>
          <AccordionContent>Content</AccordionContent>
        </AccordionItem>
      </Accordion>,
    ),
  )
  act(() => container.querySelector('button')!.click())
  return steps
}

describe('Accordion with one item at a time', () => {
  /** Clicks the only heading twice and says whether its item is open. */
  function openAfterTwoClicks(collapsible?: boolean): string | null {
    act(() =>
      root.render(
        <Accordion collapsible={collapsible}>
          <AccordionItem value="a">
            <AccordionTrigger>A</AccordionTrigger>
            <AccordionContent>Content</AccordionContent>
          </AccordionItem>
        </Accordion>,
      ),
    )
    const button = container.querySelector('button')!
    act(() => button.click())
    act(() => button.click())
    return button.getAttribute('aria-expanded')
  }

  it('closes the open item again', () => {
    expect(openAfterTwoClicks()).toBe('false')
  })

  it('keeps it open when it is not collapsible', () => {
    expect(openAfterTwoClicks(false)).toBe('true')
  })
})

describe("AccordionTrigger with the caller's own onClick", () => {
  it('calls it first and opens the item all the same', () => {
    expect(click(() => {})).toEqual(['click', 'open a'])
    expect(container.querySelector('button')!.getAttribute('aria-expanded')).toBe('true')
  })

  it('leaves the item alone when it prevents the default', () => {
    expect(click((event) => event.preventDefault())).toEqual(['click'])
    expect(container.querySelector('button')!.getAttribute('aria-expanded')).toBe('false')
  })
})
