import { describe, it, expect } from 'vitest'
import { createSwitch } from '../src/switch.js'
import { switchVariants, switchThumbVariants } from '../src/switch.styles.js'

describe('createSwitch', () => {
  it('returns interactive state by default', () => {
    const api = createSwitch()
    expect(api.isInteractive).toBe(true)
  })

  it('defaults to unchecked', () => {
    const api = createSwitch()
    expect(api.state.checked).toBe(false)
  })

  it('sets role to switch', () => {
    const api = createSwitch()
    expect(api.ariaProps.role).toBe('switch')
  })

  it('sets aria-checked to false by default', () => {
    const api = createSwitch()
    expect(api.ariaProps['aria-checked']).toBe(false)
  })

  it('sets aria-checked to true when checked', () => {
    const api = createSwitch({ checked: true })
    expect(api.ariaProps['aria-checked']).toBe(true)
  })

  it('sets data-state to unchecked by default', () => {
    const api = createSwitch()
    expect(api.dataAttributes['data-state']).toBe('unchecked')
  })

  it('sets data-state to checked when checked', () => {
    const api = createSwitch({ checked: true })
    expect(api.dataAttributes['data-state']).toBe('checked')
  })

  it('sets aria-disabled when disabled', () => {
    const api = createSwitch({ disabled: true })
    expect(api.ariaProps['aria-disabled']).toBe(true)
    expect(api.isInteractive).toBe(false)
  })

  it('sets data-disabled when disabled', () => {
    const api = createSwitch({ disabled: true })
    expect(api.dataAttributes['data-disabled']).toBe('')
  })

  it('does not set data-disabled when enabled', () => {
    const api = createSwitch()
    expect(api.dataAttributes['data-disabled']).toBeUndefined()
  })

  it('prevents Space keyboard when disabled', () => {
    const api = createSwitch({ disabled: true })
    expect(api.keyboardHandlers[' ']).toBeDefined()
  })

  it('does not block keyboard when enabled', () => {
    const api = createSwitch()
    expect(api.keyboardHandlers[' ']).toBeUndefined()
  })

  it('Space handler calls preventDefault when disabled', () => {
    const api = createSwitch({ disabled: true })
    let called = false
    const mockEvent = { preventDefault: () => { called = true } } as unknown as KeyboardEvent
    api.keyboardHandlers[' ']!(mockEvent)
    expect(called).toBe(true)
  })

  it('state reflects disabled correctly', () => {
    expect(createSwitch({ disabled: true }).state.disabled).toBe(true)
    expect(createSwitch({ disabled: false }).state.disabled).toBe(false)
  })

  it('checked + disabled sets both aria attributes', () => {
    const api = createSwitch({ checked: true, disabled: true })
    expect(api.ariaProps['aria-checked']).toBe(true)
    expect(api.ariaProps['aria-disabled']).toBe(true)
    expect(api.dataAttributes['data-state']).toBe('checked')
    expect(api.dataAttributes['data-disabled']).toBe('')
  })
})

