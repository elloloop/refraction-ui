import { describe, it, expect } from 'vitest'
import {
  clampPercent,
  createMasteryBar,
  masteryBarFillVariants,
  masteryBarHeaderClass,
  masteryBarLabelClass,
  masteryBarLeadingLabelClass,
  masteryBarTokens,
  masteryBarVariants,
} from '../src/index.js'

describe('clampPercent', () => {
  it('clamps negative values to 0', () => {
    expect(clampPercent(-5)).toBe(0)
  })

  it('passes through in-range values unchanged', () => {
    expect(clampPercent(50)).toBe(50)
  })

  it('clamps values above 100 to 100', () => {
    expect(clampPercent(120)).toBe(100)
  })

  it('treats NaN as 0', () => {
    expect(clampPercent(NaN)).toBe(0)
  })

  it('preserves boundary values exactly', () => {
    expect(clampPercent(0)).toBe(0)
    expect(clampPercent(100)).toBe(100)
  })
})

describe('createMasteryBar', () => {
  it('returns role=progressbar in ariaProps', () => {
    const { ariaProps } = createMasteryBar({ value: 42 })
    expect(ariaProps['role']).toBe('progressbar')
  })

  it('sets aria-valuenow to the clamped value', () => {
    expect(createMasteryBar({ value: 75 }).ariaProps['aria-valuenow']).toBe(75)
    expect(createMasteryBar({ value: -10 }).ariaProps['aria-valuenow']).toBe(0)
    expect(createMasteryBar({ value: 150 }).ariaProps['aria-valuenow']).toBe(100)
  })

  it('sets aria-valuemin=0 and aria-valuemax=100', () => {
    const { ariaProps } = createMasteryBar({ value: 50 })
    expect(ariaProps['aria-valuemin']).toBe(0)
    expect(ariaProps['aria-valuemax']).toBe(100)
  })

  it('emits data-value as a string of the clamped value', () => {
    expect(createMasteryBar({ value: 30 }).dataAttributes['data-value']).toBe('30')
  })

  it('is named by the leading label', () => {
    expect(createMasteryBar({ value: 30, leadingLabel: 'Fractions' }).ariaProps['aria-label']).toBe('Fractions')
    expect(createMasteryBar({ value: 30 }).ariaProps['aria-label']).toBe('Mastery progress')
  })
})

describe('masteryBarTokens', () => {
  const classes = [
    ...(['sm', 'md', 'lg'] as const).map((size) => masteryBarVariants({ size })),
    masteryBarFillVariants({ muted: 'true' }),
    masteryBarFillVariants({ muted: 'false' }),
    masteryBarHeaderClass,
    masteryBarLabelClass,
    masteryBarLeadingLabelClass,
  ].join(' ')

  it.each(Object.entries(masteryBarTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-mastery-bar-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })

  it('gives a muted bar one colour, not two that compete', () => {
    expect(masteryBarFillVariants({ muted: 'true' }).match(/bg-\[/g)).toHaveLength(1)
  })

  it('does not move under reduced motion', () => {
    expect(masteryBarFillVariants()).toContain('motion-reduce:transition-none')
  })
})
