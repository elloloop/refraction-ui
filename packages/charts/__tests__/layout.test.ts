import { describe, it, expect } from 'vitest'
import {
  arcPath,
  axisTicks,
  chartsClasses,
  chartsTokens,
  computeBarLabels,
  computeBars,
  computeDomain,
  computeExtent,
  computeHistogram,
  computeHistogramBins,
  computeLine,
  computeLineArea,
  computePie,
  computeScatter,
  niceDomain,
  seriesOpacity,
  thinLabels,
  SERIES_COLORS,
} from '../src/index.js'

describe('chartsTokens', () => {
  const classes = Object.values(chartsClasses).join(' ')

  it.each(Object.entries(chartsTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(classes).toContain(`var(${token.variable},${token.fallback})`)
  })

  it('declares every custom property that a class reads', () => {
    const declared = Object.values(chartsTokens.tokens).map((token) => token.variable)
    for (const [read] of classes.matchAll(/--rfr-[\w-]+/g)) expect(declared).toContain(read)
  })
})

describe('computeDomain', () => {
  it('is the extent of the values', () => {
    expect(computeDomain([4, 1, 9])).toEqual([1, 9])
  })

  it('puts a value that is alone in the middle', () => {
    expect(computeDomain([7])).toEqual([6, 8])
  })

  it('holds without values', () => {
    expect(computeExtent([])).toEqual([0, 0])
    expect(computeDomain([])).toEqual([-1, 1])
  })
})

describe('niceDomain', () => {
  it('ends on round numbers around the data', () => {
    expect(niceDomain(3, 47)).toMatchObject({ domain: [0, 50], ticks: [0, 10, 20, 30, 40, 50] })
  })

  it('has no floating point noise', () => {
    const { ticks, format } = niceDomain(0, 0.5)
    expect(ticks).toEqual([0, 0.1, 0.2, 0.3, 0.4, 0.5])
    expect(ticks.map(format)).toEqual(['0', '0.1', '0.2', '0.3', '0.4', '0.5'])
  })

  it('counts in whole numbers when asked to', () => {
    expect(niceDomain(0, 2, { integers: true }).ticks).toEqual([0, 1, 2])
  })

  it('reaches below zero', () => {
    expect(niceDomain(-12, 30).domain).toEqual([-20, 30])
  })
})

describe('computeBars', () => {
  it('puts slim bars in the middle of their bands', () => {
    const { bars, baseline } = computeBars([10, 20], 400, 100)
    expect(baseline).toBe(100)
    expect(bars.map((b) => [b.width, b.height])).toEqual([[40, 50], [40, 100]])
    expect(bars[0].x).toBeGreaterThan(0)
    expect(bars[1].x + bars[1].width).toBeLessThan(400)
  })

  it('keeps every bar where the band of its label is, also when labels repeat', () => {
    const { bars } = computeBars([1, 1, 1], 300, 100)
    expect(new Set(bars.map((b) => b.x)).size).toBe(3)
  })

  it('fills the band when it is given a padding', () => {
    const { bars } = computeBars([1, 1], 190, 100, 0.1)
    expect(bars[0]).toMatchObject({ x: 0, width: 90 })
  })

  it('hangs values below zero under the zero line', () => {
    const { bars, baseline } = computeBars([30, -10], 200, 100)
    expect(baseline).toBe(75)
    expect(bars[0]).toMatchObject({ y: 0, height: 75, below: false })
    expect(bars[1]).toMatchObject({ y: 75, height: 25, below: true })
  })

  it('measures the bars on the domain it is given, which always holds zero', () => {
    expect(computeBars([30, 60], 200, 100, undefined, [0, 80]).bars.map((b) => b.height)).toEqual([37.5, 75])
    const { bars, baseline } = computeBars([30, 60], 200, 100, undefined, [20, 80])
    expect(baseline).toBe(100)
    expect(bars.map((b) => b.height)).toEqual([37.5, 75])
  })

  it('keeps the room it is given between bars, with up to 40px for each', () => {
    const { bars } = computeBars([1, 1, 1, 1], 124, 100, undefined, undefined, 8)
    expect(bars.map((b) => [b.x, b.width])).toEqual([[0, 25], [33, 25], [66, 25], [99, 25]])
    const [first, second] = computeBars([1, 1], 408, 100, undefined, undefined, 8).bars
    expect([first.x, first.width, second.x]).toEqual([80, 40, 288])
  })

  it('has no gap wider than a bar where many stand in little room', () => {
    const { bars } = computeBars([1, 1, 1, 1, 1], 90, 100, undefined, undefined, 40)
    bars.forEach((bar, i) => {
      expect(bar.width).toBeCloseTo(10)
      expect(bar.x).toBeCloseTo(i * 20)
    })
  })

  it('goes by the room between bars rather than by their padding', () => {
    const spaced = (values: number[], spacing: number, padding?: number) => computeBars(values, 60, 100, padding, undefined, spacing)
    expect(spaced([1, 1], 4, 0.5)).toEqual(spaced([1, 1], 4))
    expect(spaced([1, 1], -4).bars.map((b) => b.x)).toEqual([0, 30])
    expect(spaced([1], 4).bars[0]).toMatchObject({ x: 10, width: 40 })
    expect(spaced([], 4).bars).toEqual([])
  })

  it('has flat bars when every value is zero', () => {
    const { bars } = computeBars([0, 0], 200, 100)
    expect(bars.every((b) => b.height === 0)).toBe(true)
  })
})

