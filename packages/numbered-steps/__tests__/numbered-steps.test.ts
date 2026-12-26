import { describe, it, expect } from 'vitest'
import {
  padOrdinal,
  stepColumns,
  fewerStepColumns,
  createNumberedSteps,
  numberedStepsBodyClass,
  numberedStepsItemClass,
  numberedStepsOrdinalClass,
  numberedStepsTitleClass,
  numberedStepsTokens,
  numberedStepsVariants,
} from '../src/index.js'

describe('padOrdinal', () => {
  it('zero-pads single-digit numbers', () => {
    expect(padOrdinal(1)).toBe('01')
    expect(padOrdinal(9)).toBe('09')
  })

  it('does not pad two-digit numbers', () => {
    expect(padOrdinal(10)).toBe('10')
    expect(padOrdinal(12)).toBe('12')
  })
})

describe('stepColumns', () => {
  it('clamps below 2 up to 2', () => {
    expect(stepColumns(1)).toBe(2)
    expect(stepColumns(0)).toBe(2)
  })

  it('passes through counts in range 2–5', () => {
    expect(stepColumns(2)).toBe(2)
    expect(stepColumns(3)).toBe(3)
    expect(stepColumns(4)).toBe(4)
    expect(stepColumns(5)).toBe(5)
  })

  it('clamps above 5 to 5', () => {
    expect(stepColumns(6)).toBe(5)
    expect(stepColumns(10)).toBe(5)
  })
})

describe('fewerStepColumns', () => {
  it('takes the number that leaves the fewest places empty', () => {
    expect(fewerStepColumns(4, 4)).toBe(2)
    expect(fewerStepColumns(5, 5)).toBe(3)
    expect(fewerStepColumns(6, 5)).toBe(3)
    expect(fewerStepColumns(6, 3)).toBe(2)
    expect(fewerStepColumns(8, 5)).toBe(4)
  })

  it('takes one less where no number is even', () => {
    expect(fewerStepColumns(3, 3)).toBe(2)
  })

  it('ends at a single column', () => {
    expect(fewerStepColumns(4, 2)).toBe(1)
    expect(fewerStepColumns(1, 2)).toBe(1)
    expect(fewerStepColumns(4, 1)).toBe(1)
  })
})

describe('createNumberedSteps', () => {
  it('returns role="list" as the aria role', () => {
    const { ariaProps } = createNumberedSteps()
    expect(ariaProps.role).toBe('list')
  })

  it('includes a data-component attribute', () => {
    const { dataAttributes } = createNumberedSteps()
    expect(dataAttributes['data-component']).toBe('numbered-steps')
  })
})

describe('the look of numbered steps', () => {
  const everyClass = [
    numberedStepsVariants(),
    numberedStepsItemClass,
    numberedStepsOrdinalClass,
    numberedStepsTitleClass,
    numberedStepsBodyClass,
  ].join(' ')

  it('reads every custom property it declares, with the fallback it declares', () => {
    for (const { variable, fallback } of Object.values(numberedStepsTokens.tokens)) {
      expect(everyClass).toContain(`var(${variable},${fallback.replaceAll(' ', '_')})`)
    }
  })

  it('sets the number of columns from the variant', () => {
    expect(numberedStepsVariants()).toContain('[--numbered-steps-columns:3]')
    expect(numberedStepsVariants({ columns: '5' })).toContain('[--numbered-steps-columns:5]')
  })
})
