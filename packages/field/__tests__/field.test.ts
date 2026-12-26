import { describe, it, expect } from 'vitest'
import {
  createField,
  fieldControlClass,
  fieldErrorId,
  fieldErrorVariants,
  fieldHintId,
  fieldLabelId,
  fieldOptionalClass,
  fieldRequiredClass,
  fieldWordsClass,
  mergeDescribedBy,
  fieldTokens,
  fieldVariants,
  fieldLabelVariants,
  fieldHintVariants,
} from '../src/index.js'

describe('createField', () => {
  it('defaults to a stacked layout with a regular label', () => {
    const api = createField()
    expect(api.dataAttributes).toEqual({ 'data-slot': 'field', 'data-layout': 'stacked' })
    expect(api.rootClass).toContain('flex-col')
    expect(api.labelClass).toBe(
      'break-words text-[length:var(--rfr-field-label-font-size,var(--font-size-sm,0.875rem))] leading-5 text-[color:var(--rfr-field-label-fg,hsl(var(--foreground)))] [font-weight:var(--rfr-field-label-font-weight,500)]',
    )
    expect(api.hintClass).toBe(
      'break-words text-[length:var(--rfr-field-hint-font-size,var(--font-size-xs,0.75rem))] leading-[calc(4/3)] text-[color:var(--rfr-field-hint-fg,hsl(var(--muted-foreground)))]',
    )
  })

  it('grows only when asked', () => {
    expect(createField().rootClass).not.toContain('flex-1')
    expect(createField({ grow: false }).rootClass).not.toContain('flex-1')
    expect(createField({ grow: true }).rootClass).toContain('flex-1 basis-56')
  })

  it('lays an inline field out as control, then label, with the hint under the label', () => {
    const api = createField({ layout: 'inline' })
    expect(api.dataAttributes['data-layout']).toBe('inline')
    expect(api.rootClass).toContain('inline-grid')
    expect(api.rootClass).toContain('items-center')
    expect(api.labelClass).toBe(
      'break-words text-[length:var(--rfr-field-label-font-size,var(--font-size-sm,0.875rem))] leading-5 text-[color:var(--rfr-field-label-fg,hsl(var(--foreground)))] [font-weight:var(--rfr-field-label-font-weight-inline,400)]',
    )
    expect(api.hintClass).toContain('col-start-2')
  })

  it('lays a horizontal field out as a row that ends in the control, and wraps', () => {
    const api = createField({ layout: 'horizontal' })
    expect(api.dataAttributes['data-layout']).toBe('horizontal')
    expect(api.rootClass).toContain('flex flex-wrap items-center')
    expect(api.labelClass).toBe(createField().labelClass)
    // The words take the room that is left; the control grows only on a line of its own.
    expect(fieldWordsClass).toContain('[flex:99999_1_var(--rfr-field-words-width,14rem)]')
    expect(fieldControlClass).toContain('[flex:1_1_auto]')
  })

  it('renders an eyebrow label in either layout', () => {
    const eyebrow =
      'break-words text-[length:var(--rfr-field-eyebrow-font-size,0.6875rem)] [font-weight:var(--rfr-field-eyebrow-font-weight,600)] uppercase tracking-wider text-[color:var(--rfr-field-eyebrow-fg,hsl(var(--muted-foreground)))]'
    expect(createField({ labelTone: 'eyebrow' }).labelClass).toBe(`${eyebrow} leading-4`)
    expect(createField({ layout: 'inline', labelTone: 'eyebrow' }).labelClass).toBe(`${eyebrow} leading-5`)
  })

  it('agrees with the exported variants', () => {
    const api = createField({ layout: 'inline', grow: true, labelTone: 'eyebrow' })
    expect(api.rootClass).toBe(fieldVariants({ layout: 'inline', grow: 'true' }))
    expect(api.labelClass).toBe(fieldLabelVariants({ layout: 'inline', tone: 'eyebrow' }))
    expect(api.hintClass).toBe(fieldHintVariants({ layout: 'inline' }))
  })
})

describe('an error', () => {
  it('marks the root, and only while there is one', () => {
    expect(createField({ invalid: true }).dataAttributes['data-invalid']).toBe('')
    expect(createField({ invalid: false }).dataAttributes).not.toHaveProperty('data-invalid')
  })

  it('is exactly as large as the hint it replaces, in every layout', () => {
    for (const layout of ['stacked', 'inline', 'horizontal'] as const) {
      const { errorClass, hintClass } = createField({ layout })
      const withoutColor = (classes: string) => classes.split(' ').filter((name) => !name.startsWith('text-[color:'))
      expect(withoutColor(errorClass)).toEqual(withoutColor(hintClass))
      expect(errorClass).toContain('--rfr-field-error-fg')
    }
  })

  it('derives its id from the control id', () => {
    expect(fieldErrorId('email')).toBe('email-error')
  })
})

describe('fieldHintId', () => {
  it('derives the hint id from the control id', () => {
    expect(fieldHintId('email')).toBe('email-hint')
  })
})

describe('fieldLabelId', () => {
  it('derives the label id from the control id', () => {
    expect(fieldLabelId('plan')).toBe('plan-label')
  })
})

describe('mergeDescribedBy', () => {
  it('joins id lists and drops empty values', () => {
    expect(mergeDescribedBy('a', undefined, false, null, '', 'b')).toBe('a b')
  })

  it('splits whitespace-separated lists and removes duplicates', () => {
    expect(mergeDescribedBy('a  b', 'b c', 'a')).toBe('a b c')
  })

  it('returns undefined when nothing is left, so the attribute is omitted', () => {
    expect(mergeDescribedBy()).toBeUndefined()
    expect(mergeDescribedBy(undefined, false, '  ')).toBeUndefined()
  })
})

describe('fieldTokens', () => {
  const read = (['stacked', 'inline', 'horizontal'] as const)
    .flatMap((layout) => [
      fieldVariants({ layout }),
      fieldLabelVariants({ layout }),
      fieldLabelVariants({ layout, tone: 'eyebrow' }),
      fieldHintVariants({ layout }),
      fieldErrorVariants({ layout }),
      fieldRequiredClass,
      fieldOptionalClass,
      fieldWordsClass,
      fieldControlClass,
    ])
    .join(' ')

  it.each(Object.entries(fieldTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(read).toContain(`var(${token.variable},${token.fallback})`)
  })
})
