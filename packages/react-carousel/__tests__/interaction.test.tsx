// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { Carousel, CarouselContent, CarouselItem, CarouselTrigger } from '../src/index'

;(globalThis as Record<string, unknown>).IS_REACT_ACT_ENVIRONMENT = true

let container: HTMLDivElement
let root: Root

beforeEach(() => {
  container = document.body.appendChild(document.createElement('div'))
  root = createRoot(container)
})

afterEach(() => {
  act(() => root.unmount())
  container.remove()
})

function render(trigger: React.ComponentProps<typeof CarouselTrigger> = {}, contentId?: string) {
  act(() =>
    root.render(
      <Carousel collapsible>
        <CarouselItem value="a">
          <CarouselTrigger {...trigger}>Title</CarouselTrigger>
          <CarouselContent id={contentId}>Body</CarouselContent>
        </CarouselItem>
      </Carousel>,
    ),
  )
  return container.querySelector('button') as HTMLButtonElement
}

describe('CarouselTrigger', () => {
  it('names the panel that it opens', () => {
    const button = render()
    const panel = document.getElementById(button.getAttribute('aria-controls') as string)
    expect(panel?.textContent).toBe('Body')
    expect(panel?.hidden).toBe(true)
    act(() => button.click())
    expect(button.getAttribute('aria-expanded')).toBe('true')
    expect(panel?.hidden).toBe(false)
  })

  it('names a panel that has an id of its own', () => {
    expect(render({}, 'answer').getAttribute('aria-controls')).toBe('answer')
  })

  it('opens the panel after a handler of its own', () => {
    const onClick = vi.fn()
    const button = render({ onClick })
    act(() => button.click())
    expect(onClick).toHaveBeenCalledTimes(1)
    expect(button.getAttribute('aria-expanded')).toBe('true')
  })

  it('leaves the panel as it is when that handler says so', () => {
    const button = render({ onClick: (event) => event.preventDefault() })
    act(() => button.click())
    expect(button.getAttribute('aria-expanded')).toBe('false')
  })

  it('shows where the keyboard is', () => {
    expect(render().className).toContain('focus-visible:[outline:2px_solid')
  })
})
