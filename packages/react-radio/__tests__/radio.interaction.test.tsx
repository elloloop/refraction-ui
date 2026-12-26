// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { RadioGroup, RadioItem } from '../src/index.js'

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

const draw = (node: React.ReactElement) => act(() => root.render(node))
const radios = () => [...container.querySelectorAll<HTMLButtonElement>('[role="radio"]')]
const chosen = () => radios().map((radio) => radio.getAttribute('aria-checked') === 'true')
const stops = () => radios().map((radio) => radio.tabIndex)
const press = (key: string) => {
  const event = new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true })
  act(() => {
    document.activeElement!.dispatchEvent(event)
  })
  return event
}

function Plans(props: Omit<React.ComponentProps<typeof RadioGroup>, 'children'>) {
  return (
    <RadioGroup {...props}>
      <RadioItem value="free">Free</RadioItem>
      <RadioItem value="team" disabled>Team</RadioItem>
      <RadioItem value="company">Company</RadioItem>
    </RadioGroup>
  )
}

describe('RadioGroup, from the keyboard', () => {
  it('stops Tab at the chosen option', () => {
    draw(<Plans defaultValue="company" />)
    expect(stops()).toEqual([-1, -1, 0])
  })

  it('stops Tab at the first option that can be chosen when none is', () => {
    draw(<Plans />)
    expect(stops()).toEqual([0, -1, -1])
    act(() => radios()[2].click())
    expect(stops()).toEqual([-1, -1, 0])
  })

  it('chooses and focuses the next option with the arrow keys, round the ends and past a disabled one', () => {
    const onValueChange = vi.fn()
    draw(<Plans defaultValue="free" onValueChange={onValueChange} />)
    radios()[0].focus()
    expect(press('ArrowDown').defaultPrevented).toBe(true)
    expect(document.activeElement).toBe(radios()[2])
    expect(chosen()).toEqual([false, false, true])
    press('ArrowRight')
    expect(chosen()).toEqual([true, false, false])
    press('ArrowUp')
    press('ArrowLeft')
    expect(onValueChange.mock.calls.flat()).toEqual(['company', 'free', 'company', 'free'])
  })

  it('chooses the first and the last with Home and End', () => {
    draw(<Plans defaultValue="free" />)
    radios()[0].focus()
    expect(press('End').defaultPrevented).toBe(true)
    expect(chosen()).toEqual([false, false, true])
    expect(document.activeElement).toBe(radios()[2])
    press('Home')
    expect(chosen()).toEqual([true, false, false])
  })

  it('goes the way an arrow points where text runs right to left', () => {
    const onValueChange = vi.fn()
    const plan = (value: string) => <RadioItem value={value}>{value}</RadioItem>
    draw(
      <RadioGroup defaultValue="b" onValueChange={onValueChange} style={{ direction: 'rtl' }}>
        {plan('a')}
        {plan('b')}
        {plan('c')}
      </RadioGroup>,
    )
    radios()[1].focus()
    press('ArrowLeft')
    press('ArrowRight')
    press('ArrowDown')
    expect(onValueChange.mock.calls.flat()).toEqual(['c', 'b', 'c'])
  })

  it('leaves a shortcut to the browser', () => {
    draw(<Plans defaultValue="free" />)
    radios()[0].focus()
    const event = new KeyboardEvent('keydown', { key: 'ArrowLeft', altKey: true, bubbles: true, cancelable: true })
    act(() => {
      document.activeElement!.dispatchEvent(event)
    })
    expect(event.defaultPrevented).toBe(false)
    expect(chosen()).toEqual([true, false, false])
  })

  it('leaves the choice to its parent when the value is controlled', () => {
    const onValueChange = vi.fn()
    draw(<Plans value="free" onValueChange={onValueChange} />)
    radios()[0].focus()
    press('ArrowDown')
    expect(onValueChange).toHaveBeenCalledWith('company')
    expect(chosen()).toEqual([true, false, false])
  })

  it('leaves other keys alone, and offers nothing while disabled', () => {
    draw(<Plans defaultValue="free" />)
    radios()[0].focus()
    expect(press('a').defaultPrevented).toBe(false)
    draw(<Plans defaultValue="free" disabled />)
    expect(radios().every((radio) => radio.disabled)).toBe(true)
  })

  it('sends the choice with a form, and nothing while none is made or it is disabled', () => {
    const sent = (props: Parameters<typeof Plans>[0]) => {
      draw(<form key={JSON.stringify(props)}><Plans name="plan" {...props} /></form>)
      return () => new FormData(container.querySelector('form')!).getAll('plan')
    }
    const plan = sent({})
    expect(plan()).toEqual([])
    act(() => radios()[2].click())
    expect(plan()).toEqual(['company'])
    expect(sent({ defaultValue: 'free', disabled: true })()).toEqual([])
  })

  it('hands on its name and runs your own key handler first', () => {
    const onKeyDown = vi.fn((event: React.KeyboardEvent) => event.preventDefault())
    draw(<Plans defaultValue="free" aria-label="Plan" id="plan" onKeyDown={onKeyDown} />)
    const group = container.querySelector('[role="radiogroup"]')!
    expect(group.getAttribute('aria-label')).toBe('Plan')
    expect(group.id).toBe('plan')
    radios()[0].focus()
    press('ArrowDown')
    expect(onKeyDown).toHaveBeenCalledOnce()
    expect(chosen()).toEqual([true, false, false])
  })

  it('hands its element to a ref', () => {
    const ref = React.createRef<HTMLDivElement>()
    draw(<RadioGroup ref={ref}><RadioItem value="a">A</RadioItem></RadioGroup>)
    expect(ref.current).toBe(container.querySelector('[role="radiogroup"]'))
  })
})
