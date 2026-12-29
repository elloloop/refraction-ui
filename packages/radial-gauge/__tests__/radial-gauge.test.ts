import { describe, it, expect } from 'vitest'
import {
  radialGaugeTokens,
  radialGaugeRootVariants,
  gaugeTrackClass,
  gaugeArcClass,
  gaugeArcToneVariants,
  gaugeLabelClass,
  gaugeLabelSizeVariants,
  gaugeSublabelClass,
  gaugeSublabelSizeVariants,
  clampValue,
  valueToFraction,
  polarToCartesian,
  describeArc,
  gaugeStrokeDashoffset,
  formatGaugeValue,
  gaugeValueText,
  GAUGE_SUBLABEL_FONT_SIZE,
  gaugeTextScale,
  gaugeTextTransform,
  resolveZoneTone,
  createRadialGauge,
  type GaugeZone,
} from '../src/index.js'

describe('gaugeValueText', () => {
  it('says the number with the text around it', () => {
    expect(gaugeValueText(64, 'Good', 'of 100')).toBe('64, Good, of 100')
    expect(gaugeValueText(10, undefined, 'of 100')).toBe('10, of 100')
  })

  it('says a number that is in the label once', () => {
    expect(gaugeValueText(72, '72%', 'Uptime')).toBe('72%, Uptime')
    expect(gaugeValueText(7, '7 / 10')).toBe('7 / 10')
    expect(gaugeValueText(1, 'Level 10')).toBe('1, Level 10')
  })

  it('is nothing without a text', () => {
    expect(gaugeValueText(72)).toBeUndefined()
    expect(gaugeValueText(72, { type: 'tspan' })).toBeUndefined()
  })
})

describe('the text in the ring', () => {
  it('is never smaller than 11px', () => {
    expect(Math.min(...Object.values(GAUGE_SUBLABEL_FONT_SIZE))).toBe(11)
    for (const [size, px] of Object.entries(GAUGE_SUBLABEL_FONT_SIZE))
      expect(gaugeSublabelSizeVariants({ size: size as 'sm' })).toContain(`${px}px`)
  })
})

describe('clampValue', () => {
  it('clamps below minimum', () => {
    expect(clampValue(-10, 0, 100)).toBe(0)
  })

  it('clamps above maximum', () => {
    expect(clampValue(200, 0, 100)).toBe(100)
  })

  it('passes through values within range', () => {
    expect(clampValue(50, 0, 100)).toBe(50)
  })
})

describe('valueToFraction', () => {
  it('maps min to 0 and max to 1', () => {
    expect(valueToFraction(0, 0, 100)).toBe(0)
    expect(valueToFraction(100, 0, 100)).toBe(1)
  })

  it('maps mid to 0.5', () => {
    expect(valueToFraction(50, 0, 100)).toBeCloseTo(0.5)
  })

  it('returns 0 when min equals max (no division by zero)', () => {
    expect(valueToFraction(5, 5, 5)).toBe(0)
  })

  it('clamps out-of-range values to 0..1', () => {
    expect(valueToFraction(-50, 0, 100)).toBe(0)
    expect(valueToFraction(150, 0, 100)).toBe(1)
  })
})

describe('polarToCartesian', () => {
  it('returns top-center for 0 degrees (12-o-clock)', () => {
    const { x, y } = polarToCartesian(50, 50, 40, 0)
    expect(x).toBeCloseTo(50)
    expect(y).toBeCloseTo(10) // cy - r
  })

  it('returns right-center for 90 degrees', () => {
    const { x, y } = polarToCartesian(50, 50, 40, 90)
    expect(x).toBeCloseTo(90)
    expect(y).toBeCloseTo(50)
  })
})

describe('describeArc', () => {
  it('returns a non-empty string for a non-zero arc', () => {
    const d = describeArc(50, 50, 40, 0, 180)
    expect(typeof d).toBe('string')
    expect(d.length).toBeGreaterThan(0)
    expect(d).toContain('M')
    expect(d).toContain('A')
  })

  it('returns an empty string for a zero-span arc', () => {
    expect(describeArc(50, 50, 40, 90, 90)).toBe('')
  })

  it('handles a near-full-circle arc without empty string', () => {
    const d = describeArc(50, 50, 40, 0, 359)
    expect(d.length).toBeGreaterThan(0)
  })
})

describe('gaugeStrokeDashoffset', () => {
  it('returns full circumference at 0 fraction (nothing shown)', () => {
    expect(gaugeStrokeDashoffset(0, 100)).toBe(100)
  })

  it('returns 0 at full fraction (full circle shown)', () => {
    expect(gaugeStrokeDashoffset(1, 100)).toBe(0)
  })

  it('returns half circumference at 0.5 fraction', () => {
    expect(gaugeStrokeDashoffset(0.5, 100)).toBeCloseTo(50)
  })

  it('keeps the ring open below the full value, for all that round ends reach over', () => {
    expect(gaugeStrokeDashoffset(0.99, 100, 4)).toBe(5)
    expect(gaugeStrokeDashoffset(0.5, 100, 4)).toBeCloseTo(50)
    expect(gaugeStrokeDashoffset(1, 100, 4)).toBe(0)
    expect(gaugeStrokeDashoffset(0, 100, 4)).toBe(100)
  })
})

