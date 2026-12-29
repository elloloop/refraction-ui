import { describe, it, expect } from 'vitest'
import { touchTextClass } from '@refraction-ui/shared'
import { createInput, getInputAriaProps, resolveAriaInvalid } from '../src/input.js'
import {
  inputIconVariants,
  inputLeadingIconPadding,
  inputTokens,
  inputTrailingIconPadding,
  inputTrailingIconsPadding,
  inputVariants,
} from '../src/input.styles.js'

describe('createInput', () => {
  it('returns empty ariaProps and dataAttributes by default', () => {
    const api = createInput()
    expect(api.ariaProps).toEqual({})
    expect(api.dataAttributes).toEqual({})
  })

  it('sets aria-disabled and data-disabled when disabled', () => {
    const api = createInput({ disabled: true })
    expect(api.ariaProps['aria-disabled']).toBe(true)
    expect(api.dataAttributes['data-disabled']).toBe('')
  })

  it('sets data-readonly when readOnly', () => {
    const api = createInput({ readOnly: true })
    expect(api.dataAttributes['data-readonly']).toBe('')
  })

  it('sets aria-required when required', () => {
    const api = createInput({ required: true })
    expect(api.ariaProps['aria-required']).toBe(true)
  })

  it('sets aria-invalid and data-invalid when aria-invalid is true', () => {
    const api = createInput({ 'aria-invalid': true })
    expect(api.ariaProps['aria-invalid']).toBe(true)
    expect(api.dataAttributes['data-invalid']).toBe('')
  })

  it('handles combined disabled and readOnly states', () => {
    const api = createInput({ disabled: true, readOnly: true })
    expect(api.ariaProps['aria-disabled']).toBe(true)
    expect(api.dataAttributes['data-disabled']).toBe('')
    expect(api.dataAttributes['data-readonly']).toBe('')
  })
})

describe('getInputAriaProps', () => {
  it('returns empty object for default state', () => {
    expect(getInputAriaProps({})).toEqual({})
  })

  it('returns aria-disabled when disabled', () => {
    const props = getInputAriaProps({ disabled: true })
    expect(props['aria-disabled']).toBe(true)
  })

  it('returns aria-invalid when invalid', () => {
    const props = getInputAriaProps({ invalid: true })
    expect(props['aria-invalid']).toBe(true)
  })

  it('returns aria-required when required', () => {
    const props = getInputAriaProps({ required: true })
    expect(props['aria-required']).toBe(true)
  })
})

describe('inputVariants', () => {
  it('returns default size classes', () => {
    const classes = inputVariants()
    expect(classes).toContain('h-[var(--rfr-input-height,var(--input-height,2.5rem))]')
    expect(classes).toContain('rounded-[var(--rfr-input-radius,calc(var(--radius)-2px))]')
  })

  it('returns sm size classes', () => {
    const classes = inputVariants({ size: 'sm' })
    expect(classes).toContain('h-[var(--rfr-input-height-sm,calc(var(--input-height,2.5rem)-0.5rem))]')
    expect(classes).toContain('text-[length:var(--rfr-input-font-size-sm,var(--font-size-xs,0.75rem))]')
  })

  it('returns lg size classes', () => {
    const classes = inputVariants({ size: 'lg' })
    expect(classes).toContain('h-[var(--rfr-input-height-lg,calc(var(--input-height,2.5rem)+0.25rem))]')
    expect(classes).toContain('text-[length:var(--rfr-input-font-size-lg,var(--font-size-base,1rem))]')
  })

  it('has the least text size of a touch screen in every size, and says its own, so that a larger one stays', () => {
    for (const size of ['sm', 'default', 'lg'] as const) expect(inputVariants({ size }).split(' ')).toContain(touchTextClass)
    expect(inputVariants({ size: 'sm' }).split(' ')).toContain(
      '[--typed-text-size:var(--rfr-input-font-size-sm,var(--font-size-xs,0.75rem))]',
    )
    expect(inputVariants().split(' ')).toContain(
      '[--typed-text-size:var(--rfr-input-font-size,var(--font-size-sm,0.875rem))]',
    )
  })

  it('appends custom className', () => {
    const classes = inputVariants({ className: 'my-custom' })
    expect(classes).toContain('my-custom')
  })
})

describe('resolveAriaInvalid', () => {
  it('returns undefined when neither aria-invalid nor validationState set', () => {
    expect(resolveAriaInvalid(undefined, undefined)).toBeUndefined()
  })

  it('maps validationState invalid → true', () => {
    expect(resolveAriaInvalid(undefined, 'invalid')).toBe(true)
  })

  it('maps validationState valid → false', () => {
    expect(resolveAriaInvalid(undefined, 'valid')).toBe(false)
  })

  it('explicit aria-invalid takes precedence over validationState', () => {
    expect(resolveAriaInvalid(true, 'valid')).toBe(true)
    expect(resolveAriaInvalid(false, 'invalid')).toBe(false)
  })
})

