import { describe, it, expect } from 'vitest'
import {
  createButton,
  getButtonType,
  resolveButtonVariant,
  isSquareButtonSize,
  BUTTON_VARIANT_ALIASES,
  type ButtonSize,
} from '../src/button.js'
import {
  buttonLoadingClass,
  buttonSpinnerClass,
  buttonSpinnerIconClass,
  buttonStackPartVariants,
  buttonStackVariants,
  buttonTokens,
  buttonVariants,
} from '../src/button.styles.js'

const SQUARES: ButtonSize[] = ['icon', 'icon-sm', 'icon-xs']
const WITH_WORDS: ButtonSize[] = ['xs', 'sm', 'default', 'lg']

describe('createButton', () => {
  it('returns interactive state by default', () => {
    const api = createButton()
    expect(api.isInteractive).toBe(true)
  })

  it('sets aria-disabled when disabled', () => {
    const api = createButton({ disabled: true })
    expect(api.ariaProps['aria-disabled']).toBe(true)
    expect(api.isInteractive).toBe(false)
  })

  it('sets aria-disabled and data-loading when loading', () => {
    const api = createButton({ loading: true })
    expect(api.ariaProps['aria-disabled']).toBe(true)
    expect(api.ariaProps['aria-busy']).toBe(true)
    expect(api.dataAttributes['data-loading']).toBe('')
    expect(api.isInteractive).toBe(false)
  })

  it('looks the same while it loads as while it is disabled', () => {
    const faded = 'opacity-[var(--rfr-button-disabled-opacity,var(--disabled-opacity,0.5))]'
    expect(buttonVariants().split(' ')).toEqual(expect.arrayContaining([`disabled:${faded}`, `data-[loading]:${faded}`]))
  })

  it('is named by its loading words only while it loads', () => {
    const name = (loading: boolean) => createButton({ loading, loadingLabel: 'Saving…' }).ariaProps['aria-label']
    expect(name(true)).toBe('Saving…')
    expect(name(false)).toBeUndefined()
  })

  it('has no words beside the spinner in a square', () => {
    const words = (size: ButtonSize) => createButton({ size, loadingLabel: 'Saving…' }).loadingWords
    expect(SQUARES.map(words)).toEqual([undefined, undefined, undefined])
    expect(WITH_WORDS.map(words)).toEqual(['Saving…', 'Saving…', 'Saving…', 'Saving…'])
    expect(createButton().loadingWords).toBeUndefined()
    expect(createButton({ loadingLabel: '' }).loadingWords).toBeUndefined()
  })

  it('knows which sizes are square', () => {
    expect(SQUARES.every(isSquareButtonSize)).toBe(true)
    expect([undefined, ...WITH_WORDS].some(isSquareButtonSize)).toBe(false)
  })

  it('prevents keyboard interaction when disabled', () => {
    const api = createButton({ disabled: true })
    expect(api.keyboardHandlers['Enter']).toBeDefined()
    expect(api.keyboardHandlers[' ']).toBeDefined()
  })

  it('allows keyboard interaction when enabled', () => {
    const api = createButton()
    expect(api.keyboardHandlers['Enter']).toBeUndefined()
  })
})

describe('getButtonType', () => {
  it('defaults to button', () => {
    expect(getButtonType({})).toBe('button')
  })

  it('respects explicit type', () => {
    expect(getButtonType({ type: 'submit' })).toBe('submit')
  })
})

