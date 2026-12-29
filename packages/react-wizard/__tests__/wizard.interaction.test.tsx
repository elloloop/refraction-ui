// @vitest-environment jsdom
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { Wizard, type WizardProps } from '../src/index.js'

// React 19 expects this flag when running outside a browser bundler.
;(globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }).IS_REACT_ACT_ENVIRONMENT = true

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

const steps = [
  { id: 'account', label: 'Account' },
  { id: 'team', label: 'Team', optional: true },
  { id: 'review', label: 'Review' },
]
const show = (props: Partial<WizardProps>) => act(() => root.render(<Wizard steps={steps} {...props} />))
const button = (name: string) =>
  [...container.querySelectorAll('button')].find((el) => (el.getAttribute('aria-label') ?? el.textContent) === name)!
const press = (name: string) => act(() => button(name).click())
const current = () => container.querySelector('[data-slot=step]:has([aria-current=step])')?.textContent

describe('a wizard whose finished steps can be opened', () => {
  it('goes back to a finished step, and the focus stays on it', () => {
    const onStepChange = vi.fn()
    show({ defaultStep: 2, openFinishedSteps: true, onStepChange })
    expect(button('Account').disabled).toBe(false)
    act(() => button('Account').focus())
    press('Account')
    expect(onStepChange.mock.calls).toEqual([[0]])
    expect(current()).toContain('Account')
    expect(document.activeElement).toBe(button('Account'))
    // The current one does nothing, and the ones ahead are no buttons.
    press('Account')
    expect(onStepChange).toHaveBeenCalledTimes(1)
    expect(button('Team')).toBeUndefined()
  })

  it('has no such buttons unless you ask for them', () => {
    show({ defaultStep: 2 })
    expect(button('Account')).toBeUndefined()
  })

  it('moves only when you change `step`, if you keep it yourself', () => {
    const onStepChange = vi.fn()
    show({ step: 2, openFinishedSteps: true, onStepChange })
    press('Account')
    expect(onStepChange).toHaveBeenCalledWith(0)
    expect(current()).toContain('Review')
  })
})

describe('a wizard at work', () => {
  it('stays on its step, and its main button says so', () => {
    const onStepChange = vi.fn()
    const onComplete = vi.fn()
    show({ defaultStep: 2, openFinishedSteps: true, loading: true, loadingLabel: 'Sending…', onStepChange, onComplete })
    const main = button('Sending…')
    expect(main.getAttribute('aria-busy')).toBe('true')
    expect(main.disabled).toBe(false)
    act(() => main.click())
    expect(onComplete).not.toHaveBeenCalled()
    expect(button('Back').disabled).toBe(true)
    expect(button('Account').disabled).toBe(true)

    show({ defaultStep: 2, openFinishedSteps: true, onStepChange, onComplete })
    press('Complete')
    expect(onComplete).toHaveBeenCalledTimes(1)
    expect(onStepChange).not.toHaveBeenCalled()
  })
})

describe('a wizard like the Flutter one', () => {
  it('shows the last step for a start past the end, and the first for one before it', () => {
    show({ defaultStep: 9 })
    expect(current()).toContain('Review')
    act(() => root.unmount())
    root = createRoot(container)
    show({ defaultStep: -3 })
    expect(current()).toContain('Account')
  })

  it('names an open step with its number and whether it is optional', () => {
    show({ defaultStep: 2, openFinishedSteps: true })
    const trigger = container.querySelectorAll('[data-slot=step-trigger]')[1]!
    const named = trigger
      .getAttribute('aria-labelledby')!
      .split(' ')
      .map((id) => document.getElementById(id)!)
    expect(named).toHaveLength(3)
    expect(named[1]).toBe(trigger)
    expect(named[2]!.textContent).toContain('ptional')
  })
})
