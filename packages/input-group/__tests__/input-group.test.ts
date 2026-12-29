import { describe, it, expect, beforeEach } from 'vitest'
import { resetIdCounter, touchTextClass } from '@refraction-ui/shared'
import { createInputGroup } from '../src/input-group.js'
import {
  inputGroupVariants,
  inputGroupAddonVariants,
  inputGroupButtonVariants,
  inputGroupTextVariants,
  inputGroupTokens,
} from '../src/input-group.styles.js'

beforeEach(() => {
  resetIdCounter()
})

describe('createInputGroup', () => {
  it('returns role=group in ariaProps', () => {
    const api = createInputGroup()
    expect(api.ariaProps.role).toBe('group')
  })

  it('defaults to horizontal orientation', () => {
    const api = createInputGroup()
    expect(api.dataAttributes['data-orientation']).toBe('horizontal')
  })

  it('accepts vertical orientation', () => {
    const api = createInputGroup({ orientation: 'vertical' })
    expect(api.dataAttributes['data-orientation']).toBe('vertical')
  })

  it('generates an id', () => {
    const api = createInputGroup()
    expect(api.dataAttributes.id).toMatch(/^rfr-input-group-/)
  })

  it('uses provided id', () => {
    const api = createInputGroup({ id: 'my-group' })
    expect(api.dataAttributes.id).toBe('my-group')
  })

  it('passes through aria-label', () => {
    const api = createInputGroup({ 'aria-label': 'Search' })
    expect(api.ariaProps['aria-label']).toBe('Search')
  })

  it('passes through aria-labelledby', () => {
    const api = createInputGroup({ 'aria-labelledby': 'label-id' })
    expect(api.ariaProps['aria-labelledby']).toBe('label-id')
  })
})

describe('inputGroupVariants', () => {
  it('gives every part one line height, so the words beside an input are level with its text', () => {
    const lineHeight = /(^| )\S*leading-/
    expect(inputGroupVariants()).toContain(' leading-[calc(var(--rfr-input-group-font-size,var(--font-size-sm,0.875rem))+0.375rem)]')
    for (const part of [inputGroupAddonVariants(), inputGroupTextVariants(), inputGroupButtonVariants()]) {
      expect(part).not.toMatch(lineHeight)
    }
  })

  it('returns horizontal classes by default', () => {
    const classes = inputGroupVariants()
    expect(classes).toContain('flex')
    expect(classes).toContain('flex-row')
  })

  it('returns vertical classes', () => {
    const classes = inputGroupVariants({ orientation: 'vertical' })
    expect(classes).toContain('flex-col')
  })

  it('appends custom className', () => {
    const classes = inputGroupVariants({ className: 'my-custom' })
    expect(classes).toContain('my-custom')
  })
})

describe('inputGroupAddonVariants', () => {
  it('returns base addon classes', () => {
    const classes = inputGroupAddonVariants()
    expect(classes).toContain('flex')
    expect(classes).toContain('items-center')
  })
})

describe('inputGroupButtonVariants', () => {
  it('returns base button classes', () => {
    const classes = inputGroupButtonVariants()
    expect(classes).toContain('inline-flex')
  })
})

describe('inputGroupTokens', () => {
  const read = [
    inputGroupVariants(),
    inputGroupVariants({ orientation: 'vertical' }),
    inputGroupAddonVariants(),
    inputGroupTextVariants(),
    inputGroupButtonVariants(),
  ].join(' ')

  it.each(Object.entries(inputGroupTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(read).toContain(`var(${token.variable},${token.fallback})`)
  })
})

describe('an input group on a touch screen', () => {
  it('gives a plain input the least text size there, as the browser zooms into anything smaller', () => {
    expect(inputGroupVariants().split(' ')).toContain(
      '[@media(pointer:coarse)]:[:where(&>:is(input,select,textarea))]:text-[length:max(var(--input-touch-font-size,16px),var(--rfr-input-group-font-size,var(--font-size-sm,0.875rem)))]',
    )
  })

  it('gives the words that read on into the input the same size', () => {
    expect(inputGroupTextVariants().split(' ')).toContain(touchTextClass)
  })
})

describe('an input group with a read-only input', () => {
  it('is filled as the theme fills what is quiet, and keeps its outline under the pointer', () => {
    const classes = inputGroupVariants()
    expect(classes).toContain('[&:has(input[data-readonly])]:bg-[var(--rfr-input-group-bg-readonly,hsl(var(--muted)))]')
    expect(classes).toContain('hover:[&:not(:has(input[data-readonly],')
    expect(classes).not.toContain(' hover:after:border-')
  })
})

describe('an input group read from right to left', () => {
  it('names the start and the end of a part, never the left or the right', () => {
    const classes = [
      inputGroupVariants({ orientation: 'horizontal' }),
      inputGroupAddonVariants({ orientation: 'horizontal' }),
      inputGroupButtonVariants({ orientation: 'horizontal' }),
    ].join(' ')
    expect(classes).not.toMatch(/(rounded|border)-[lr]-|:p[lr]-/)
  })
})
