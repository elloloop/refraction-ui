import { describe, it, expect } from 'vitest'
import { PRESETS, resolvePreset } from '../src/presets.js'

describe('presets', () => {
  it('development: pretty console output, level=debug, everything kept', () => {
    const p = PRESETS.development
    expect(p.minLevel).toBe('debug')
    expect(p.pretty).toBe(true)
    expect(p.sampleRate).toBe(1)
    expect(p.console).toBe(true)
  })

  it('production: level>=warn, everything kept, no console output', () => {
    const p = PRESETS.production
    expect(p.minLevel).toBe('warn')
    expect(p.sampleRate).toBe(1)
    expect(p.pretty).toBe(false)
    expect(p.console).toBe(false)
  })

  it('carries no batching settings: batching belongs to a network sink', () => {
    expect(Object.keys(PRESETS.production).sort()).toEqual(['console', 'minLevel', 'pretty', 'sampleRate'])
  })

  it('resolvePreset returns a defensive copy', () => {
    const a = resolvePreset('development')
    const b = resolvePreset('development')
    expect(a).toEqual(b)
    expect(a).not.toBe(b)
    a.minLevel = 'error'
    expect(PRESETS.development.minLevel).toBe('debug')
  })

  it('resolvePreset selects the right env', () => {
    expect(resolvePreset('production').minLevel).toBe('warn')
    expect(resolvePreset('development').minLevel).toBe('debug')
  })
})
