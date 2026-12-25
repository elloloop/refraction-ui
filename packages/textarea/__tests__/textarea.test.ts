import { describe, it, expect } from 'vitest'
import { createTextarea } from '../src/textarea.js'
import { textareaTokens, textareaVariants } from '../src/textarea.styles.js'

describe('createTextarea', () => {
  it('returns empty ariaProps and dataAttributes by default', () => {
    const api = createTextarea()
    expect(api.ariaProps).toEqual({})
    expect(api.dataAttributes).toEqual({})
  })

  it('sets aria-disabled and data-disabled when disabled', () => {
    const api = createTextarea({ disabled: true })
    expect(api.ariaProps['aria-disabled']).toBe(true)
    expect(api.dataAttributes['data-disabled']).toBe('')
  })

  it('sets data-readonly when readOnly', () => {
    const api = createTextarea({ readOnly: true })
    expect(api.dataAttributes['data-readonly']).toBe('')
  })

  it('sets aria-required when required', () => {
    const api = createTextarea({ required: true })
    expect(api.ariaProps['aria-required']).toBe(true)
  })

  it('sets aria-invalid and data-invalid when aria-invalid is true', () => {
    const api = createTextarea({ 'aria-invalid': true })
    expect(api.ariaProps['aria-invalid']).toBe(true)
    expect(api.dataAttributes['data-invalid']).toBe('')
  })

  it('handles combined disabled and readOnly states', () => {
    const api = createTextarea({ disabled: true, readOnly: true })
    expect(api.ariaProps['aria-disabled']).toBe(true)
    expect(api.dataAttributes['data-disabled']).toBe('')
    expect(api.dataAttributes['data-readonly']).toBe('')
  })

  it('accepts rows and maxRows without error', () => {
    const api = createTextarea({ rows: 5, maxRows: 10 })
    expect(api.ariaProps).toEqual({})
    expect(api.dataAttributes).toEqual({})
  })
})

describe('textareaVariants', () => {
  it('returns default size classes', () => {
    const classes = textareaVariants()
    expect(classes).toContain('min-h-[var(--rfr-textarea-height,calc(var(--input-height,2.5rem)*1.5))]')
    expect(classes).toContain('rounded-[var(--rfr-textarea-radius,calc(var(--radius)-2px))]')
  })

  it('returns sm size classes', () => {
    const classes = textareaVariants({ size: 'sm' })
    expect(classes).toContain('min-h-[var(--rfr-textarea-height-sm,var(--input-height,2.5rem))]')
    expect(classes).toContain('text-[length:var(--rfr-textarea-font-size-sm,var(--font-size-xs,0.75rem))]')
  })

  it('returns lg size classes', () => {
    const classes = textareaVariants({ size: 'lg' })
    expect(classes).toContain('min-h-[var(--rfr-textarea-height-lg,calc(var(--input-height,2.5rem)*2))]')
    expect(classes).toContain('text-[length:var(--rfr-textarea-font-size-lg,var(--font-size-base,1rem))]')
  })

  it('appends custom className', () => {
    const classes = textareaVariants({ className: 'my-custom' })
    expect(classes).toContain('my-custom')
  })
})

describe('createTextarea - rows prop', () => {
  it('rows prop does not affect ariaProps', () => {
    const api = createTextarea({ rows: 3 })
    expect(api.ariaProps).toEqual({})
  })

  it('rows prop does not affect dataAttributes', () => {
    const api = createTextarea({ rows: 10 })
    expect(api.dataAttributes).toEqual({})
  })
})