describe('computeLine', () => {
  const xs = [10, 20]
  const ys = [5, 15]

  it('goes from edge to edge of the plot, or as far as its domains say', () => {
    expect(computeLine(xs, ys, 100, 50).points).toEqual([{ x: 0, y: 50 }, { x: 100, y: 0 }])
    expect(computeLine(xs, ys, 100, 50, { xDomain: [0, 40], yDomain: [0, 20] }).points).toEqual([
      { x: 25, y: 37.5 },
      { x: 50, y: 12.5 },
    ])
  })

  it('stands on zero, or on the end of the plot that is nearest to it', () => {
    const base = (yDomain: [number, number]) => computeLine(xs, ys, 100, 50, { yDomain }).base
    expect(base([0, 20])).toBe(50)
    expect(base([-20, 20])).toBe(25)
    expect(base([5, 15])).toBe(50)
    expect(base([-20, -10])).toBe(0)
  })
})

describe('computeLineArea', () => {
  it('is closed along the base, and clear there', () => {
    const { path, fade } = computeLineArea({ points: [{ x: 0, y: 10 }, { x: 40, y: 20 }], base: 50 })
    expect(path).toBe('M0,10L40,20L40,50L0,50Z')
    expect(fade).toEqual([{ offset: '0%', solid: true }, { offset: '100%', solid: false }])
  })

  it('fades towards zero from both sides', () => {
    const { fade } = computeLineArea({ points: [{ x: 0, y: 0 }, { x: 40, y: 100 }], base: 25 })
    expect(fade.map(({ offset, solid }) => [offset, solid])).toEqual([['0%', true], ['25%', false], ['100%', true]])
  })

  it('is nothing under one point, or none', () => {
    expect(computeLineArea({ points: [{ x: 0, y: 10 }], base: 50 }).path).toBe('')
    expect(computeLineArea({ points: [], base: 50 }).path).toBe('')
  })
})

describe('thinLabels', () => {
  const along = (labels: string[], step: number) => labels.map((label, i) => ({ label, position: i * step }))
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']
  const kept = (labels: string[], step: number) => thinLabels(along(labels, step)).map(({ label }) => label)

  it('keeps every label that has room', () => {
    expect(kept(months, 40)).toEqual(months)
  })

  it('leaves out as few as it must, evenly, and never the last', () => {
    expect(kept(months, 20)).toEqual(['Feb', 'Apr', 'Jun', 'Aug', 'Oct', 'Dec'])
    expect(kept(months, 8)).toEqual(['Feb', 'Jul', 'Dec'])
    expect(kept(months, 1)).toEqual(['Dec'])
  })

  it('gives wide characters the room they take', () => {
    expect(kept(['月曜日', '火曜日'], 40)).toEqual(['火曜日'])
    expect(kept(['Mon', 'Tue'], 40)).toEqual(['Mon', 'Tue'])
  })

  it('needs no more than a line for each label along an axis that goes up', () => {
    const values = along(['1,000,000', '2,000,000', '3,000,000'], 16)
    expect(thinLabels(values, 'y')).toHaveLength(3)
    expect(thinLabels(values, 'x')).toHaveLength(1)
  })

  it('has nothing to say of nothing', () => {
    expect(thinLabels([])).toEqual([])
  })
})

describe('computeBarLabels', () => {
  it('names each bar under its middle', () => {
    const { bars } = computeBars([3, -2, 5], 300, 100)
    const labels = computeBarLabels(bars, ['a', 'b', 'c'])
    expect(labels.map(({ label }) => label)).toEqual(['a', 'b', 'c'])
    labels.forEach(({ position }, i) => expect(position).toBeCloseTo(bars[i].x + bars[i].width / 2))
  })

  it('names some of many', () => {
    const { bars } = computeBars(Array(60).fill(1), 300, 100)
    const labels = computeBarLabels(bars, bars.map((_, i) => `Day ${i + 1}`))
    expect(labels.length).toBeLessThan(8)
    expect(labels[labels.length - 1].label).toBe('Day 60')
  })
})

