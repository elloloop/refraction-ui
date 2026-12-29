// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { SwatchPicker, swatchOptionClass, type SwatchOption } from '../src/index.js'

// React 19 expects this flag when running outside a browser bundler.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
;(globalThis as any).IS_REACT_ACT_ENVIRONMENT = true

const options: SwatchOption<'gray' | 'red' | 'blue'>[] = [
  { value: 'gray', label: 'Gray', swatchClassName: 'bg-muted-foreground' },
  { value: 'red', label: 'Red', swatchClassName: 'bg-destructive' },
  { value: 'blue', label: 'Blue', swatchClassName: 'bg-primary' },
]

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
const radios = () => [...container.querySelectorAll<HTMLInputElement>('input[type="radio"]')]

describe('SwatchPicker', () => {
  it('is a named radio group with the chosen colour checked and ticked', () => {
    draw(<SwatchPicker label="Colour" options={options} value="red" onChange={() => {}} />)
    const group = container.querySelector('[role="radiogroup"]')!
    expect(group.getAttribute('aria-label')).toBe('Colour')
    expect(radios().map((radio) => [radio.getAttribute('aria-label'), radio.checked])).toEqual([['Gray', false], ['Red', true], ['Blue', false]])
    expect(container.querySelectorAll('svg')).toHaveLength(1)
    expect(radios()[1].closest('label')!.className).toBe(swatchOptionClass)
    expect(radios()[1].nextElementSibling!.className).toContain('[outline:var(--rfr-swatch-picker-ring-width,2px)_solid_var(--rfr-swatch-picker-border-checked,hsl(var(--foreground)))]')
    expect(radios()[1].nextElementSibling!.className).toContain('bg-destructive')
  })

  it('gives its radios one name, its own or the one it is given', () => {
    draw(<SwatchPicker label="Colour" options={options} value="red" onChange={() => {}} />)
    expect(new Set(radios().map((radio) => radio.name)).size).toBe(1)
    expect(radios()[0].name).not.toBe('')
    draw(<SwatchPicker label="Colour" options={options} value="red" onChange={() => {}} name="label-colour" />)
    expect(radios()[0].name).toBe('label-colour')
  })

  it('reports the colour a person chooses', () => {
    const onChange = vi.fn()
    draw(<SwatchPicker label="Colour" options={options} value="red" onChange={onChange} />)
    act(() => radios()[2].click())
    expect(onChange).toHaveBeenCalledWith('blue')
  })

  it('shows the first colour as chosen when the value is none of them, and lets a person choose it', () => {
    const onChange = vi.fn()
    draw(<SwatchPicker label="Colour" options={options} value={'pink' as 'red'} onChange={onChange} />)
    expect(radios().map((radio) => radio.checked)).toEqual([true, false, false])
    act(() => radios()[0].click())
    expect(onChange.mock.calls).toEqual([['gray']])
  })

  it('reports nothing for the colour that is chosen already', () => {
    const onChange = vi.fn()
    draw(<SwatchPicker label="Colour" options={options} value="red" onChange={onChange} />)
    act(() => radios()[1].click())
    expect(onChange).not.toHaveBeenCalled()
  })

  it('moves with the arrows, Home and End, the way an arrow points', () => {
    const onChange = vi.fn()
    const onKeyDown = vi.fn()
    const press = (index: number, key: string, modifiers: KeyboardEventInit = {}) =>
      act(() => void radios()[index].dispatchEvent(new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true, ...modifiers })))
    draw(<SwatchPicker label="Colour" options={options} value="red" onChange={onChange} onKeyDown={onKeyDown} />)
    press(1, 'ArrowRight')
    expect(document.activeElement).toBe(radios()[2])
    press(1, 'End')
    press(1, 'Home')
    press(1, 'ArrowRight', { altKey: true })
    press(1, 'a')
    expect(onChange.mock.calls).toEqual([['blue'], ['blue'], ['gray']])
    expect(onKeyDown).toHaveBeenCalledTimes(5)

    draw(<SwatchPicker label="Colour" options={options} value="red" onChange={onChange} style={{ direction: 'rtl' }} />)
    press(1, 'ArrowRight')
    expect(onChange).toHaveBeenLastCalledWith('gray')
  })

  it('paints a swatch with a class or with a colour', () => {
    draw(<SwatchPicker label="Colour" options={[{ value: 'teal', label: 'Teal', color: 'rgb(13, 148, 136)' }]} value="teal" onChange={() => {}} />)
    expect((radios()[0].nextElementSibling as HTMLElement).style.backgroundColor).toBe('rgb(13, 148, 136)')
  })

  it('offers nothing to choose while disabled, and takes a class and other attributes', () => {
    draw(<SwatchPicker label="Colour" options={options} value="gray" onChange={() => {}} disabled className="mt-2" data-testid="picker" />)
    expect(radios().every((radio) => radio.disabled)).toBe(true)
    const group = container.querySelector('[data-testid="picker"]')!
    expect(group.className).toContain('mt-2')
    expect(group.className).toContain('flex-wrap')
  })
})

describe('SwatchPicker in a field', () => {
  it("takes the name of a label that is for it, over its own", () => {
    draw(
      <>
        <label id="colour-label" htmlFor="colour">Colour of the label</label>
        <SwatchPicker id="colour" label="Colour" options={options} value="red" onChange={() => {}} />
      </>,
    )
    expect(container.querySelector('[role="radiogroup"]')!.getAttribute('aria-labelledby')).toBe('colour-label')
  })

  it('keeps its own name without one', () => {
    draw(<SwatchPicker id="alone" label="Colour" options={options} value="red" onChange={() => {}} />)
    expect(container.querySelector('[role="radiogroup"]')!.hasAttribute('aria-labelledby')).toBe(false)
  })
})

describe('SwatchPicker names', () => {
  const swatch = (i: number) => radios()[i].parentElement as HTMLLabelElement
  const name = () => container.querySelector('label > span[aria-hidden="true"]:last-child > span')?.textContent
  const pointer = (target: Element, type: string) =>
    act(() => {
      target.dispatchEvent(new MouseEvent(type, { bubbles: true }))
    })

  beforeEach(() => {
    vi.useFakeTimers()
  })
  afterEach(() => {
    vi.useRealTimers()
  })

  it('shows the name of a colour after the pointer rests, and hides it when it leaves', () => {
    draw(<SwatchPicker label="Colour" options={options} value="gray" onChange={() => {}} />)
    expect(swatch(1).hasAttribute('title')).toBe(false)
    pointer(swatch(1), 'pointerover')
    act(() => vi.advanceTimersByTime(499))
    expect(name()).toBeUndefined()
    act(() => vi.advanceTimersByTime(1))
    expect(name()).toBe('Red')
    pointer(swatch(1), 'pointerout')
    expect(name()).toBeUndefined()
  })

  it('hides the name on a press', () => {
    draw(<SwatchPicker label="Colour" options={options} value="gray" onChange={() => {}} />)
    pointer(swatch(2), 'pointerover')
    act(() => vi.advanceTimersByTime(500))
    pointer(swatch(2), 'pointerdown')
    expect(name()).toBeUndefined()
  })
})
