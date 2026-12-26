import { describe, it, expect, vi } from 'vitest'
import { createRadioGroup } from '../src/radio.js'
import { radioAloneClass, radioGroupVariants, radioCircleVariants, radioItemVariants } from '../src/radio.styles.js'

describe('createRadioGroup', () => {
  it('starts with no selection by default', () => {
    const api = createRadioGroup()
    expect(api.state.selectedValue).toBeUndefined()
  })

  it('starts with defaultValue', () => {
    const api = createRadioGroup({ defaultValue: 'a' })
    expect(api.state.selectedValue).toBe('a')
  })

  it('respects controlled value', () => {
    const api = createRadioGroup({ value: 'b' })
    expect(api.state.selectedValue).toBe('b')
  })

  it('select() calls onValueChange', () => {
    const fn = vi.fn()
    const api = createRadioGroup({ onValueChange: fn })
    api.select('x')
    expect(fn).toHaveBeenCalledWith('x')
  })

  it('disabled group prevents selection', () => {
    const fn = vi.fn()
    const api = createRadioGroup({ disabled: true, onValueChange: fn })
    api.select('x')
    expect(fn).not.toHaveBeenCalled()
  })

  it('groupProps has role=radiogroup', () => {
    const api = createRadioGroup()
    expect(api.groupProps.role).toBe('radiogroup')
  })

  it('groupProps has aria-orientation', () => {
    const api = createRadioGroup({ orientation: 'horizontal' })
    expect(api.groupProps['aria-orientation']).toBe('horizontal')
  })

  it('getItemProps marks selected item', () => {
    const api = createRadioGroup({ defaultValue: 'a' })
    expect(api.getItemProps('a')['aria-checked']).toBe(true)
    expect(api.getItemProps('b')['aria-checked']).toBe(false)
  })

  it('getItemProps sets tabIndex 0 on selected, -1 on others', () => {
    const api = createRadioGroup({ defaultValue: 'a' })
    expect(api.getItemProps('a').tabIndex).toBe(0)
    expect(api.getItemProps('b').tabIndex).toBe(-1)
  })

  it('getItemProps includes data-state', () => {
    const api = createRadioGroup({ defaultValue: 'a' })
    expect(api.getItemProps('a')['data-state']).toBe('checked')
    expect(api.getItemProps('b')['data-state']).toBe('unchecked')
  })

  it('getItemProps marks disabled items', () => {
    const api = createRadioGroup()
    expect(api.getItemProps('a', true)['aria-disabled']).toBe(true)
    expect(api.getItemProps('a', true)['data-disabled']).toBe('')
  })

  it('getItemProps includes name when provided', () => {
    const api = createRadioGroup({ name: 'color' })
    expect(api.getItemProps('red').name).toBe('color')
  })
})

describe('radioGroupVariants', () => {
  it('vertical is flex-col', () => {
    expect(radioGroupVariants({ orientation: 'vertical' })).toContain('flex-col')
  })
  it('horizontal is flex-row', () => {
    expect(radioGroupVariants({ orientation: 'horizontal' })).toContain('flex-row')
  })
})

describe('radioCircleVariants', () => {
  it('checked has bg-primary', () => {
    expect(radioCircleVariants({ checked: 'true' })).toContain('bg-[var(--rfr-radio-bg-checked,hsl(var(--primary)))]')
  })
  it('unchecked has border-input', () => {
    expect(radioCircleVariants({ checked: 'false' })).toContain('border-[color:var(--rfr-radio-border,hsl(var(--muted-foreground)/0.8))]')
  })
})

describe('an invalid group', () => {
  it.each(['true', 'false'] as const)('outlines a circle with checked %s', (checked) => {
    expect(radioCircleVariants({ checked })).toContain(
      '[[role=radiogroup][aria-invalid=true]_&]:border-[color:var(--rfr-radio-border-invalid,hsl(var(--destructive-text,var(--destructive))))]',
    )
  })
})

describe('under a finger', () => {
  const touch = (classes: string) =>
    classes
      .split(' ')
      .filter((name) => name.startsWith('[@media(pointer:coarse)]:'))
      .map((name) => name.slice('[@media(pointer:coarse)]:'.length))

  it('an option reaches halfway to the next, and 44px at the ends', () => {
    const classes = touch(radioItemVariants())
    expect(classes).toContain('before:h-[calc(var(--rfr-radio-group-gap,0.75rem)/2)]')
    expect(classes).toContain('after:h-[calc(var(--rfr-radio-group-gap,0.75rem)/2)]')
    // A line of text is 20px.
    expect(classes).toContain('first-of-type:before:h-[0.75rem]')
    expect(classes).toContain('last-of-type:after:h-[0.75rem]')
  })

  it('an option leaves its own row to the text, which may hold a link', () => {
    expect(touch(radioItemVariants())).toEqual(expect.arrayContaining(['before:bottom-full', 'after:top-full']))
  })

  it('a circle without text is 44px', () => {
    expect(touch(radioAloneClass)).toEqual(
      expect.arrayContaining(['after:absolute', 'after:min-h-[max(44px,2.75rem)]', 'after:min-w-[max(44px,2.75rem)]']),
    )
  })
})

describe('radioItemVariants', () => {
  it('gives a disabled option the one cursor that says so', () => {
    const classes = radioItemVariants({ disabled: 'true' }).split(' ')
    expect(classes).toContain('cursor-not-allowed')
    expect(classes).not.toContain('cursor-pointer')
  })
})
