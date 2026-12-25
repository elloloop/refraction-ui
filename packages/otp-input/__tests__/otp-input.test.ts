import { describe, it, expect } from 'vitest'
import { touchTextClass } from '@refraction-ui/shared'
import { createOtpInput, getTypedCharacter } from '../src/otp-input.js'
import { otpInputContainerVariants, otpInputSlotVariants } from '../src/otp-input.styles.js'

describe('createOtpInput', () => {
  it('defaults to length 6', () => {
    const api = createOtpInput()
    expect(api.state.length).toBe(6)
    expect(api.state.values).toHaveLength(6)
  })

  it('respects custom length', () => {
    const api = createOtpInput({ length: 4 })
    expect(api.state.length).toBe(4)
    expect(api.state.values).toHaveLength(4)
  })

  it('initializes values from value string', () => {
    const api = createOtpInput({ length: 4, value: '1234' })
    expect(api.state.values).toEqual(['1', '2', '3', '4'])
  })

  it('pads values with empty strings when value is short', () => {
    const api = createOtpInput({ length: 4, value: '12' })
    expect(api.state.values).toEqual(['1', '2', '', ''])
  })

  it('truncates values when value is longer than length', () => {
    const api = createOtpInput({ length: 2, value: '1234' })
    expect(api.state.values).toEqual(['1', '2'])
  })

  it('defaults to interactive', () => {
    const api = createOtpInput()
    expect(api.isInteractive).toBe(true)
  })

  it('disabled blocks interaction', () => {
    const api = createOtpInput({ disabled: true })
    expect(api.isInteractive).toBe(false)
    expect(api.state.disabled).toBe(true)
  })

  it('rootAriaProps has role group', () => {
    const api = createOtpInput()
    expect(api.rootAriaProps.role).toBe('group')
  })

  it('rootAriaProps has aria-label', () => {
    const api = createOtpInput()
    expect(api.rootAriaProps['aria-label']).toBe('One-time password input')
  })

  it('focusedIndex is 0 when autoFocus', () => {
    const api = createOtpInput({ autoFocus: true })
    expect(api.state.focusedIndex).toBe(0)
  })

  it('focusedIndex is -1 when not autoFocus', () => {
    const api = createOtpInput()
    expect(api.state.focusedIndex).toBe(-1)
  })
})

describe('createOtpInput - setValue', () => {
  it('sets value at index and returns new array', () => {
    const api = createOtpInput({ length: 4 })
    const result = api.setValue(0, '5')
    expect(result[0]).toBe('5')
    expect(result).toHaveLength(4)
  })

  it('filters non-numeric characters in number mode', () => {
    const api = createOtpInput({ length: 4, type: 'number' })
    const result = api.setValue(0, 'a')
    expect(result[0]).toBe('')
  })

  it('allows any characters in text mode', () => {
    const api = createOtpInput({ length: 4, type: 'text' })
    const result = api.setValue(0, 'a')
    expect(result[0]).toBe('a')
  })

  it('takes only first character', () => {
    const api = createOtpInput({ length: 4, type: 'text' })
    const result = api.setValue(0, 'abc')
    expect(result[0]).toBe('a')
  })

  it('handles out-of-bounds index gracefully', () => {
    const api = createOtpInput({ length: 4 })
    const result = api.setValue(-1, '5')
    expect(result).toEqual(['', '', '', ''])
  })

  it('handles index beyond length', () => {
    const api = createOtpInput({ length: 4 })
    const result = api.setValue(10, '5')
    expect(result).toEqual(['', '', '', ''])
  })

  it('clears a value with empty string', () => {
    const api = createOtpInput({ length: 4, value: '1234' })
    const result = api.setValue(1, '')
    expect(result[1]).toBe('')
  })
})

describe('createOtpInput - getValue', () => {
  it('returns joined values', () => {
    const api = createOtpInput({ length: 4, value: '1234' })
    expect(api.getValue()).toBe('1234')
  })

  it('returns empty for empty inputs', () => {
    const api = createOtpInput({ length: 4 })
    expect(api.getValue()).toBe('')
  })

  it('reflects setValue changes', () => {
    const api = createOtpInput({ length: 4 })
    api.setValue(0, '1')
    api.setValue(1, '2')
    expect(api.getValue()).toBe('12')
  })
})

