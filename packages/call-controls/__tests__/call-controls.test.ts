import { describe, it, expect } from 'vitest'
import { menuTokens } from '@refraction-ui/dropdown-menu'
import {
  callControlButtonVariants,
  callControlsCapsuleVariants,
  callControlsPanelItemClass,
  callControlsTokens,
  callControlsTooltipClass,
  callControlsVariants,
  controlTone,
  createCallControls,
} from '../src/index.js'

describe('controlTone', () => {
  it('returns destructive for leave', () => {
    expect(controlTone('leave', undefined)).toBe('destructive')
    expect(controlTone('Leave', undefined)).toBe('destructive')
  })

  it('returns destructive for end', () => {
    expect(controlTone('end', undefined)).toBe('destructive')
    expect(controlTone('End', 'on')).toBe('destructive')
  })

  it('returns destructive when state is off (muted control)', () => {
    expect(controlTone('mic', 'off')).toBe('destructive')
    expect(controlTone('camera', 'off')).toBe('destructive')
  })

  it('returns active when state is on', () => {
    expect(controlTone('mic', 'on')).toBe('active')
    expect(controlTone('screen-share', 'on')).toBe('active')
  })

  it('returns default for neutral controls without state', () => {
    expect(controlTone('more', undefined)).toBe('default')
    expect(controlTone('react', undefined)).toBe('default')
  })
})

describe('createCallControls', () => {
  it('exposes toolbar role', () => {
    const { ariaProps } = createCallControls()
    expect(ariaProps.role).toBe('toolbar')
  })

  it('exposes aria-label "Call controls"', () => {
    const { ariaProps } = createCallControls()
    expect(ariaProps['aria-label']).toBe('Call controls')
  })

  it('returns data-component attribute', () => {
    const { dataAttributes } = createCallControls()
    expect(dataAttributes['data-component']).toBe('call-controls')
  })
})

describe('look', () => {
  it('declares every custom property it reads, with the same fallback', () => {
    const { tokens } = callControlsTokens
    expect(tokens['button-size']).toMatchObject({ variable: '--rfr-call-controls-button-size', fallback: '2.75rem' })
    expect(callControlButtonVariants()).toContain('h-[var(--rfr-call-controls-button-size,2.75rem)]')
    expect(menuTokens.tokens['item-height']).toMatchObject({ variable: '--rfr-menu-item-height', fallback: '2rem' })
    expect(callControlsPanelItemClass).toContain('min-h-[var(--rfr-menu-item-height,2rem)]')
  })

  it('gives each size its own classes, so none has to win over another', () => {
    for (const property of ['px-', 'py-', 'gap-']) {
      for (const size of ['sm', 'md'] as const) {
        const own = callControlsVariants({ size }).split(' ').filter((cls) => cls.startsWith(property))
        expect(own).toHaveLength(1)
      }
    }
  })

  it('fills both halves of a capsule with the tone of the toggle', () => {
    expect(callControlsCapsuleVariants({ tone: 'destructive' })).toContain(
      'bg-[var(--rfr-call-controls-button-destructive-bg,hsl(var(--destructive)))]',
    )
  })
})

describe('an icon of the app', () => {
  it('takes the size of the built-in ones unless it gives its own', () => {
    expect(callControlButtonVariants({ size: 'sm' })).toContain('[&_svg:not([width]):not([class*=size-])]:size-')
  })
})

describe('dock tooltip', () => {
  it('shows under a mouse and to the keyboard, not over an open panel', () => {
    expect(callControlsTooltipClass).toContain('hover:after:visible')
    expect(callControlsTooltipClass).toContain('focus-visible:after:visible')
    expect(callControlsTooltipClass).toContain('aria-expanded:after:hidden')
  })
})