describe('buttonVariants', () => {
  it('returns default variant classes', () => {
    const classes = buttonVariants()
    expect(classes).toContain('bg-[var(--rfr-button-bg,hsl(var(--primary)))]')
    expect(classes).toContain('[:where(&)]:h-[var(--rfr-button-height,var(--input-height,2.5rem))]')
  })

  it('returns destructive variant', () => {
    const classes = buttonVariants({ variant: 'destructive' })
    expect(classes).toContain('bg-[var(--rfr-button-destructive-bg,hsl(var(--destructive)))]')
  })

  it('returns size classes', () => {
    expect(buttonVariants({ size: 'sm' })).toContain('[:where(&)]:h-[var(--rfr-button-height-sm,max(1.5rem,calc(var(--input-height,2.5rem)-0.5rem)))]')
    expect(buttonVariants({ size: 'lg' })).toContain('[:where(&)]:h-[var(--rfr-button-height-lg,calc(var(--input-height,2.5rem)+0.25rem))]')
    expect(buttonVariants({ size: 'xs' })).toContain('[:where(&)]:h-[var(--rfr-button-height-xs,max(1.5rem,calc(var(--input-height,2.5rem)-0.75rem)))]')
    expect(buttonVariants({ size: 'icon' })).toContain('[:where(&)]:w-[var(--rfr-button-height,var(--input-height,2.5rem))]')
  })

  it('hides its words, icons and underline while it loads, but not the spinner over them', () => {
    expect(buttonLoadingClass.split(' ')).toEqual([
      '[-webkit-text-fill-color:transparent]',
      '[text-decoration-color:transparent]',
      '[&>:not([data-button-spinner])]:opacity-0',
    ])
    expect(buttonSpinnerClass).toContain('absolute inset-0')
  })

  it('gives the spinner, and an icon without a width, one size', () => {
    const size = 'size-[var(--rfr-button-icon-size,1rem)]'
    expect(buttonVariants().split(' ')).toContain(`[:where(&>svg:not([width]))]:${size}`)
    expect(buttonStackPartVariants().split(' ')).toContain(`[:where(&>svg:not([width]))]:${size}`)
    expect(buttonSpinnerIconClass.split(' ')).toEqual(expect.arrayContaining([size, 'motion-reduce:animate-none']))
  })

  it('puts the content and the loading words in one place, and makes no box at rest', () => {
    expect(buttonStackVariants()).toBe('contents')
    expect(buttonStackPartVariants().split(' ')).toContain('contents')
    expect(buttonStackVariants({ loading: 'true' })).toContain('grid')
    const content = buttonStackPartVariants({ loading: 'true' }).split(' ')
    const words = buttonStackPartVariants({ part: 'words', loading: 'true' }).split(' ')
    for (const part of [content, words]) expect(part).toEqual(expect.arrayContaining(['col-start-1', 'row-start-1']))
    expect(content).toContain('invisible')
    expect(words).not.toContain('invisible')
  })

  it('writes the text of a large one as large as in a large input', () => {
    const size = 'var(--font-size-base,1rem)'
    expect(buttonTokens.tokens['font-size-lg'].fallback).toBe(size)
    expect(buttonVariants({ size: 'lg' })).toContain(`text-[length:var(--rfr-button-font-size-lg,${size})]`)
  })

  it('appends custom className', () => {
    const classes = buttonVariants({ className: 'my-custom' })
    expect(classes).toContain('my-custom')
  })
})

// Issue #201 — variant='primary' is a muscle-memory alias for 'default'.
// Both the alias map and the variant table must keep them in lockstep.
describe('resolveButtonVariant + primary alias (issue #201)', () => {
  it('maps "primary" to "default"', () => {
    expect(resolveButtonVariant('primary')).toBe('default')
  })

  it('passes through every canonical variant unchanged', () => {
    for (const v of ['default', 'destructive', 'outline', 'secondary', 'ghost', 'link'] as const) {
      expect(resolveButtonVariant(v)).toBe(v)
    }
  })

  it('returns undefined for undefined (so cva defaultVariants still kicks in)', () => {
    expect(resolveButtonVariant(undefined)).toBeUndefined()
  })

  it('exposes "primary" in the alias table', () => {
    expect(BUTTON_VARIANT_ALIASES.primary).toBe('default')
  })

  it('buttonVariants(primary) matches buttonVariants(default) byte-for-byte', () => {
    const primary = buttonVariants({ variant: 'primary' })
    const def = buttonVariants({ variant: 'default' })
    expect(primary).toBe(def)
  })
})