describe('createTextarea - maxRows prop', () => {
  it('sets no style unless maxRows is given', () => {
    expect(createTextarea({ rows: 3 }).style).toEqual({})
    expect(createTextarea({ rows: 3, maxRows: 0 }).style).toEqual({})
  })

  it('grows with the text up to maxRows, with the padding and outline of the brand', () => {
    const { style } = createTextarea({ maxRows: 6 })
    expect(style.fieldSizing).toBe('content')
    expect(style.maxHeight).toMatch(/^calc\(6 \* 1lh \+ 2 \* var\(--rfr-textarea-padding-y,/)
    expect(style.maxHeight).toContain('--rfr-textarea-border-width')
    expect(style.minHeight).toBeUndefined()
  })

  it('keeps rows as the least height, and never above maxRows', () => {
    expect(createTextarea({ rows: 2, maxRows: 6 }).style.minHeight).toMatch(/^calc\(2 \* 1lh/)
    expect(createTextarea({ rows: 9, maxRows: 6 }).style.minHeight).toMatch(/^calc\(6 \* 1lh/)
  })

  it('maxRows prop does not affect ariaProps', () => {
    const api = createTextarea({ maxRows: 20 })
    expect(api.ariaProps).toEqual({})
  })

  it('maxRows prop does not affect dataAttributes', () => {
    const api = createTextarea({ maxRows: 15 })
    expect(api.dataAttributes).toEqual({})
  })

  it('rows and maxRows together do not affect state', () => {
    const api = createTextarea({ rows: 3, maxRows: 10 })
    expect(api.ariaProps).toEqual({})
    expect(api.dataAttributes).toEqual({})
  })
})

describe('createTextarea - combined disabled + readOnly + required + invalid', () => {
  it('all four states set all relevant aria and data attributes', () => {
    const api = createTextarea({
      disabled: true,
      readOnly: true,
      required: true,
      'aria-invalid': true,
    })
    expect(api.ariaProps['aria-disabled']).toBe(true)
    expect(api.ariaProps['aria-required']).toBe(true)
    expect(api.ariaProps['aria-invalid']).toBe(true)
    expect(api.dataAttributes['data-disabled']).toBe('')
    expect(api.dataAttributes['data-readonly']).toBe('')
    expect(api.dataAttributes['data-invalid']).toBe('')
  })

  it('disabled + required sets both without readonly or invalid', () => {
    const api = createTextarea({ disabled: true, required: true })
    expect(api.ariaProps['aria-disabled']).toBe(true)
    expect(api.ariaProps['aria-required']).toBe(true)
    expect(api.ariaProps['aria-invalid']).toBeUndefined()
    expect(api.dataAttributes['data-disabled']).toBe('')
    expect(api.dataAttributes['data-readonly']).toBeUndefined()
    expect(api.dataAttributes['data-invalid']).toBeUndefined()
  })
})

describe('createTextarea - default state is clean', () => {
  it('default state returns no ariaProps keys', () => {
    const api = createTextarea()
    expect(Object.keys(api.ariaProps)).toHaveLength(0)
  })

  it('default state returns no dataAttributes keys', () => {
    const api = createTextarea()
    expect(Object.keys(api.dataAttributes)).toHaveLength(0)
  })

  it('default state with empty object is also clean', () => {
    const api = createTextarea({})
    expect(api.ariaProps).toEqual({})
    expect(api.dataAttributes).toEqual({})
  })
})

describe('textareaTokens', () => {
  const classes = (['sm', 'default', 'lg'] as const).map((size) => textareaVariants({ size })).join(' ')

  it.each(Object.entries(textareaTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(classes).toContain(`var(${token.variable},${token.fallback})`)
  })
})

describe('a read-only textarea', () => {
  it('is filled as the theme fills what is quiet, and keeps its outline under the pointer', () => {
    const classes = textareaVariants()
    expect(classes).toContain('data-[readonly]:bg-[var(--rfr-textarea-bg-readonly,hsl(var(--muted)))]')
    expect(classes).toContain('hover:[&:enabled:not([data-readonly],[aria-invalid=true])]:border-[color:var(--rfr-textarea-border-hover,')
    expect(classes).not.toContain('enabled:hover:border-')
  })
})
