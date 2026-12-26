import { describe, it, expect } from 'vitest'
import { createCheckbox, checkIconPath, indeterminateIconPath } from '../src/checkbox.js'
import { checkboxVariants } from '../src/checkbox.styles.js'

describe('createCheckbox', () => {
  it('returns interactive state by default', () => {
    const api = createCheckbox()
    expect(api.isInteractive).toBe(true)
  })

  it('defaults to unchecked', () => {
    const api = createCheckbox()
    expect(api.state.checked).toBe(false)
  })

  it('sets role to checkbox', () => {
    const api = createCheckbox()
    expect(api.ariaProps.role).toBe('checkbox')
  })

  it('sets aria-checked to false by default', () => {
    const api = createCheckbox()
    expect(api.ariaProps['aria-checked']).toBe(false)
  })

  it('sets aria-checked to true when checked', () => {
    const api = createCheckbox({ checked: true })
    expect(api.ariaProps['aria-checked']).toBe(true)
  })

  it('sets aria-checked to mixed when indeterminate', () => {
    const api = createCheckbox({ checked: 'indeterminate' })
    expect(api.ariaProps['aria-checked']).toBe('mixed')
  })

  it('sets data-state to unchecked by default', () => {
    const api = createCheckbox()
    expect(api.dataAttributes['data-state']).toBe('unchecked')
  })

  it('sets data-state to checked when checked', () => {
    const api = createCheckbox({ checked: true })
    expect(api.dataAttributes['data-state']).toBe('checked')
  })

  it('sets data-state to indeterminate when indeterminate', () => {
    const api = createCheckbox({ checked: 'indeterminate' })
    expect(api.dataAttributes['data-state']).toBe('indeterminate')
  })

  it('sets aria-disabled when disabled', () => {
    const api = createCheckbox({ disabled: true })
    expect(api.ariaProps['aria-disabled']).toBe(true)
    expect(api.isInteractive).toBe(false)
  })

  it('sets data-disabled when disabled', () => {
    const api = createCheckbox({ disabled: true })
    expect(api.dataAttributes['data-disabled']).toBe('')
  })

  it('does not set data-disabled when enabled', () => {
    const api = createCheckbox()
    expect(api.dataAttributes['data-disabled']).toBeUndefined()
  })

  it('prevents Space keyboard when disabled', () => {
    const api = createCheckbox({ disabled: true })
    expect(api.keyboardHandlers[' ']).toBeDefined()
  })

  it('does not block keyboard when enabled', () => {
    const api = createCheckbox()
    expect(api.keyboardHandlers[' ']).toBeUndefined()
  })

  it('Space handler calls preventDefault when disabled', () => {
    const api = createCheckbox({ disabled: true })
    let called = false
    const mockEvent = { preventDefault: () => { called = true } } as unknown as KeyboardEvent
    api.keyboardHandlers[' ']!(mockEvent)
    expect(called).toBe(true)
  })

  it('state reflects disabled correctly', () => {
    expect(createCheckbox({ disabled: true }).state.disabled).toBe(true)
    expect(createCheckbox({ disabled: false }).state.disabled).toBe(false)
  })

  it('indeterminate + disabled sets both attributes', () => {
    const api = createCheckbox({ checked: 'indeterminate', disabled: true })
    expect(api.ariaProps['aria-checked']).toBe('mixed')
    expect(api.ariaProps['aria-disabled']).toBe(true)
    expect(api.dataAttributes['data-state']).toBe('indeterminate')
    expect(api.dataAttributes['data-disabled']).toBe('')
  })
})

describe('icon paths', () => {
  it('checkIconPath is a valid SVG path string', () => {
    expect(typeof checkIconPath).toBe('string')
    expect(checkIconPath.length).toBeGreaterThan(0)
  })

  it('indeterminateIconPath is a valid SVG path string', () => {
    expect(typeof indeterminateIconPath).toBe('string')
    expect(indeterminateIconPath.length).toBeGreaterThan(0)
  })
})

describe('checkboxVariants', () => {
  it('returns base classes', () => {
    const classes = checkboxVariants()
    expect(classes).toContain('rounded-[var(--rfr-checkbox-radius,')
    expect(classes).toContain('border-[length:var(--rfr-checkbox-border-width,')
  })

  it('checked true returns the primary fill', () => {
    const classes = checkboxVariants({ checked: 'true' })
    expect(classes).toContain('bg-[var(--rfr-checkbox-bg-checked,hsl(var(--primary)))]')
  })

  it('checked false returns the background fill', () => {
    const classes = checkboxVariants({ checked: 'false' })
    expect(classes).toContain('bg-[var(--rfr-checkbox-bg,hsl(var(--background)))]')
  })

  it('indeterminate returns the primary fill', () => {
    const classes = checkboxVariants({ checked: 'indeterminate' })
    expect(classes).toContain('bg-[var(--rfr-checkbox-bg-checked,hsl(var(--primary)))]')
  })

  it('default size is 1rem', () => {
    const classes = checkboxVariants({ size: 'default' })
    expect(classes).toContain('size-[var(--rfr-checkbox-size,1rem)]')
  })

  it('sm size is 0.875rem', () => {
    const classes = checkboxVariants({ size: 'sm' })
    expect(classes).toContain('size-[var(--rfr-checkbox-size-sm,0.875rem)]')
  })

  it('lg size is 1.25rem', () => {
    const classes = checkboxVariants({ size: 'lg' })
    expect(classes).toContain('size-[var(--rfr-checkbox-size-lg,1.25rem)]')
  })

  it.each(['sm', 'default', 'lg'] as const)('is at least 44px each way to a finger, size %s', (size) => {
    const classes = checkboxVariants({ size }).split(' ')
    expect(classes).toEqual(
      expect.arrayContaining([
        '[@media(pointer:coarse)]:after:absolute',
        '[@media(pointer:coarse)]:after:min-h-[max(44px,2.75rem)]',
        '[@media(pointer:coarse)]:after:min-w-[max(44px,2.75rem)]',
        // Around the box, whatever place a caller gives it.
        '[:where(&)]:relative',
      ]),
    )
  })

  it.each(['true', 'false', 'indeterminate'] as const)('has the outline of an error while invalid, checked %s', (checked) => {
    const classes = checkboxVariants({ checked }).split(' ')
    expect(classes).toContain(
      'aria-[invalid=true]:border-[color:var(--rfr-checkbox-border-invalid,hsl(var(--destructive-text,var(--destructive))))]',
    )
    // The outline under the pointer would be the stronger rule.
    const hovered = classes.filter((name) => name.startsWith('hover:') && name.includes('border-hover'))
    expect(hovered.every((name) => name.includes(':not([aria-invalid=true])'))).toBe(true)
  })

  it('appends custom className', () => {
    const classes = checkboxVariants({ className: 'my-custom' })
    expect(classes).toContain('my-custom')
  })

  it('checked and unchecked states produce different classes', () => {
    const checked = checkboxVariants({ checked: 'true' })
    const unchecked = checkboxVariants({ checked: 'false' })
    expect(checked).not.toBe(unchecked)
  })

  it('checked true and indeterminate both contain the primary fill', () => {
    const checked = checkboxVariants({ checked: 'true' })
    const indeterminate = checkboxVariants({ checked: 'indeterminate' })
    expect(checked).toContain('bg-[var(--rfr-checkbox-bg-checked,hsl(var(--primary)))]')
    expect(indeterminate).toContain('bg-[var(--rfr-checkbox-bg-checked,hsl(var(--primary)))]')
  })
})
