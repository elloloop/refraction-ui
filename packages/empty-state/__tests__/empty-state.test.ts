import { describe, it, expect } from 'vitest'
import { createEmptyState } from '../src/empty-state.js'
import {
  emptyStateActionsClass,
  emptyStateDescriptionClass,
  emptyStateIconChipVariants,
  emptyStateTitleClass,
  emptyStateTokens,
  emptyStateVariants,
} from '../src/empty-state.styles.js'

describe('createEmptyState', () => {
  it('defaults data-tone to neutral', () => {
    expect(createEmptyState().dataAttributes['data-tone']).toBe('neutral')
  })

  it('sets data-tone to the selected tone', () => {
    expect(createEmptyState({ tone: 'danger' }).dataAttributes['data-tone']).toBe(
      'danger',
    )
  })
})

describe('emptyStateIconChipVariants', () => {
  it.each([
    ['neutral', 'bg-[var(--rfr-empty-state-icon-bg,hsl(var(--muted)))]'],
    ['success', 'bg-[var(--rfr-empty-state-success-icon-bg,hsl(var(--success)/0.08))]'],
    ['warning', 'bg-[var(--rfr-empty-state-warning-icon-bg,hsl(var(--warning)/0.08))]'],
    ['danger', 'bg-[var(--rfr-empty-state-danger-icon-bg,hsl(var(--destructive-text,var(--destructive))/0.08))]'],
  ] as const)('applies %s tone chip class', (tone, klass) => {
    expect(emptyStateIconChipVariants({ tone })).toContain(klass)
  })
})

it('sizes an icon that has no size of its own, and lets a class on it win', () => {
  expect(emptyStateIconChipVariants()).toContain(
    '[:where(&>svg:not([width]))]:size-[var(--rfr-empty-state-glyph-size,1.5rem)]',
  )
})

it('sets the title as the other headings of the theme', () => {
  expect(emptyStateTitleClass).toContain('leading-[var(--heading-line-height,1.2)]')
  expect(emptyStateTitleClass).toContain('tracking-[var(--heading-letter-spacing,-0.02em)]')
})

describe('emptyStateVariants', () => {
  it('adds border classes when bordered', () => {
    const classes = emptyStateVariants({ bordered: 'true' })
    expect(classes).toContain('border-[color:var(--rfr-empty-state-border,')
    expect(classes).toContain('rounded-[var(--rfr-empty-state-radius,')
  })

  it('omits border classes by default', () => {
    expect(emptyStateVariants()).not.toContain('border-[color:var(--rfr-empty-state-border,')
  })
})

describe('emptyStateTokens', () => {
  it('reads every custom property it declares, with the fallback it declares', () => {
    const classes = [
      emptyStateVariants({ bordered: 'true' }),
      ...(['neutral', 'success', 'warning', 'danger'] as const).map((tone) => emptyStateIconChipVariants({ tone })),
      emptyStateTitleClass,
      emptyStateDescriptionClass,
      emptyStateActionsClass,
    ].join(' ')
    for (const { variable, fallback } of Object.values(emptyStateTokens.tokens)) {
      expect(classes).toContain(`var(${variable},${fallback})`)
    }
  })
})
