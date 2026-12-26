import { describe, expect, it } from 'vitest'
import { createSpinner } from '../src/spinner.js'
import {
  spinnerDrawingClass,
  spinnerTokens,
  spinnerTrackClass,
  spinnerVariants,
} from '../src/spinner.styles.js'

describe('createSpinner', () => {
  it('is a status that says "Loading"', () => {
    const api = createSpinner()
    expect(api.ariaProps).toEqual({ role: 'status' })
    expect(api.label).toBe('Loading')
  })

  it('takes other words', () => {
    expect(createSpinner({ label: 'Saving the plan' }).label).toBe('Saving the plan')
  })

  it('is hidden from a screen reader without words', () => {
    const api = createSpinner({ label: '' })
    expect(api.ariaProps).toEqual({ 'aria-hidden': 'true' })
    expect(api.label).toBe('')
  })
})

describe('the look of a spinner', () => {
  const classes = [
    ...(['sm', 'md', 'lg'] as const).map((size) => spinnerVariants({ size })),
    spinnerDrawingClass,
    spinnerTrackClass,
  ].join(' ')

  it.each(Object.entries(spinnerTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-spinner-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback})`)
  })

  it('is md unless told otherwise', () => {
    expect(spinnerVariants()).toBe(spinnerVariants({ size: 'md' }))
  })

  it('stands still under reduced motion', () => {
    expect(spinnerDrawingClass).toContain('motion-reduce:animate-none')
  })
})
