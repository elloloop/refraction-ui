import { describe, it, expect } from 'vitest'
import { createContentProtection, getWatermarkTile } from '../src/content-protection.js'
import {
  contentProtectionAreaVariants,
  contentProtectionContentVariants,
  contentProtectionOverlayClass,
  contentProtectionScrimClass,
  contentProtectionTokens,
  contentProtectionVariants,
  watermarkVariants,
} from '../src/content-protection.styles.js'

describe('createContentProtection', () => {
  it('generates event handlers when enabled', () => {
    const api = createContentProtection()
    expect(api.eventHandlers.onCopy).toBeDefined()
    expect(api.eventHandlers.onCut).toBeDefined()
    expect(api.eventHandlers.onContextMenu).toBeDefined()
    expect(api.eventHandlers.onSelectStart).toBeDefined()
  })

  it('generates no event handlers when disabled', () => {
    const api = createContentProtection({ enabled: false })
    expect(api.eventHandlers.onCopy).toBeUndefined()
    expect(api.eventHandlers.onCut).toBeUndefined()
    expect(api.eventHandlers.onContextMenu).toBeUndefined()
    expect(api.eventHandlers.onSelectStart).toBeUndefined()
  })

  it('disables only context menu when disableCopy=false', () => {
    const api = createContentProtection({ disableCopy: false })
    expect(api.eventHandlers.onCopy).toBeUndefined()
    expect(api.eventHandlers.onCut).toBeUndefined()
    expect(api.eventHandlers.onSelectStart).toBeUndefined()
    expect(api.eventHandlers.onContextMenu).toBeDefined()
  })

  it('disables only copy when disableContextMenu=false', () => {
    const api = createContentProtection({ disableContextMenu: false })
    expect(api.eventHandlers.onCopy).toBeDefined()
    expect(api.eventHandlers.onCut).toBeDefined()
    expect(api.eventHandlers.onContextMenu).toBeUndefined()
  })

  it('onCopy calls preventDefault', () => {
    const api = createContentProtection()
    let prevented = false
    api.eventHandlers.onCopy!({ preventDefault: () => { prevented = true } })
    expect(prevented).toBe(true)
  })

  it('onContextMenu calls preventDefault', () => {
    const api = createContentProtection()
    let prevented = false
    api.eventHandlers.onContextMenu!({ preventDefault: () => { prevented = true } })
    expect(prevented).toBe(true)
  })

  it('returns null watermarkConfig when no text', () => {
    const api = createContentProtection()
    expect(api.watermarkConfig).toBeNull()
  })

  it('returns watermarkConfig when text provided', () => {
    const api = createContentProtection({ watermarkText: 'Confidential' })
    expect(api.watermarkConfig).not.toBeNull()
    expect(api.watermarkConfig!.text).toBe('Confidential')
    expect(api.watermarkConfig!.opacity).toBe(0.08)
    expect(api.watermarkConfig!.angle).toBe(-45)
  })

  it('sets data-protected attribute when enabled', () => {
    const api = createContentProtection()
    expect(api.dataAttributes['data-protected']).toBe('true')
  })

  it('does not set data-protected when disabled', () => {
    const api = createContentProtection({ enabled: false })
    expect(api.dataAttributes['data-protected']).toBeUndefined()
  })
})

describe('lock', () => {
  it('is off until somebody locks the content', () => {
    expect(createContentProtection().lock).toBeNull()
    expect(createContentProtection().dataAttributes['data-locked']).toBeUndefined()
  })

  it('blurs the content and keeps the pointer out', () => {
    const api = createContentProtection({ isLocked: true })
    expect(api.lock).toEqual({ blurred: true, absorbing: true, style: { filter: 'blur(4px)' } })
    expect(api.dataAttributes['data-locked']).toBe('true')
  })

  it('takes how strong the blur is, and leaves it out with 0', () => {
    expect(createContentProtection({ isLocked: true, blurSigma: 9 }).lock!.style).toEqual({ filter: 'blur(9px)' })
    const clear = createContentProtection({ isLocked: true, blurSigma: 0 }).lock!
    expect(clear.blurred).toBe(false)
    expect(clear.style).toBeUndefined()
  })

  it('lets the pointer through when asked to', () => {
    expect(createContentProtection({ isLocked: true, absorbPointersWhenLocked: false }).lock!.absorbing).toBe(false)
  })

  it('is part of what `enabled` turns off', () => {
    expect(createContentProtection({ isLocked: true, enabled: false }).lock).toBeNull()
  })
})

describe('watermarkConfig', () => {
  it('leaves the opacity to the custom property until a prop sets it', () => {
    expect(createContentProtection({ watermarkText: 'Draft' }).watermarkConfig!.style).toBeUndefined()
    const config = createContentProtection({ watermarkText: 'Draft', watermarkOpacity: 0.2, watermarkAngle: 30 }).watermarkConfig!
    expect(config).toEqual({
      text: 'Draft',
      opacity: 0.2,
      angle: 30,
      style: { '--rfr-content-protection-watermark-opacity': '0.2' },
    })
  })
})

describe('contentProtectionTokens', () => {
  it('reads every custom property it declares, with the fallback it declares', () => {
    const classes = [
      contentProtectionVariants(),
      contentProtectionAreaVariants({ locked: 'true' }),
      contentProtectionContentVariants({ locked: 'true', absorbing: 'true' }),
      contentProtectionScrimClass,
      contentProtectionOverlayClass,
      watermarkVariants(),
    ].join(' ')
    for (const { variable, fallback } of Object.values(contentProtectionTokens.tokens)) {
      expect(classes).toContain(`var(${variable},${fallback.replaceAll(' ', '_')})`)
    }
  })
})

describe('selectable', () => {
  it('is true only while nothing keeps the content from being copied', () => {
    expect(createContentProtection().selectable).toBe(false)
    expect(createContentProtection({ enabled: false }).selectable).toBe(true)
    expect(createContentProtection({ disableCopy: false }).selectable).toBe(true)
  })
})

describe('getWatermarkTile', () => {
  it('grows with the text, so that no text is cut', () => {
    for (const text of ['A', 'Draft', 'CONFIDENTIAL', 'mina@example.com, 24 December 2026, 10:42']) {
      // Half an em a letter is what a common sans serif needs on average.
      expect(getWatermarkTile(text).width).toBeGreaterThan(text.length * 0.55)
    }
    expect(getWatermarkTile('社外秘').width).toBeGreaterThan(getWatermarkTile('abc').width)
  })

  it('moves every second row by half a tile, and lets what leaves it come back in', () => {
    const { width, height, texts } = getWatermarkTile('Confidential')
    const [first, ...second] = texts
    expect(first.x).toBe(0)
    expect(second.map(({ x }) => x)).toEqual([width / 2, -width / 2])
    expect(new Set(second.map(({ y }) => y)).size).toBe(1)
    for (const { y } of texts) expect(y).toBeLessThan(height)
  })
})

describe('contentProtectionVariants', () => {
  it('returns base styles', () => {
    const classes = contentProtectionVariants()
    expect(classes).toContain('relative')
    expect(classes).toContain('select-none')
  })

  it('lets text be selected where it may be copied', () => {
    expect(contentProtectionVariants({ selectable: 'true' })).not.toContain('select-none')
  })
})

describe('watermarkVariants', () => {
  it('returns watermark overlay styles', () => {
    const classes = watermarkVariants()
    expect(classes).toContain('pointer-events-none')
    expect(classes).toContain('absolute')
  })
})