describe('axisTicks', () => {
  it('writes what an axis is given, and leaves labels out only where the plot is shorter than meant', () => {
    const ticks = [0, 1, 2, 3]
    const positions = [0, 10, 20, 30]
    expect(axisTicks(ticks, positions, 'x', 1)).toHaveLength(4)
    const thin = axisTicks(ticks, positions, 'x', 0.5)
    expect(thin.map(({ label }) => label)).toEqual(['3'])
    expect(thin[0].position).toBe(15)
  })
})

describe('computeHistogram', () => {
  it('names the edges of the bins, and counts in whole numbers', () => {
    const { bars, xTicks, yTicks } = computeHistogram([0, 1, 2, 3, 4], 4, 400, 100)
    expect(bars).toHaveLength(4)
    expect(xTicks.map((t) => t.label)).toEqual(['0', '1', '2', '3', '4'])
    expect(xTicks.map((t) => t.position)).toEqual([0, 100, 200, 300, 400])
    expect(yTicks.map((t) => t.label)).toEqual(['0', '1', '2'])
  })

  it('leaves out labels that would run into each other', () => {
    const { xTicks } = computeHistogram([1000, 2000], 20, 200, 100)
    for (let i = 1; i < xTicks.length; i++) expect(xTicks[i].position - xTicks[i - 1].position).toBeGreaterThan(40)
  })

  it('says what each bar counts', () => {
    const { ranges, counts } = computeHistogram([0, 1, 2, 3, 4], 2, 400, 100)
    expect(ranges).toEqual(['0 – 2', '2 – 4'])
    expect(counts).toEqual(['2', '3'])
    expect(computeHistogram([4, 4, 4], 10, 400, 100).ranges).toEqual(['4'])
  })

  it('has fewer numbers up a low plot', () => {
    const data = Array(50).fill(1)
    const labels = (height: number) => computeHistogram(data, 1, 400, height, { thin: true }).yTicks.length
    expect(labels(200)).toBeGreaterThan(labels(40))
    expect(labels(40)).toBeLessThanOrEqual(3)
  })

  it('is one bar when every value is the same', () => {
    const { bars, xTicks } = computeHistogram([4, 4, 4], 10, 400, 100)
    expect(bars).toHaveLength(1)
    expect(bars[0]).toMatchObject({ x: 180, width: 40, height: 100 })
    expect(xTicks).toEqual([{ label: '4', position: 200 }])
  })

  it('has no numbers without data', () => {
    const { bars, xTicks, yTicks } = computeHistogram([], 10, 400, 100)
    expect(bars.every((b) => b.height === 0)).toBe(true)
    expect(xTicks).toEqual([])
    expect(yTicks.every((t) => t.label === '')).toBe(true)
    expect(computeHistogramBins([])).toHaveLength(1)
  })
})

describe('computeScatter', () => {
  it('keeps every point inside round axes', () => {
    const { points, xTicks, yTicks } = computeScatter([3, 47], [12, 88], 100, 100)
    expect(xTicks.map((t) => t.label)).toEqual(['0', '10', '20', '30', '40', '50'])
    expect(yTicks.map((t) => t.label)).toEqual(['0', '20', '40', '60', '80', '100'])
    expect(points[0].x).toBeCloseTo(6)
    expect(points[0].y).toBeCloseTo(88)
  })

  it('has fewer numbers where not all have room', () => {
    const wide = computeScatter([3, 47000], [12, 88], 500, 200, { thin: true })
    const narrow = computeScatter([3, 47000], [12, 88], 120, 40, { thin: true })
    expect(wide.xTicks.map((t) => t.label)).toContain('10,000')
    expect(narrow.xTicks.length).toBeLessThan(wide.xTicks.length)
    expect(narrow.yTicks.length).toBeLessThan(wide.yTicks.length)
    for (let i = 1; i < narrow.xTicks.length; i++)
      expect(narrow.xTicks[i].position - narrow.xTicks[i - 1].position).toBeGreaterThanOrEqual(54)
  })

  it('has no numbers without points', () => {
    const { points, xTicks } = computeScatter([], [], 100, 100)
    expect(points).toEqual([])
    expect(xTicks.every((t) => t.label === '')).toBe(true)
  })
})

