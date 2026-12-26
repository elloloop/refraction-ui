import { describe, it, expect } from 'vitest'
import {
  statColumns,
  createStatGrid,
  statDescriptionClass,
  statGridTokens,
  statGridVariants,
  statItemVariants,
  statLabelVariants,
  statValueVariants,
} from '../src/index.js'

describe('statColumns', () => {
  it('returns 1 for a single item', () => {
    expect(statColumns(1)).toBe(1)
  })

  it('returns 2 for two items', () => {
    expect(statColumns(2)).toBe(2)
  })

  it('returns 3 for three items', () => {
    expect(statColumns(3)).toBe(3)
  })

  it('caps at 3 for five items (default max)', () => {
    expect(statColumns(5)).toBe(3)
  })

  it('respects a custom max', () => {
    expect(statColumns(5, 4)).toBe(4)
    expect(statColumns(2, 4)).toBe(2)
  })

  it('returns 1 for zero or negative counts', () => {
    expect(statColumns(0)).toBe(1)
  })
})

describe('createStatGrid', () => {
  it('returns role="list" in ariaProps', () => {
    const { ariaProps } = createStatGrid()
    expect(ariaProps.role).toBe('list')
  })

  it('returns an empty dataAttributes object', () => {
    const { dataAttributes } = createStatGrid()
    expect(dataAttributes).toEqual({})
  })
})

describe('statGridTokens', () => {
  const variants = ['plain', 'card'] as const
  const tones = ['default', 'positive', 'negative', 'caution'] as const
  const classes = [
    ...variants.flatMap((variant) => [
      statGridVariants({ variant, columns: 'auto' }),
      statItemVariants({ variant }),
      ...tones.map((tone) => statValueVariants({ variant, tone })),
    ]),
    statLabelVariants(),
    statDescriptionClass,
  ].join(' ')

  it.each(Object.entries(statGridTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-stat-grid-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })

  it('gives a value one colour, whatever its variant and tone', () => {
    for (const variant of variants)
      for (const tone of tones)
        expect(statValueVariants({ variant, tone }).match(/text-\[color:/g)).toHaveLength(1)
  })
})
