import { describe, it, expect } from 'vitest'
import { createSeparator } from '../src/separator.js'
import {
  separatorLabelClass,
  separatorLineClass,
  separatorSubtleLineClass,
  separatorTokens,
  separatorVariants,
} from '../src/separator.styles.js'

describe('createSeparator', () => {
  it('decorative (default) exposes role="none" and no aria-orientation', () => {
    const { ariaProps } = createSeparator()
    expect(ariaProps.role).toBe('none')
    expect(ariaProps['aria-orientation']).toBeUndefined()
  })

  it('non-decorative exposes role="separator" with aria-orientation', () => {
    const { ariaProps } = createSeparator({ decorative: false })
    expect(ariaProps.role).toBe('separator')
    expect(ariaProps['aria-orientation']).toBe('horizontal')
  })

  it('non-decorative vertical reports aria-orientation="vertical"', () => {
    const { ariaProps } = createSeparator({
      orientation: 'vertical',
      decorative: false,
    })
    expect(ariaProps['aria-orientation']).toBe('vertical')
  })

  it('sets a data-orientation attribute', () => {
    expect(createSeparator({ orientation: 'vertical' }).dataAttributes).toEqual({
      'data-orientation': 'vertical',
    })
  })
})

describe('separatorVariants', () => {
  it('horizontal produces a full-width hairline', () => {
    expect(separatorVariants({ orientation: 'horizontal' })).toContain('h-[var(--rfr-separator-size,max(1px,var(--border-width,1px)))]')
  })

  it('vertical produces a full-height hairline', () => {
    expect(separatorVariants({ orientation: 'vertical' })).toContain('w-[var(--rfr-separator-size,max(1px,var(--border-width,1px)))]')
  })

  it('labeled produces a flex layout', () => {
    expect(separatorVariants({ labeled: 'true' })).toContain('flex items-center')
  })

  it('labeled draws no line of its own, so none runs through the label', () => {
    for (const tone of ['default', 'subtle'] as const) {
      const labeled = separatorVariants({ labeled: 'true', tone })
      expect(labeled).not.toContain('bg-')
      expect(labeled).not.toContain('h-[')
    }
  })

  it('every custom property is read, with the declared fallback', () => {
    const all = [
      separatorVariants(),
      separatorVariants({ orientation: 'vertical', tone: 'subtle' }),
      separatorLineClass,
      separatorSubtleLineClass,
      separatorLabelClass,
    ].join(' ')
    for (const { variable, fallback } of Object.values(separatorTokens.tokens)) {
      expect(all).toContain(`var(${variable},${fallback})`)
    }
  })
})
