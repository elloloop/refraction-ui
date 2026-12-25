// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { SwatchPicker, type SwatchOption } from '../src/index.js'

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
    expect(radios()[1].nextElementSibling!.className).toContain('[outline:2px_solid_var(--rfr-swatch-picker-border-checked,hsl(var(--foreground)))]')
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

  it('shows the first colour as chosen when the value is none of them', () => {
    draw(<SwatchPicker label="Colour" options={options} value={'pink' as 'red'} onChange={() => {}} />)
    expect(radios().map((radio) => radio.checked)).toEqual([true, false, false])
  })

  it('offers nothing to choose while disabled, and takes a class and other attributes', () => {
    draw(<SwatchPicker label="Colour" options={options} value="gray" onChange={() => {}} disabled className="mt-2" data-testid="picker" />)
    expect(radios().every((radio) => radio.disabled)).toBe(true)
    const group = container.querySelector('[data-testid="picker"]')!
    expect(group.className).toContain('mt-2')
    expect(group.className).toContain('flex-wrap')
  })
})