describe('createInput - validationState', () => {
  it('validationState invalid sets aria-invalid true and data-invalid', () => {
    const api = createInput({ validationState: 'invalid' })
    expect(api.ariaProps['aria-invalid']).toBe(true)
    expect(api.dataAttributes['data-invalid']).toBe('')
  })

  it('validationState valid sets aria-invalid false and no data-invalid', () => {
    const api = createInput({ validationState: 'valid' })
    expect(api.ariaProps['aria-invalid']).toBe(false)
    expect(api.dataAttributes['data-invalid']).toBeUndefined()
  })

  it('explicit aria-invalid overrides validationState valid', () => {
    const api = createInput({ validationState: 'valid', 'aria-invalid': true })
    expect(api.ariaProps['aria-invalid']).toBe(true)
    expect(api.dataAttributes['data-invalid']).toBe('')
  })

  it('default (no validationState) emits no aria-invalid', () => {
    const api = createInput()
    expect(api.ariaProps['aria-invalid']).toBeUndefined()
  })
})

describe('inputVariants - validationState', () => {
  it('valid applies success border classes', () => {
    const classes = inputVariants({ validationState: 'valid' })
    expect(classes).toContain('border-[color:var(--rfr-input-border-valid,hsl(var(--success-text,var(--success))))]')
    expect(classes).toContain('focus-visible:[outline:2px_solid_var(--rfr-input-border-valid,hsl(var(--success-text,var(--success))))]')
  })

  it('invalid applies destructive border classes', () => {
    const classes = inputVariants({ validationState: 'invalid' })
    expect(classes).toContain('border-[color:var(--rfr-input-border-invalid,hsl(var(--destructive-text,var(--destructive))))]')
    expect(classes).toContain('focus-visible:[outline:2px_solid_var(--rfr-input-border-invalid,hsl(var(--destructive-text,var(--destructive))))]')
  })

  it('omitting validationState produces no validation border classes', () => {
    const classes = inputVariants().split(' ')
    expect(classes).not.toContain('border-[color:var(--rfr-input-border-valid,hsl(var(--success-text,var(--success))))]')
    expect(classes).not.toContain('border-[color:var(--rfr-input-border-invalid,hsl(var(--destructive-text,var(--destructive))))]')
  })
})

describe('createInput - InputType coverage', () => {
  const inputTypes = ['text', 'password', 'email', 'number', 'tel', 'url', 'search'] as const

  it.each(inputTypes)('type "%s" can be passed without error', (type) => {
    const api = createInput({ type })
    expect(api.ariaProps).toEqual({})
    expect(api.dataAttributes).toEqual({})
  })
})

describe('createInput - combined states', () => {
  it('disabled + required + invalid sets all relevant props', () => {
    const api = createInput({ disabled: true, required: true, 'aria-invalid': true })
    expect(api.ariaProps['aria-disabled']).toBe(true)
    expect(api.ariaProps['aria-required']).toBe(true)
    expect(api.ariaProps['aria-invalid']).toBe(true)
    expect(api.dataAttributes['data-disabled']).toBe('')
    expect(api.dataAttributes['data-invalid']).toBe('')
  })

  it('disabled + readOnly + required + invalid sets all states', () => {
    const api = createInput({ disabled: true, readOnly: true, required: true, 'aria-invalid': true })
    expect(api.ariaProps['aria-disabled']).toBe(true)
    expect(api.ariaProps['aria-required']).toBe(true)
    expect(api.ariaProps['aria-invalid']).toBe(true)
    expect(api.dataAttributes['data-disabled']).toBe('')
    expect(api.dataAttributes['data-readonly']).toBe('')
    expect(api.dataAttributes['data-invalid']).toBe('')
  })
})

describe('createInput - default props produce clean output', () => {
  it('default call returns empty ariaProps', () => {
    const api = createInput()
    expect(Object.keys(api.ariaProps)).toHaveLength(0)
  })

  it('default call returns empty dataAttributes', () => {
    const api = createInput()
    expect(Object.keys(api.dataAttributes)).toHaveLength(0)
  })
})

describe('getInputAriaProps - all combinations', () => {
  it('all flags false returns empty object', () => {
    const props = getInputAriaProps({ disabled: false, readOnly: false, required: false, invalid: false })
    expect(props).toEqual({})
  })

  it('disabled + invalid returns both aria props', () => {
    const props = getInputAriaProps({ disabled: true, invalid: true })
    expect(props['aria-disabled']).toBe(true)
    expect(props['aria-invalid']).toBe(true)
  })

  it('required + invalid returns both aria props', () => {
    const props = getInputAriaProps({ required: true, invalid: true })
    expect(props['aria-required']).toBe(true)
    expect(props['aria-invalid']).toBe(true)
  })

  it('all flags true returns all aria props', () => {
    const props = getInputAriaProps({ disabled: true, readOnly: true, required: true, invalid: true })
    expect(props['aria-disabled']).toBe(true)
    expect(props['aria-required']).toBe(true)
    expect(props['aria-invalid']).toBe(true)
  })

  it('readOnly alone does not add any aria props', () => {
    const props = getInputAriaProps({ readOnly: true })
    expect(props).toEqual({})
  })
})

