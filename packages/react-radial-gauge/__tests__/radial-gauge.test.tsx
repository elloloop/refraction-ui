import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { RadialGauge } from '../src/radial-gauge.js'

const render = (props: Record<string, unknown>) =>
  renderToString(React.createElement(RadialGauge as React.ComponentType<Record<string, unknown>>, props))

describe('RadialGauge (SSR)', () => {
  it('renders an svg element with role="meter"', () => {
    const html = render({ value: 75 })
    expect(html).toContain('<svg')
    expect(html).toContain('role="meter"')
  })

  it('tells a screen reader what its labels say', () => {
    expect(render({ value: 75 })).not.toContain('aria-valuetext')
    expect(render({ value: 75, label: 'Good', sublabel: 'of 100' })).toContain('aria-valuetext="75, Good, of 100"')
    expect(render({ value: 75, label: 'Good', 'aria-valuetext': 'Fine' })).toContain('aria-valuetext="Fine"')
  })

  it('sets aria-valuenow to the clamped value', () => {
    const html = render({ value: 75 })
    expect(html).toContain('aria-valuenow="75"')
  })

  it('sets aria-valuemin and aria-valuemax from min/max props', () => {
    const html = render({ value: 50, min: 10, max: 200 })
    expect(html).toContain('aria-valuemin="10"')
    expect(html).toContain('aria-valuemax="200"')
  })

  it('clamps value to max in aria-valuenow', () => {
    const html = render({ value: 150, min: 0, max: 100 })
    expect(html).toContain('aria-valuenow="100"')
  })

  it('shows the numeric value in the center by default', () => {
    const html = render({ value: 42 })
    expect(html).toContain('>42<')
  })

  it('shows a custom label instead of the numeric value', () => {
    const html = render({ value: 80, label: 'Lean Hire' })
    expect(html).toContain('Lean Hire')
    expect(html).not.toContain('>80<')
  })

  it('renders sublabel text when provided', () => {
    const html = render({ value: 60, sublabel: 'Score' })
    expect(html).toContain('Score')
  })

  it('does not show value text when showValue is false and no label', () => {
    const html = render({ value: 55, showValue: false })
    expect(html).not.toContain('>55<')
  })

  it('renders two circle elements (track + arc)', () => {
    const html = render({ value: 50 })
    expect((html.match(/<circle/g) ?? []).length).toBe(2)
  })

  it('emits data-size attribute', () => {
    const html = render({ value: 50, size: 'lg' })
    expect(html).toContain('data-size="lg"')
  })

  it('draws no dot at the minimum', () => {
    expect(render({ value: 0 })).toContain('stroke-linecap="butt"')
    expect(render({ value: 1 })).toContain('stroke-linecap="round"')
  })

  it('does not look full before it is', () => {
    const offset = (html: string) => Number(/stroke-dashoffset="([\d.]+)"/.exec(html)?.[1])
    expect(offset(render({ value: 99.5 }))).toBeGreaterThan(8)
    expect(offset(render({ value: 100 }))).toBe(0)
  })

  it('shrinks a text that would run into the ring', () => {
    expect(render({ value: 60, label: 'Hire' })).not.toMatch(/<text[^>]*transform/)
    expect(render({ value: 60, label: 'Strongly recommended' })).toMatch(/<text[^>]*transform="translate\([^"]*\) scale\(0\.\d+\)"/)
  })

  it('rounds a long value to one decimal, and keeps it whole for a screen reader', () => {
    const html = render({ value: 100 / 3 })
    expect(html).toContain('>33.3<')
    expect(html).toContain('aria-valuenow="33.33')
  })

  it('leaves the size to width and height where they are given', () => {
    expect(render({ value: 50 })).not.toMatch(/<svg[^>]* width=/)
    expect(render({ value: 50, width: 48, height: 48 })).toMatch(/<svg[^>]* width="48" height="48"/)
  })
})

describe('RadialGauge name', () => {
  it('has a name unless it is given one', () => {
    expect(render({ value: 1 })).toContain('aria-label="Radial Gauge"')
    expect(render({ value: 1, 'aria-label': 'Score' })).toContain('aria-label="Score"')
    expect(render({ value: 1, 'aria-labelledby': 'x' })).not.toContain('aria-label="Radial Gauge"')
  })
})