describe('createButton - variant/size class coverage', () => {
  // `primary` is intentionally an alias of `default` so it's excluded from the
  // uniqueness check; canonical variants must all be distinct.
  const canonicalVariants = ['default', 'destructive', 'outline', 'secondary', 'ghost', 'link'] as const
  const allVariants = [...canonicalVariants, 'primary'] as const

  it.each(allVariants)('variant "%s" produces non-empty classes', (variant) => {
    const classes = buttonVariants({ variant })
    expect(typeof classes).toBe('string')
    expect(classes.length).toBeGreaterThan(0)
  })

  it('all 6 canonical variants produce different class strings', () => {
    const classSet = new Set(canonicalVariants.map((v) => buttonVariants({ variant: v })))
    expect(classSet.size).toBe(6)
  })

  const allSizes = ['xs', 'sm', 'default', 'lg', 'icon'] as const

  it.each(allSizes)('size "%s" produces unique classes', (size) => {
    const classes = buttonVariants({ size })
    expect(typeof classes).toBe('string')
    expect(classes.length).toBeGreaterThan(0)
  })

  it('all 5 sizes produce different class strings', () => {
    const classSet = new Set(allSizes.map((s) => buttonVariants({ size: s })))
    expect(classSet.size).toBe(5)
  })
})

describe('createButton - compound variant + size combinations', () => {
  it('destructive + lg combines both variant and size classes', () => {
    const classes = buttonVariants({ variant: 'destructive', size: 'lg' })
    expect(classes).toContain('bg-[var(--rfr-button-destructive-bg,hsl(var(--destructive)))]')
    expect(classes).toContain('[:where(&)]:h-[var(--rfr-button-height-lg,calc(var(--input-height,2.5rem)+0.25rem))]')
  })

  it('outline + sm combines both variant and size classes', () => {
    const classes = buttonVariants({ variant: 'outline', size: 'sm' })
    expect(classes).toContain('border')
    expect(classes).toContain('[:where(&)]:h-[var(--rfr-button-height-sm,max(1.5rem,calc(var(--input-height,2.5rem)-0.5rem)))]')
  })

  it('ghost + xs combines both variant and size classes', () => {
    const classes = buttonVariants({ variant: 'ghost', size: 'xs' })
    expect(classes).toContain('hover:bg-[var(--rfr-button-ghost-bg-hover,hsl(var(--accent)))]')
    expect(classes).toContain('[:where(&)]:h-[var(--rfr-button-height-xs,max(1.5rem,calc(var(--input-height,2.5rem)-0.75rem)))]')
  })

  it('link + icon combines both variant and size classes', () => {
    const classes = buttonVariants({ variant: 'link', size: 'icon' })
    expect(classes).toContain('underline-offset-4')
    expect(classes).toContain('[:where(&)]:w-[var(--rfr-button-height,var(--input-height,2.5rem))]')
  })

  it('secondary + default combines both variant and size classes', () => {
    const classes = buttonVariants({ variant: 'secondary', size: 'default' })
    expect(classes).toContain('bg-[var(--rfr-button-secondary-bg,hsl(var(--secondary)))]')
    expect(classes).toContain('[:where(&)]:h-[var(--rfr-button-height,var(--input-height,2.5rem))]')
  })
})

describe('createButton - loading + disabled together', () => {
  it('both loading and disabled sets aria-disabled', () => {
    const api = createButton({ loading: true, disabled: true })
    expect(api.ariaProps['aria-disabled']).toBe(true)
    expect(api.isInteractive).toBe(false)
  })

  it('both loading and disabled sets both data attributes', () => {
    const api = createButton({ loading: true, disabled: true })
    expect(api.dataAttributes['data-loading']).toBe('')
    expect(api.dataAttributes['data-disabled']).toBe('')
  })

  it('both loading and disabled produces keyboard handlers', () => {
    const api = createButton({ loading: true, disabled: true })
    expect(api.keyboardHandlers['Enter']).toBeDefined()
    expect(api.keyboardHandlers[' ']).toBeDefined()
  })
})

describe('createButton - asChild prop handling', () => {
  it('asChild does not affect the API output', () => {
    const withAsChild = createButton({ asChild: true })
    const without = createButton({ asChild: false })
    expect(withAsChild.isInteractive).toBe(without.isInteractive)
    expect(withAsChild.ariaProps).toEqual(without.ariaProps)
  })
})

describe('getButtonType - all types', () => {
  it('returns "button" by default', () => {
    expect(getButtonType({})).toBe('button')
  })

  it('returns "submit" when type is submit', () => {
    expect(getButtonType({ type: 'submit' })).toBe('submit')
  })

  it('returns "reset" when type is reset', () => {
    expect(getButtonType({ type: 'reset' })).toBe('reset')
  })

  it('returns "button" when type is explicitly button', () => {
    expect(getButtonType({ type: 'button' })).toBe('button')
  })
})