describe('computePie', () => {
  it('leaves room between slices, and none around the only one', () => {
    const [half] = computePie([1, 1], 220, 220).slices
    expect(half).toBe(arcPath(110, 110, 100, -Math.PI / 2, Math.PI / 2, 2))
    const [all] = computePie([5], 220, 220).slices
    expect(all.match(/A/g)).toHaveLength(2)
  })

  it('knows the middle of each slice', () => {
    const [right, left] = computePie([1, 1], 220, 220).centers
    expect(right.x).toBeCloseTo(175)
    expect(right.y).toBeCloseTo(110)
    expect(left.x).toBeCloseTo(45)
  })

  it('takes nothing for values below zero', () => {
    const { slices, empty } = computePie([-4, 3], 220, 220)
    expect(slices[0]).toBe('')
    expect(slices[1].match(/A/g)).toHaveLength(2)
    expect(empty).toBe(false)
  })

  it('is empty when nothing is above zero', () => {
    expect(computePie([], 220, 220)).toMatchObject({ slices: [], empty: true })
    expect(computePie([0, 0], 220, 220)).toMatchObject({ slices: ['', ''], empty: true })
  })

  it('is a ring with a hole, whose slices have their middle in the ring', () => {
    const { slices, centers, whole } = computePie([1, 1], 220, 220, 50)
    expect(slices[0]).toBe(arcPath(110, 110, 100, -Math.PI / 2, Math.PI / 2, 2, 50))
    expect(centers[0].x).toBeCloseTo(185)
    expect(centers[1].x).toBeCloseTo(35)
    expect(whole).toBe(arcPath(110, 110, 100, 0, Math.PI * 2, 0, 50))
    expect(computePie([5], 220, 220, 50).slices[0].match(/A/g)).toHaveLength(4)
  })

  it('has a whole disc or ring to show when it is empty', () => {
    expect(computePie([], 220, 220).whole.match(/A/g)).toHaveLength(2)
    expect(computePie([], 220, 220, 50).whole.match(/A/g)).toHaveLength(4)
  })

  it('draws nothing around a hole that is as big as the pie', () => {
    expect(computePie([1, 2], 220, 220, 100)).toMatchObject({ slices: ['', ''], whole: '' })
    expect(computePie([1, 2], 220, 220, 99).slices[0]).not.toBe('')
  })

  it('is a whole pie with a hole of nothing or less', () => {
    expect(computePie([1, 2], 220, 220, 0)).toEqual(computePie([1, 2], 220, 220))
    expect(computePie([1, 2], 220, 220, -5)).toEqual(computePie([1, 2], 220, 220))
  })

  it('keeps the shape of a ring that is drawn smaller than it was meant to be', () => {
    const small = computePie([1, 1], 120, 120, 90, { width: 220, height: 220 })
    expect(small.slices[0]).toBe(arcPath(60, 60, 50, -Math.PI / 2, Math.PI / 2, 2, 45))
  })

  it('never repeats a colour among the first fifteen', () => {
    const looks = Array.from({ length: 15 }, (_, i) => `${SERIES_COLORS[i % 5]} ${seriesOpacity(i)}`)
    expect(new Set(looks).size).toBe(15)
  })
})

describe('arcPath with a gap', () => {
  const numbers = (d: string) => d.match(/-?\d+(\.\d+)?(e-?\d+)?/g)!.map(Number)

  it('moves both sides of a slice in by half of it', () => {
    const [x, y] = numbers(arcPath(0, 0, 100, 0, Math.PI / 2, 2))
    expect(y).toBeCloseTo(1)
    expect(Math.hypot(x, y)).toBeCloseTo(100)
    expect(arcPath(0, 0, 100, 0, Math.PI / 2, 2)).toContain('L1,1Z')
  })

  it('is as wide between the slices of a ring at the hole as at the rim', () => {
    const drawn = numbers(arcPath(0, 0, 100, 0, Math.PI, 2, 50))
    // The point it starts from, the arc of seven numbers, and the point on the hole.
    const [x, y] = drawn.slice(9, 11)
    expect(drawn[1]).toBeCloseTo(1)
    expect(y).toBeCloseTo(1)
    expect(Math.hypot(x, y)).toBeCloseTo(50)
  })

  it('has no hole in a slice whose sides meet farther out', () => {
    const slice = (hole?: number) => arcPath(0, 0, 100, 0, 0.1, 2, hole)
    expect(slice(10)).toBe(slice())
    expect(slice(30)).not.toBe(slice())
  })

  it('does not take from a slice that is hardly there', () => {
    expect(arcPath(0, 0, 100, 0, 0.01, 2)).toBe(arcPath(0, 0, 100, 0, 0.01))
  })
})