describe('switchVariants', () => {
  it('returns base classes', () => {
    const classes = switchVariants()
    expect(classes).toContain('inline-flex')
    expect(classes).toContain('rounded-[var(--rfr-switch-radius,var(--radius-pill,9999px))]')
  })

  it('checked true returns bg-primary', () => {
    const classes = switchVariants({ checked: 'true' })
    expect(classes).toContain('bg-[var(--rfr-switch-bg-checked,hsl(var(--primary)))]')
  })

  it('checked false returns bg-input', () => {
    const classes = switchVariants({ checked: 'false' })
    expect(classes).toContain('bg-[var(--rfr-switch-bg,hsl(var(--muted-foreground)/0.8))]')
  })

  it('default size returns h-5 w-9', () => {
    const classes = switchVariants({ size: 'default' })
    expect(classes).toContain('h-[var(--rfr-switch-height,1.25rem)]')
    expect(classes).toContain('w-[var(--rfr-switch-width,2.25rem)]')
  })

  it('sm size returns h-4 w-7', () => {
    const classes = switchVariants({ size: 'sm' })
    expect(classes).toContain('h-[var(--rfr-switch-height-sm,1rem)]')
    expect(classes).toContain('w-[var(--rfr-switch-width-sm,1.75rem)]')
  })

  it('lg size returns h-6 w-11', () => {
    const classes = switchVariants({ size: 'lg' })
    expect(classes).toContain('h-[var(--rfr-switch-height-lg,1.5rem)]')
    expect(classes).toContain('w-[var(--rfr-switch-width-lg,2.75rem)]')
  })

  it.each(['sm', 'default', 'lg'] as const)('is at least 44px each way to a finger, size %s', (size) => {
    const classes = switchVariants({ size }).split(' ')
    const touch = classes.filter((name) => name.startsWith('[@media(pointer:coarse)]:after:'))
    expect(touch).toEqual(
      expect.arrayContaining([
        '[@media(pointer:coarse)]:after:absolute',
        '[@media(pointer:coarse)]:after:min-h-[max(44px,2.75rem)]',
        '[@media(pointer:coarse)]:after:min-w-[max(44px,2.75rem)]',
      ]),
    )
    // Around the switch, whatever place a caller gives it.
    expect(classes).toContain('[:where(&)]:relative')
  })

  it('appends custom className', () => {
    const classes = switchVariants({ className: 'my-class' })
    expect(classes).toContain('my-class')
  })
})

describe('switchThumbVariants', () => {
  it('returns base classes', () => {
    const classes = switchThumbVariants()
    expect(classes).toContain('rounded-[var(--rfr-switch-radius,var(--radius-pill,9999px))]')
    expect(classes).toContain('bg-[var(--rfr-switch-thumb-bg,hsl(var(--background)))]')
  })

  it('is a colour that is seen on the track while on', () => {
    const classes = switchThumbVariants({ checked: 'true' })
    expect(classes).toContain(
      'bg-[var(--rfr-switch-thumb-bg-checked,var(--rfr-switch-thumb-bg,hsl(var(--primary-foreground))))]',
    )
  })

  it('unchecked default has translate-x-0', () => {
    const classes = switchThumbVariants({ checked: 'false', size: 'default' })
    expect(classes).toContain('translate-x-0')
  })

  it('checked default moves the thumb to the other end', () => {
    const classes = switchThumbVariants({ checked: 'true', size: 'default' })
    expect(classes).toContain('translate-x-[calc((var(--rfr-switch-width,2.25rem)_-_var(--rfr-switch-height,1.25rem))_*_var(--switch-way))]')
  })

  it('checked sm moves the thumb to the other end', () => {
    const classes = switchThumbVariants({ checked: 'true', size: 'sm' })
    expect(classes).toContain('translate-x-[calc((var(--rfr-switch-width-sm,1.75rem)_-_var(--rfr-switch-height-sm,1rem))_*_var(--switch-way))]')
  })

  it('checked lg moves the thumb to the other end', () => {
    const classes = switchThumbVariants({ checked: 'true', size: 'lg' })
    expect(classes).toContain('translate-x-[calc((var(--rfr-switch-width-lg,2.75rem)_-_var(--rfr-switch-height-lg,1.5rem))_*_var(--switch-way))]')
  })

  it('default size has h-4 w-4', () => {
    const classes = switchThumbVariants({ size: 'default' })
    expect(classes).toContain('size-[calc(var(--rfr-switch-height,1.25rem)_-_2_*_var(--rfr-switch-gap,2px))]')
  })

  it('sm size has h-3 w-3', () => {
    const classes = switchThumbVariants({ size: 'sm' })
    expect(classes).toContain('size-[calc(var(--rfr-switch-height-sm,1rem)_-_2_*_var(--rfr-switch-gap,2px))]')
  })

  it('lg size has h-5 w-5', () => {
    const classes = switchThumbVariants({ size: 'lg' })
    expect(classes).toContain('size-[calc(var(--rfr-switch-height-lg,1.5rem)_-_2_*_var(--rfr-switch-gap,2px))]')
  })
})
