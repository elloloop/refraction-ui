import { describe, expect, it, vi } from 'vitest'
import {
  DEFAULT_WAVEFORM_CSS_HEIGHT,
  DEFAULT_WAVEFORM_HEIGHT,
  createWaveform,
  drawWaveform,
  waveformCanvasVariants,
  waveformTokens,
} from '../src/index.js'

const SIZE = { width: 100, height: 100 }

function fakeContext() {
  const calls = {
    clearRect: vi.fn(),
    beginPath: vi.fn(),
    fill: vi.fn(),
    fillRect: vi.fn(),
    roundRect: vi.fn(),
    arc: vi.fn(),
    stroke: vi.fn(),
    save: vi.fn(),
    restore: vi.fn(),
  }
  const context = { ...calls, lineWidth: 0 }
  return { calls, context: context as unknown as CanvasRenderingContext2D }
}

describe('drawWaveform', () => {
  it('rounds the ends of a bar, never past half its width', () => {
    const { calls, context } = fakeContext()
    drawWaveform(context, [1], SIZE, { color: 'red', barCount: 1 })

    const [, , width, height, radius] = calls.roundRect.mock.calls[0]
    expect(height).toBe(100)
    expect(radius).toBe(width / 2)
  })

  it('draws square bars where a brand wants no corners', () => {
    const { calls, context } = fakeContext()
    drawWaveform(context, [1], SIZE, { color: 'red', barCount: 1, barRadius: 0 })

    expect(calls.roundRect).not.toHaveBeenCalled()
    expect(calls.fillRect).toHaveBeenCalledTimes(1)
  })

  it('draws a wave made from an intensity in proportion to it', () => {
    const highest = (intensity: number) => {
      const { calls, context } = fakeContext()
      const { config, samples } = createWaveform({ intensity })
      drawWaveform(context, samples, SIZE, {
        color: 'red',
        barCount: config.barCount,
        intensity: config.intensity,
      })
      return Math.max(...calls.roundRect.mock.calls.map((call) => call[3]))
    }

    expect(highest(0.5)).toBeCloseTo(highest(1) / 2)
  })

  it('keeps the loudest ring inside the canvas', () => {
    const { calls, context } = fakeContext()
    drawWaveform(context, [1], SIZE, { color: 'red', variant: 'rings' })

    const outer = Math.max(...calls.arc.mock.calls.map((call) => call[2]))
    expect(outer + context.lineWidth / 2).toBeLessThanOrEqual(50)
  })
})

describe('waveform tokens', () => {
  it('hands the color and the corners to the painter through the canvas', () => {
    const classes = waveformCanvasVariants()
    const { fg, 'bar-radius': barRadius } = waveformTokens.tokens
    for (const { variable } of [fg, barRadius]) expect(classes).toContain(`var(${variable},`)
  })

  it('has a height a brand can set', () => {
    const { variable, fallback } = waveformTokens.tokens.height
    expect(fallback).toBe(`${DEFAULT_WAVEFORM_HEIGHT}px`)
    expect(DEFAULT_WAVEFORM_CSS_HEIGHT).toBe(`var(${variable},${fallback})`)
  })
})