describe('createButton - dataAttributes are empty when no special state', () => {
  it('returns empty dataAttributes for default state', () => {
    const api = createButton()
    expect(api.dataAttributes).toEqual({})
  })

  it('returns empty dataAttributes when only variant/size are set', () => {
    const api = createButton({ variant: 'destructive', size: 'lg' })
    expect(api.dataAttributes).toEqual({})
  })
})

describe('createButton - keyboardHandlers preventDefault', () => {
  it('Enter handler calls preventDefault when disabled', () => {
    const api = createButton({ disabled: true })
    const event = { preventDefault: () => {} } as KeyboardEvent
    const spy = import.meta.jest?.spyOn?.(event, 'preventDefault') ?? (() => {
      let called = false
      const original = event.preventDefault
      event.preventDefault = () => { called = true; original.call(event) }
      return { called: () => called }
    })()
    // Use a simple mock approach
    let enterCalled = false
    const mockEvent = { preventDefault: () => { enterCalled = true } } as unknown as KeyboardEvent
    api.keyboardHandlers['Enter']!(mockEvent)
    expect(enterCalled).toBe(true)
  })

  it('Space handler calls preventDefault when disabled', () => {
    const api = createButton({ disabled: true })
    let spaceCalled = false
    const mockEvent = { preventDefault: () => { spaceCalled = true } } as unknown as KeyboardEvent
    api.keyboardHandlers[' ']!(mockEvent)
    expect(spaceCalled).toBe(true)
  })

  it('Enter handler calls preventDefault when loading', () => {
    const api = createButton({ loading: true })
    let called = false
    const mockEvent = { preventDefault: () => { called = true } } as unknown as KeyboardEvent
    api.keyboardHandlers['Enter']!(mockEvent)
    expect(called).toBe(true)
  })

  it('Space handler calls preventDefault when loading', () => {
    const api = createButton({ loading: true })
    let called = false
    const mockEvent = { preventDefault: () => { called = true } } as unknown as KeyboardEvent
    api.keyboardHandlers[' ']!(mockEvent)
    expect(called).toBe(true)
  })
})

describe('buttonVariants sizes own their text size and radius', () => {
  const tokens = (s: string) => s.split(/\s+/)
  it('sm/xs are not overridden by a base text-sm', () => {
    for (const size of ['xs', 'sm', 'icon-sm', 'icon-xs'] as const) {
      const cls = tokens(buttonVariants({ size }))
      expect(cls.filter((c) => c.includes('text-[length:'))).toEqual([
        `[:where(&)]:text-[length:var(--rfr-button-font-size-${size.replace('icon-', '')},var(--font-size-xs,0.75rem))]`,
      ])
      expect(cls).not.toContain('text-sm')
    }
  })
  it('default keeps text-sm and has icon sizes', () => {
    expect(tokens(buttonVariants())).toContain('[:where(&)]:text-[length:var(--rfr-button-font-size,var(--font-size-sm,0.875rem))]')
    expect(tokens(buttonVariants({ size: 'icon-xs' }))).toContain('[:where(&)]:w-[var(--rfr-button-height-xs,max(1.5rem,calc(var(--input-height,2.5rem)-0.75rem)))]')
  })
})

describe('buttonVariants - how a button answers', () => {
  const variants = ['default', 'primary', 'destructive', 'outline', 'secondary', 'soft', 'tertiary', 'ghost', 'link'] as const

  it('answers the pointer only while it takes a press', () => {
    for (const variant of variants) {
      expect(buttonVariants({ variant })).toContain('hover:')
      expect(buttonVariants({ variant, pressable: 'false' })).not.toContain('hover:')
    }
  })

  it('shows the not-allowed cursor while it is turned off', () => {
    const off = buttonVariants({ pressable: 'false' })
    expect(off).toContain('disabled:cursor-not-allowed')
    expect(off).not.toContain('disabled:pointer-events-none')
  })

  it('grows with a label that needs more lines', () => {
    for (const size of ['xs', 'sm', 'default', 'lg'] as const) {
      expect(buttonVariants({ size })).toContain('[:where(&)]:min-h-fit')
    }
    expect(buttonVariants()).not.toContain('whitespace-nowrap')
  })
})
