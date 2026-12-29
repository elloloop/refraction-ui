// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { AnimatedText, TypewriterText } from '../src/index'

;(globalThis as Record<string, unknown>).IS_REACT_ACT_ENVIRONMENT = true

let container: HTMLDivElement
let root: Root

beforeEach(() => {
  vi.useFakeTimers()
  container = document.body.appendChild(document.createElement('div'))
  root = createRoot(container)
})

afterEach(() => {
  act(() => root.unmount())
  container.remove()
  vi.useRealTimers()
  vi.unstubAllGlobals()
})

const render = (ui: React.ReactElement) => act(() => root.render(ui))
const pass = (ms: number) => act(() => vi.advanceTimersByTime(ms))
const lessMotion = () =>
  vi.stubGlobal('matchMedia', (query: string) => ({ matches: query.includes('reduce') }))

describe('AnimatedText over time', () => {
  const word = () => container.querySelector('span')!

  it('fades one word out and the next one in, in the time it is given', () => {
    render(<AnimatedText words={['fast', 'calm']} interval={1000} transitionDuration={400} />)
    expect(word().style.transitionDuration).toBe('200ms')
    pass(1000)
    expect(word().textContent).toBe('fast')
    expect(word().className).toContain('opacity-0')
    pass(200)
    expect(word().textContent).toBe('calm')
    expect(word().className).toContain('opacity-100')
  })

  it('changes the word without a fade for someone who asked for less motion', () => {
    lessMotion()
    render(<AnimatedText words={['fast', 'calm']} interval={1000} />)
    pass(1000)
    expect(word().textContent).toBe('calm')
    expect(word().className).toContain('opacity-100')
  })

  it('shows the words it is given later', () => {
    render(<AnimatedText words={['fast', 'calm', 'clear']} interval={1000} transitionDuration={0} />)
    pass(1001)
    pass(1000)
    expect(word().textContent).toBe('clear')
    render(<AnimatedText words={['neu']} interval={1000} />)
    expect(word().textContent).toBe('neu')
  })
})

describe('AnimatedText with a text', () => {
  const text = () => container.querySelector<HTMLElement>('span')!

  it('comes in once, in the time it is given, and tells when it is there', () => {
    const onFinished = vi.fn()
    render(<AnimatedText text="All done" type="slide-up" duration={300} onFinished={onFinished} />)
    expect(text().textContent).toBe('All done')
    expect(text().className).toContain('[animation-name:rfr-animated-text-slide-up]')
    expect(text().style.animationDuration).toBe('300ms')
    expect(text().hasAttribute('aria-live')).toBe(false)
    pass(299)
    expect(onFinished).not.toHaveBeenCalled()
    pass(1)
    expect(onFinished).toHaveBeenCalledTimes(1)
  })

  it('fades in by default, and another text starts over', () => {
    const onFinished = vi.fn()
    render(<AnimatedText text="One" onFinished={onFinished} />)
    const first = text()
    expect(first.className).toContain('[animation-name:rfr-animated-text-fade]')
    // Another function is no other text.
    render(<AnimatedText text="One" onFinished={() => onFinished()} />)
    expect(text()).toBe(first)
    pass(500)
    render(<AnimatedText text="Two" onFinished={onFinished} />)
    expect(text()).not.toBe(first)
    pass(500)
    expect(onFinished).toHaveBeenCalledTimes(2)
  })

  it('is there at once for someone who asked for less motion', () => {
    lessMotion()
    const onFinished = vi.fn()
    render(<AnimatedText text="One" onFinished={onFinished} />)
    pass(0)
    expect(onFinished).toHaveBeenCalledTimes(1)
  })
})

describe('TypewriterText over time', () => {
  const typed = () => container.querySelector('span > span')!
  const rest = () => container.querySelector('.invisible')

  it('types letter by letter and holds the place of the ones to come', () => {
    render(<TypewriterText text="Hello" speed={10} />)
    expect(typed().textContent).toBe('')
    expect(rest()?.textContent).toBe('Hello')
    pass(10)
    pass(10)
    expect(typed().textContent! + rest()!.textContent!).toBe('Hello')
    expect(typed().textContent!.length).toBeGreaterThan(0)
    for (let i = 0; i < 5; i++) pass(10)
    expect(typed().textContent).toBe('Hello')
    expect(rest()).toBeNull()
    expect(typed().className).not.toContain('after:')
  })

  it('waits before the first letter', () => {
    render(<TypewriterText text="Hi" speed={10} startDelay={500} />)
    pass(499)
    expect(typed().textContent).toBe('')
    pass(1)
    expect(typed().textContent).toBe('H')
  })

  it('starts over with another text', () => {
    render(<TypewriterText text="Hi" speed={10} />)
    for (let i = 0; i < 4; i++) pass(10)
    expect(typed().textContent).toBe('Hi')
    render(<TypewriterText text="Bye" speed={10} />)
    expect(typed().textContent).toBe('')
    for (let i = 0; i < 5; i++) pass(10)
    expect(typed().textContent).toBe('Bye')
  })

  it('never shows half an emoji', () => {
    render(<TypewriterText text="👋!" speed={10} />)
    pass(0)
    expect(typed().textContent).toBe('👋')
  })

  it('tells when the last letter is there', () => {
    const onFinished = vi.fn()
    render(<TypewriterText text="Hi" speed={10} onFinished={onFinished} />)
    pass(0)
    expect(onFinished).not.toHaveBeenCalled()
    pass(10)
    expect(typed().textContent).toBe('Hi')
    expect(onFinished).toHaveBeenCalledTimes(1)
    pass(100)
    expect(onFinished).toHaveBeenCalledTimes(1)
  })

  it('shows all of it at once for someone who asked for less motion', () => {
    lessMotion()
    const onFinished = vi.fn()
    render(<TypewriterText text="Hello" onFinished={onFinished} />)
    expect(typed().textContent).toBe('Hello')
    expect(rest()).toBeNull()
    pass(0)
    expect(onFinished).toHaveBeenCalledTimes(1)
  })
})

describe('TypewriterText and signs of several code units', () => {
  it('types each of them whole', () => {
    render(<TypewriterText text="👩‍👩‍👧a" speed={10} />)
    pass(10)
    expect(container.textContent).toContain('👩‍👩‍👧')
  })
})
