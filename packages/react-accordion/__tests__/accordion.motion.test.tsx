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

describe('Accordion (motion)', () => {
  it('moves only the content that opened or closed on the page', () => {
    act(() =>
      root.render(
        <Accordion defaultValue="a">
          {['a', 'b', 'c'].map((value) => (
            <AccordionItem key={value} value={value}>
              <AccordionTrigger>{value}</AccordionTrigger>
              <AccordionContent>Content</AccordionContent>
            </AccordionItem>
          ))}
        </Accordion>,
      ),
    )
    const moved = () =>
      Array.from(container.querySelectorAll('[role="region"]')).map((el) => el.getAttribute('data-moved'))
    expect(moved()).toEqual(['false', 'false', 'false'])

    act(() => container.querySelectorAll('button')[1].click())
    expect(moved()).toEqual(['true', 'true', 'false'])
  })
})
