import { describe, it, expect } from 'vitest'
import {
  createTable,
  tableCaptionClass,
  tableCaptionTextClass,
  tableCellVariants,
  tableContainerClass,
  tableHeadVariants,
  tableRootVariants,
  tableRowVariants,
  tableTokens,
} from '../src/index.js'

const tokens = (s: string) => s.split(/\s+/)

describe('table core', () => {
  it('exposes density and head tone as data attributes', () => {
    expect(createTable().dataAttributes).toEqual({
      'data-slot': 'table',
      'data-density': 'default',
      'data-head-tone': 'default',
    })
    expect(createTable({ density: 'compact', headTone: 'eyebrow' }).dataAttributes['data-density']).toBe('compact')
  })

  it('fixed layout is opt-in', () => {
    expect(tokens(tableRootVariants())).not.toContain('table-fixed')
    expect(tokens(tableRootVariants({ fixed: 'true' }))).toContain('table-fixed')
  })

  it('aligns with logical text classes and pads by density', () => {
    expect(tokens(tableCellVariants({ align: 'end' }))).toContain('text-end')
    expect(tokens(tableCellVariants({ density: 'compact' }))).toContain('py-[var(--rfr-table-padding-y-compact,0.375rem)]')
    expect(tokens(tableCellVariants({ numeric: 'true' }))).toContain('tabular-nums')
    expect(tokens(tableHeadVariants({ tone: 'eyebrow' }))).toContain('uppercase')
  })

  it('fills a selected row, and no other', () => {
    expect(tableRowVariants({ selected: 'true' })).toContain('--rfr-table-row-bg-selected')
    expect(tableRowVariants()).not.toContain('--rfr-table-row-bg-selected')
  })

  it('reads every custom property it declares, with the fallback it declares', () => {
    const classes = [
      tableContainerClass,
      tableCaptionClass,
      tableCaptionTextClass,
      tableRowVariants({ selected: 'true' }),
      tableRootVariants(),
      tableHeadVariants(),
      tableHeadVariants({ density: 'compact', tone: 'eyebrow' }),
      tableCellVariants(),
      tableCellVariants({ density: 'compact' }),
    ].join(' ')
    for (const { variable, fallback } of Object.values(tableTokens.tokens)) {
      expect(classes).toContain(`var(${variable},${fallback})`)
    }
  })
})
