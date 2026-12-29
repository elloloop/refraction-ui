import { describe, it, expect } from 'vitest'
import {
  calloutActionVariants,
  calloutContentVariants,
  calloutDescriptionVariants,
  calloutIconPaths,
  calloutIconVariants,
  calloutStatusIconVariants,
  calloutTitleVariants,
  calloutTokens,
  calloutVariants,
  createCallout,
  createCalloutAction,
} from '../src/index.js'

describe('callout core — data-slot/ARIA contract', () => {
  it('exposes the callout data-slot and no landmark role by default', () => {
    expect(createCallout()).toEqual({
      ariaProps: {},
      dataAttributes: { 'data-slot': 'callout' },
    })
  })

  it('is a region only when labelled, an alert when destructive, and honours an explicit role', () => {
    expect(createCallout({ labelled: true }).ariaProps.role).toBe('region')
    expect(createCallout({ destructive: true }).ariaProps.role).toBe('alert')
    expect(createCallout({ role: 'note', destructive: true }).ariaProps.role).toBe('note')
  })
})

describe('callout classes', () => {
  it('reads every custom property it declares, with the fallback it declares', () => {
    const classes = [
      ...(['default', 'destructive', 'success', 'warning', 'info'] as const).map((variant) => calloutVariants({ variant })),
      calloutIconVariants(),
      calloutStatusIconVariants(),
      calloutContentVariants(),
      calloutTitleVariants(),
      calloutDescriptionVariants(),
      calloutActionVariants(),
    ].join(' ')
    for (const { variable, fallback } of Object.values(calloutTokens.tokens)) {
      expect(classes).toContain(`var(${variable},${fallback})`)
    }
  })

  it('tints a destructive callout with the color of its text, which is bright enough on a dark page', () => {
    const classes = calloutVariants({ variant: 'destructive' })
    expect(classes).toContain('hsl(var(--destructive-text,var(--destructive))/0.08)')
    expect(classes).toContain('hsl(var(--destructive-text,var(--destructive))/0.25)')
    expect(classes).not.toContain('hsl(var(--destructive)/')
  })

  it('has an icon shape of its own for each status, and none for a callout without one', () => {
    const shapes = (['destructive', 'success', 'warning', 'info'] as const).map((variant) => calloutIconPaths[variant])
    for (const shape of shapes) expect(shape).toMatch(/^M/)
    expect(new Set(shapes).size).toBe(shapes.length)
    expect(calloutIconPaths.default).toBeUndefined()
  })

  it('hides its own icon when another one follows it', () => {
    expect(calloutStatusIconVariants()).toContain('[&:has(~[data-slot=callout-icon])]:hidden')
    expect(calloutIconVariants()).not.toContain('hidden')
  })

  it('centres the icon on the first line and keeps long words inside', () => {
    expect(calloutIconVariants()).toContain('h-[1lh]')
    expect(calloutStatusIconVariants()).toContain('h-[1lh]')
    expect(calloutContentVariants()).toContain('min-w-0')
    expect(calloutContentVariants()).toContain('break-words')
  })

  it('has an action at the end, which goes below the text where both do not fit', () => {
    expect(createCalloutAction().dataAttributes).toEqual({ 'data-slot': 'callout-action' })
    expect(calloutActionVariants().split(' ')).toContain('ms-auto')
    // Only a callout that holds an action wraps, and only then does its text ask for a width of its own.
    expect(calloutVariants().split(' ')).toContain('has-[[data-slot=callout-action]]:flex-wrap')
    expect(calloutVariants().split(' ')).not.toContain('flex-wrap')
    expect(calloutContentVariants()).toContain('[&:has(~[data-slot=callout-action])]:basis-[min(12rem,60%)]')
  })
})

describe('callout with words that do not fit', () => {
  it('breaks a word longer than its line', () => {
    expect(calloutVariants({ variant: 'destructive' })).toContain('[overflow-wrap:anywhere]')
    expect(calloutActionVariants()).toContain('[overflow-wrap:normal]')
  })

  it('leaves the icon beside the middle of a description without a title', () => {
    expect(calloutStatusIconVariants()).toContain('callout-title')
  })
})