describe('createOtpInput - moveFocus', () => {
  it('moves focus right', () => {
    const api = createOtpInput({ autoFocus: true, length: 4 })
    expect(api.moveFocus('right')).toBe(1)
  })

  it('moves focus left', () => {
    const api = createOtpInput({ autoFocus: true, length: 4 })
    api.moveFocus('right')
    expect(api.moveFocus('left')).toBe(0)
  })

  it('clamps at 0 when moving left from 0', () => {
    const api = createOtpInput({ autoFocus: true, length: 4 })
    expect(api.moveFocus('left')).toBe(0)
  })

  it('clamps at length-1 when moving right at end', () => {
    const api = createOtpInput({ autoFocus: true, length: 4 })
    api.moveFocus('right')
    api.moveFocus('right')
    api.moveFocus('right')
    expect(api.moveFocus('right')).toBe(3)
  })
})

describe('createOtpInput - getSlotProps', () => {
  it('returns aria-label with position', () => {
    const api = createOtpInput({ length: 4 })
    const props = api.getSlotProps(0)
    expect(props.ariaProps['aria-label']).toBe('Digit 1 of 4')
  })

  it('returns data-slot otp-slot', () => {
    const api = createOtpInput()
    expect(api.getSlotProps(0).dataAttributes['data-slot']).toBe('otp-slot')
  })

  it('sets inputMode numeric for number type', () => {
    const api = createOtpInput({ type: 'number' })
    expect(api.getSlotProps(0).inputProps.inputMode).toBe('numeric')
  })

  it('sets inputMode text for text type', () => {
    const api = createOtpInput({ type: 'text' })
    expect(api.getSlotProps(0).inputProps.inputMode).toBe('text')
    expect(api.getSlotProps(0).ariaProps['aria-label']).toBe('Character 1 of 6')
  })

  it('sets pattern for number type', () => {
    const api = createOtpInput({ type: 'number' })
    expect(api.getSlotProps(0).inputProps.pattern).toBe('[0-9]*')
  })

  it('no pattern for text type', () => {
    const api = createOtpInput({ type: 'text' })
    expect(api.getSlotProps(0).inputProps.pattern).toBeUndefined()
  })

  it('first slot has autocomplete one-time-code', () => {
    const api = createOtpInput()
    expect(api.getSlotProps(0).inputProps.autoComplete).toBe('one-time-code')
  })

  it('other slots have autocomplete off', () => {
    const api = createOtpInput()
    expect(api.getSlotProps(1).inputProps.autoComplete).toBe('off')
  })

  it('disabled prop propagates to inputProps', () => {
    const api = createOtpInput({ disabled: true })
    expect(api.getSlotProps(0).inputProps.disabled).toBe(true)
  })

  it('maxLength is always 1', () => {
    const api = createOtpInput()
    expect(api.getSlotProps(0).inputProps.maxLength).toBe(1)
  })
})

describe('createOtpInput - parsePaste', () => {
  it('parses numeric paste in number mode', () => {
    const api = createOtpInput({ length: 4, type: 'number' })
    expect(api.parsePaste('1234')).toEqual(['1', '2', '3', '4'])
  })

  it('filters non-numeric in number mode', () => {
    const api = createOtpInput({ length: 4, type: 'number' })
    expect(api.parsePaste('12ab')).toEqual(['1', '2', '', ''])
  })

  it('allows any chars in text mode', () => {
    const api = createOtpInput({ length: 4, type: 'text' })
    expect(api.parsePaste('abcd')).toEqual(['a', 'b', 'c', 'd'])
  })

  it('pads short paste with empty strings', () => {
    const api = createOtpInput({ length: 4, type: 'number' })
    expect(api.parsePaste('12')).toEqual(['1', '2', '', ''])
  })

  it('truncates long paste to length', () => {
    const api = createOtpInput({ length: 4, type: 'number' })
    expect(api.parsePaste('123456')).toEqual(['1', '2', '3', '4'])
  })
})

describe('a code that arrives at once', () => {
  it('leaves out the spaces of a code sent in groups', () => {
    expect(createOtpInput({ length: 6 }).parsePaste('604 318')).toEqual(['6', '0', '4', '3', '1', '8'])
    expect(createOtpInput({ length: 6, type: 'text' }).parsePaste(' K7Q 4XP\n')).toEqual(['K', '7', 'Q', '4', 'X', 'P'])
  })

  it('is told from a character typed beside the one that is there', () => {
    expect(getTypedCharacter('', '1')).toBe('')
    expect(getTypedCharacter('9', '1')).toBe('9')
    expect(getTypedCharacter('19', '1')).toBe('9')
    expect(getTypedCharacter('91', '1')).toBe('9')
    expect(getTypedCharacter('11', '1')).toBe('1')
    expect(getTypedCharacter('604318', '')).toBeUndefined()
    expect(getTypedCharacter('604318', '6')).toBeUndefined()
    expect(getTypedCharacter('60', '')).toBeUndefined()
    expect(getTypedCharacter('60', '9')).toBeUndefined()
  })
})

