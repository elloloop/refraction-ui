import { describe, it, expect } from 'vitest'
import { touchTextClass } from '@refraction-ui/shared'
import { nativeSelectIconClass, nativeSelectVariants } from '../src/index.js'

const tokens = (s: string) => s.split(/\s+/)
const DEFAULT_HEIGHT = 'h-[var(--rfr-native-select-height,var(--input-height,2.5rem))]'
const DEFAULT_TEXT = 'text-[length:var(--rfr-native-select-font-size,var(--font-size-sm,0.875rem))]'

describe('nativeSelectVariants', () => {
  it('defaults to the default size', () => {
    expect(tokens(nativeSelectVariants())).toEqual(
      expect.arrayContaining([DEFAULT_HEIGHT, DEFAULT_TEXT, 'appearance-none']),
    )
  })

  it('size variants are not contradicted by the base', () => {
    const sm = tokens(nativeSelectVariants({ size: 'sm' }))
    expect(sm).toEqual(
      expect.arrayContaining([
        'h-[var(--rfr-native-select-height-sm,calc(var(--input-height,2.5rem)-0.5rem))]',
        'text-[length:var(--rfr-native-select-font-size-sm,var(--font-size-xs,0.75rem))]',
      ]),
    )
    expect(sm).not.toContain(DEFAULT_HEIGHT)
    expect(sm).not.toContain(DEFAULT_TEXT)
  })

  it('keeps the outline of an error under the pointer', () => {
    const hovered = tokens(nativeSelectVariants()).filter((name) => name.includes('border-hover'))
    expect(hovered).toHaveLength(1)
    // It would be the stronger rule otherwise.
    expect(hovered[0]).toContain(':not([aria-invalid=true])')
  })

  it('has its chevron at the end of the text, on the left in right-to-left', () => {
    expect(tokens(nativeSelectIconClass)).toContain(
      'end-[calc(var(--rfr-native-select-padding-x,0.75rem)+var(--rfr-native-select-border-width,max(1px,var(--border-width,1px))))]',
    )
    expect(tokens(nativeSelectVariants())).toEqual(
      expect.arrayContaining([
        'ps-[var(--rfr-native-select-padding-x,0.75rem)]',
        'pe-[calc(var(--rfr-native-select-padding-x,0.75rem)+1.5rem)]',
      ]),
    )
  })

  it('has the least text size of a touch screen in every size, and says its own, so that a larger one stays', () => {
    for (const size of ['sm', 'default', 'lg'] as const) expect(tokens(nativeSelectVariants({ size }))).toContain(touchTextClass)
    expect(tokens(nativeSelectVariants({ size: 'sm' }))).toContain(
      '[--typed-text-size:var(--rfr-native-select-font-size-sm,var(--font-size-xs,0.75rem))]',
    )
    expect(tokens(nativeSelectVariants())).toContain(
      '[--typed-text-size:var(--rfr-native-select-font-size,var(--font-size-sm,0.875rem))]',
    )
  })
})