describe('formatGaugeValue', () => {
  it('shows one decimal at most', () => {
    expect(formatGaugeValue(42)).toBe('42')
    expect(formatGaugeValue(42.5)).toBe('42.5')
    expect(formatGaugeValue(100 / 3)).toBe('33.3')
    expect(formatGaugeValue(-0.04)).toBe('0')
  })
})

describe('text in the ring', () => {
  it('keeps its size while it fits, and shrinks when it does not', () => {
    expect(gaugeTextScale('75', 20, 48)).toBe(1)
    expect(gaugeTextScale('', 20, 48)).toBe(1)
    const long = gaugeTextScale('A label that is long', 20, 48)
    expect(long).toBeGreaterThan(0)
    expect(long).toBeLessThan(0.5)
  })

  it('has less room away from the middle, and for a wide script', () => {
    const middle = gaugeTextScale('Strong Hire', 20, 48)
    expect(gaugeTextScale('Strong Hire', 20, 48, 20)).toBeLessThan(middle)
    expect(gaugeTextScale('採用を強く推薦', 20, 48)).toBeLessThan(gaugeTextScale('recomme', 20, 48))
  })

  it('shrinks around its own middle, and needs no transform while it fits', () => {
    expect(gaugeTextTransform(60, 50, 1)).toBeUndefined()
    expect(gaugeTextTransform(60, 50, 0.5)).toBe('translate(30 25) scale(0.5)')
  })
})

describe('resolveZoneTone', () => {
  const zones: GaugeZone[] = [
    { upTo: 33, tone: 'danger' },
    { upTo: 66, tone: 'warning' },
    { upTo: 100, tone: 'success' },
  ]

  it('picks danger for low values', () => {
    expect(resolveZoneTone(10, zones, 100)).toBe('danger')
    expect(resolveZoneTone(33, zones, 100)).toBe('danger')
  })

  it('picks warning for mid values', () => {
    expect(resolveZoneTone(50, zones, 100)).toBe('warning')
  })

  it('picks success for high values', () => {
    expect(resolveZoneTone(100, zones, 100)).toBe('success')
  })

  it('returns default when zones array is empty', () => {
    expect(resolveZoneTone(50, [], 100)).toBe('default')
  })

  it('uses the last zone tone when value exceeds all upTo boundaries', () => {
    const partial: GaugeZone[] = [{ upTo: 50, tone: 'warning' }]
    expect(resolveZoneTone(80, partial, 100)).toBe('warning')
  })

  it('sorts zones regardless of input order', () => {
    const unordered: GaugeZone[] = [
      { upTo: 100, tone: 'success' },
      { upTo: 33, tone: 'danger' },
    ]
    expect(resolveZoneTone(20, unordered, 100)).toBe('danger')
  })
})

describe('createRadialGauge', () => {
  it('sets role="meter" and aria value attributes', () => {
    const { ariaProps } = createRadialGauge({ value: 75 })
    expect(ariaProps.role).toBe('meter')
    expect(ariaProps['aria-valuenow']).toBe(75)
    expect(ariaProps['aria-valuemin']).toBe(0)
    expect(ariaProps['aria-valuemax']).toBe(100)
  })

  it('clamps the value in aria-valuenow and data-value', () => {
    const { ariaProps, dataAttributes } = createRadialGauge({ value: 150, min: 0, max: 100 })
    expect(ariaProps['aria-valuenow']).toBe(100)
    expect(dataAttributes['data-value']).toBe('100')
  })

  it('emits data-size from the size prop', () => {
    const { dataAttributes } = createRadialGauge({ value: 50, size: 'lg' })
    expect(dataAttributes['data-size']).toBe('lg')
  })
})

describe('radialGaugeTokens', () => {
  const sizes = ['sm', 'md', 'lg'] as const
  const classes = [
    ...sizes.flatMap((size) => [radialGaugeRootVariants({ size }), gaugeLabelSizeVariants({ size }), gaugeSublabelSizeVariants({ size })]),
    ...(['default', 'success', 'warning', 'danger'] as const).map((tone) => gaugeArcToneVariants({ tone })),
    gaugeTrackClass,
    gaugeArcClass,
    gaugeLabelClass,
    gaugeSublabelClass,
  ].join(' ')

  it.each(Object.entries(radialGaugeTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-radial-gauge-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })

  it('gives way to the size a caller asks for', () => {
    for (const size of sizes) expect(radialGaugeRootVariants({ size })).toContain('[:where(&:not([width],[height]))]:size-')
  })

  it('does not move under reduced motion', () => {
    expect(gaugeArcClass).toContain('motion-reduce:transition-none')
  })
})

describe('a gauge without a reading', () => {
  it('is at its minimum, not full', () => {
    for (const value of [Number.NaN, Infinity, -Infinity]) expect(clampValue(value, 10, 90)).toBe(10)
  })

  it('shrinks a text by its drawn width where that is known', () => {
    expect(gaugeTextScale('WWWW', 20, 52, 0)).toBe(1)
    // Room across the middle is 2·√(52² − 10²) ≈ 102.06, and 102.06 / 192 ≈ 0.53.
    expect(gaugeTextScale('WWWW', 20, 52, 0, 192)).toBe(0.53)
  })
})