describe('inputVariants sizes are not overridden by the base', () => {
  const tokens = (s: string) => s.split(/\s+/)
  it('sm has its own height and text size and not the default ones', () => {
    const cls = tokens(inputVariants({ size: 'sm' }))
    expect(cls).toEqual(expect.arrayContaining([
        'h-[var(--rfr-input-height-sm,calc(var(--input-height,2.5rem)-0.5rem))]',
        'text-[length:var(--rfr-input-font-size-sm,var(--font-size-xs,0.75rem))]',
      ]))
    expect(cls).not.toContain('h-[var(--rfr-input-height,var(--input-height,2.5rem))]')
    expect(cls).not.toContain('text-[length:var(--rfr-input-font-size,var(--font-size-sm,0.875rem))]')
  })
})

describe('an input marked invalid by its attribute alone', () => {
  it('has the invalid outline and ring in every state', () => {
    for (const validationState of ['none', 'valid', 'invalid'] as const) {
      const cls = inputVariants({ validationState }).split(' ')
      expect(cls.some((c) => c.startsWith('aria-[invalid=true]:border-[color:var(--rfr-input-border-invalid,'))).toBe(true)
      expect(cls.some((c) => c.startsWith('aria-[invalid=true]:focus-visible:[outline:2px_solid_var(--rfr-input-border-invalid,'))).toBe(true)
    }
  })
})

describe('inputTokens', () => {
  const classes = [
    ...(['sm', 'default', 'lg'] as const).map((size) => inputVariants({ size })),
    ...(['valid', 'invalid'] as const).map((validationState) => inputVariants({ validationState })),
    inputIconVariants({ side: 'leading', disabled: 'true' }),
    inputIconVariants({ side: 'trailing' }),
    inputLeadingIconPadding,
    inputTrailingIconPadding,
    inputTrailingIconsPadding,
  ].join(' ')

  it.each(Object.entries(inputTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(classes).toContain(`var(${token.variable},${token.fallback})`)
  })
})

describe('the icons at the end of an input', () => {
  it('are the check in the color of what is valid, and an icon as muted as the one in front', () => {
    const muted = 'text-[color:var(--rfr-input-icon-fg,hsl(var(--muted-foreground)))]'
    expect(inputIconVariants({ side: 'leading' })).toContain(muted)
    expect(inputIconVariants({ side: 'trailingIcon' })).toContain(muted)
    expect(inputIconVariants({ side: 'trailing' })).not.toContain(muted)
  })

  it('stand beside each other in the room the input keeps for both', () => {
    expect(inputIconVariants({ side: 'trailingIcon' }).split(' ')).toContain('end-[calc(var(--rfr-input-padding-x,0.75rem)+var(--rfr-input-border-width,max(1px,var(--border-width,1px))))]')
    expect(inputIconVariants({ side: 'beforeTrailingIcon' }).split(' ')).toContain('end-[calc(var(--rfr-input-padding-x,0.75rem)+var(--rfr-input-border-width,max(1px,var(--border-width,1px)))+1.5rem)]')
    expect(inputTrailingIconsPadding).toBe('pe-[calc(var(--rfr-input-padding-x,0.75rem)+3rem)]')
  })
})

describe('a read-only input', () => {
  it('is filled as the theme fills what is quiet, and keeps its outline under the pointer', () => {
    const classes = inputVariants()
    expect(classes).toContain('data-[readonly]:bg-[var(--rfr-input-bg-readonly,hsl(var(--muted)))]')
    expect(classes).toContain('hover:[&:enabled:not([data-readonly])]:border-[color:var(--rfr-input-border-hover,')
    expect(classes).not.toContain('enabled:hover:border-')
  })
})

describe('inputVariants - right to left', () => {
  it('keeps the icons and their room at the start and the end of the text', () => {
    const all = [
      ...(['leading', 'trailing', 'beforeTrailingIcon', 'trailingIcon'] as const).map((side) =>
        inputIconVariants({ side }),
      ),
      inputLeadingIconPadding,
      inputTrailingIconPadding,
      inputTrailingIconsPadding,
      inputVariants(),
    ].join(' ')
    expect(all).not.toMatch(/(^| )(file:)?(left|right|pl|pr|ml|mr)-/)
  })
})