describe('createOtpInput - getKeyboardHandlers', () => {
  it('returns handlers when enabled', () => {
    const api = createOtpInput()
    const handlers = api.getKeyboardHandlers(0)
    expect(handlers['Backspace']).toBeDefined()
    expect(handlers['ArrowLeft']).toBeDefined()
    expect(handlers['ArrowRight']).toBeDefined()
  })

  it('returns blocking handlers when disabled', () => {
    const api = createOtpInput({ disabled: true })
    const handlers = api.getKeyboardHandlers(0)
    let called = false
    handlers['Backspace']!({ preventDefault: () => { called = true } } as unknown as KeyboardEvent)
    expect(called).toBe(true)
  })
})

describe('otpInputContainerVariants', () => {
  it('returns base container classes', () => {
    const classes = otpInputContainerVariants()
    expect(classes).toContain('flex')
    expect(classes).toContain('items-center')
    expect(classes).toContain('gap-[var(--rfr-otp-input-gap,0.5rem)]')
  })

  it('sm size has a smaller gap', () => {
    expect(otpInputContainerVariants({ size: 'sm' })).toContain('gap-[var(--rfr-otp-input-gap-sm,0.375rem)]')
  })

  it('lg size has a larger gap', () => {
    expect(otpInputContainerVariants({ size: 'lg' })).toContain('gap-[var(--rfr-otp-input-gap-lg,0.75rem)]')
  })
})

describe('otpInputSlotVariants', () => {
  it('returns base slot classes', () => {
    const classes = otpInputSlotVariants()
    expect(classes).toContain('rounded-[var(--rfr-otp-input-radius,')
    expect(classes).toContain('border-solid')
    expect(classes).toContain('text-center')
  })

  it('default size is as high as a field, and as wide', () => {
    const classes = otpInputSlotVariants({ size: 'default' })
    expect(classes).toContain('h-[var(--rfr-otp-input-height,')
    expect(classes).toContain('w-[var(--rfr-otp-input-width,var(--rfr-otp-input-height,')
  })

  it('sm size is as high as a small field, and as wide', () => {
    const classes = otpInputSlotVariants({ size: 'sm' })
    expect(classes).toContain('h-[var(--rfr-otp-input-height-sm,')
    expect(classes).toContain('w-[var(--rfr-otp-input-width-sm,var(--rfr-otp-input-height-sm,')
  })

  it('lg size is as high as a large field, and as wide', () => {
    const classes = otpInputSlotVariants({ size: 'lg' })
    expect(classes).toContain('h-[var(--rfr-otp-input-height-lg,')
    expect(classes).toContain('w-[var(--rfr-otp-input-width-lg,var(--rfr-otp-input-height-lg,')
  })

  it('focused true has ring classes', () => {
    const classes = otpInputSlotVariants({ focused: 'true' })
    expect(classes).toContain(' [outline:2px_solid_var(--rfr-otp-input-ring,hsl(var(--ring)))]')
    expect(classes).toContain('[outline-offset:-1px]')
  })

  it('filled true has a firmer outline', () => {
    const classes = otpInputSlotVariants({ filled: 'true' })
    expect(classes).toContain('border-[color:var(--rfr-otp-input-border-filled,')
  })
  it('invalid colours the outline and the ring, filled or not', () => {
    for (const filled of ['true', 'false'] as const) {
      const classes = otpInputSlotVariants({ invalid: 'true', focused: 'true', filled })
      expect(classes).toContain('border-[color:var(--rfr-otp-input-border-invalid,')
      expect(classes).toContain(' [outline:2px_solid_var(--rfr-otp-input-border-invalid,')
      expect(classes).not.toContain('var(--rfr-otp-input-ring,')
      expect(classes).not.toContain('enabled:hover:')
    }
  })
})

describe('otpInputSlotVariants on a touch screen', () => {
  it('has the least text size there in every size, and says its own, so that a larger one stays', () => {
    for (const size of ['sm', 'default', 'lg'] as const) expect(otpInputSlotVariants({ size }).split(' ')).toContain(touchTextClass)
    expect(otpInputSlotVariants({ size: 'lg' }).split(' ')).toContain(
      '[--typed-text-size:var(--rfr-otp-input-font-size-lg,var(--font-size-lg,1.125rem))]',
    )
  })
})
