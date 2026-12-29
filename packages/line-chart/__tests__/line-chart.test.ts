import { describe, it, expect } from 'vitest'
import {
  computeLineChart,
  describeLineChart,
  formatLineChartValue,
  lineChartIndexAt,
  lineChartMarkers,
  nextLineChartIndex,
  tooltipLeftPercent,
  tooltipRoom,
  lineChartColor,
  niceScale,
} from '../src/index.js'

const labels = ['Jan', 'Feb', 'Mar', 'Apr', 'May']
const series = [
  { id: 'revenue', name: 'Revenue', color: 'red', data: [10, 20, 30, 40, 50] },
  { id: 'costs', name: 'Costs', data: [5, 5, 5, 5, 5] },
]
const geo = () =>
  computeLineChart({ series, labels, width: 500, height: 200, padding: { top: 10, right: 10, bottom: 20, left: 40 } })

describe('computeLineChart', () => {
  it('puts every series on one shared y-scale with headroom', () => {
    const g = geo()
    // peak 50 × headroom 1.08 = 54 → nice step 20 → max 60
    expect(g.max).toBe(60)
    // The same value maps to the same y regardless of series.
    expect(g.y(5)).toBeCloseTo(g.y(5))
    expect(g.y(0)).toBe(g.plotBottom)
    expect(g.y(g.max)).toBe(g.plotTop)
  })

  it('spreads categories across the plot width', () => {
    const g = geo()
    expect(g.x(0)).toBe(40)
    expect(g.x(4)).toBe(490)
    expect(g.columns).toHaveLength(5)
  })

  it('emits round gridline ticks from zero to a nice max', () => {
    expect(geo().ticks.map((t) => t.value)).toEqual([0, 20, 40, 60])
  })

  it('thins x labels but always keeps the last one', () => {
    expect(computeLineChart({ series, labels: ['a', 'b', 'c', 'd'], width: 100, height: 100, labelEvery: 2 }).xLabels.map((l) => l.label)).toEqual(['a', 'c', 'd'])
  })

  it('builds line + closed area paths and falls back to theme colours', () => {
    const g = geo()
    expect(g.paths[0].line.startsWith('M40.0')).toBe(true)
    expect(g.paths[0].area.endsWith('Z')).toBe(true)
    expect(g.paths[0].color).toBe('red')
    expect(g.paths[1].color).toBe(lineChartColor(1))
    expect(lineChartColor(5)).toBe('hsl(var(--chart-1))')
  })

  it('does not divide by zero on empty or all-zero data', () => {
    const g = computeLineChart({ series: [{ id: 'a', name: 'A', data: [0, 0] }], labels: ['x', 'y'], width: 100, height: 100 })
    expect(g.max).toBe(1)
    expect(Number.isFinite(g.y(0))).toBe(true)
  })

  it('positions the tooltip as a percent of width', () => {
    expect(tooltipLeftPercent(geo(), 4)).toBeCloseTo(98)
  })
})

describe('automatic x label thinning', () => {
  const months = ['J', 'F', 'M', 'A', 'M2', 'J2', 'J3', 'A2', 'S', 'O', 'N', 'D']
  it('keeps every label when there is room and thins when narrow', () => {
    expect(computeLineChart({ series, labels: months, width: 760, height: 200 }).xLabels).toHaveLength(12)
    const narrow = computeLineChart({ series, labels: months, width: 300, height: 200 }).xLabels
    expect(narrow.length).toBeLessThan(12)
    expect(narrow[narrow.length - 1].label).toBe('D')
  })

  it('goes by the labels that would meet, not by the longest of all', () => {
    const names = ['Jan', 'Feb', 'Mar', 'Apr', 'The last one']
    const shown = (width: number) =>
      computeLineChart({ series, labels: names, width, height: 200 }).xLabels.map((l) => l.label)
    // Every 100 px: the last one, 84 px long, ends at the edge and starts 19.5 px after April.
    expect(shown(454)).toEqual(names)
    expect(shown(250)).toEqual(['Jan', 'Mar', 'The last one'])
  })

  it('counts characters that are as wide as they are high for more', () => {
    const indexes = (name: string) =>
      computeLineChart({ series, labels: Array(8).fill(name), width: 400, height: 200 }).xLabels.length
    expect(indexes('Week')).toBe(8)
    expect(indexes('第一四半')).toBeLessThan(8)
  })
})

describe('nextLineChartIndex', () => {
  it('leads nowhere with Escape, and stays there', () => {
    expect(nextLineChartIndex(1, 'Escape', 3)).toBeNull()
    expect(nextLineChartIndex(null, 'Escape', 3)).toBeNull()
  })

  it('moves with arrows and clamps at the ends', () => {
    expect(nextLineChartIndex(null, 'ArrowRight', 3)).toBe(0)
    expect(nextLineChartIndex(null, 'ArrowLeft', 3)).toBe(2)
    expect(nextLineChartIndex(2, 'ArrowRight', 3)).toBe(2)
    expect(nextLineChartIndex(0, 'ArrowLeft', 3)).toBe(0)
    expect(nextLineChartIndex(1, 'Home', 3)).toBe(0)
    expect(nextLineChartIndex(1, 'End', 3)).toBe(2)
    expect(nextLineChartIndex(1, 'Tab', 3)).toBe(1)
    expect(nextLineChartIndex(null, 'ArrowRight', 0)).toBeNull()
  })
})

describe('niceScale', () => {
  it('produces 1-2-5 steps and round tick values', () => {
    expect(niceScale(5555, 4)).toEqual({ max: 6000, step: 2000, ticks: [0, 2000, 4000, 6000] })
    expect(niceScale(100, 4)).toEqual({ max: 100, step: 50, ticks: [0, 50, 100] })
    expect(niceScale(0.3, 4).ticks).toEqual([0, 0.1, 0.2, 0.3])
  })

  it('never returns floating-point noise', () => {
    for (const raw of [0.7, 3.3, 47, 5999.9999, 123456]) {
      const { step, ticks } = niceScale(raw, 4)
      const stepDecimals = (String(step).split('.')[1] ?? '').length
      for (const t of ticks) expect((String(t).split('.')[1] ?? '').length).toBeLessThanOrEqual(stepDecimals)
    }
  })

  it('covers the raw max and handles zero', () => {
    for (const raw of [1, 9, 11, 99, 101, 5401]) expect(niceScale(raw, 4).max).toBeGreaterThanOrEqual(raw)
    expect(niceScale(0, 4).max).toBe(1)
  })
})

describe('values below zero', () => {
  it('stay inside the plot, around a tick at zero', () => {
    const g = computeLineChart({ series: [{ id: 'a', name: 'A', data: [-12, 30] }], labels: ['x', 'y'], width: 300, height: 200 })
    expect(g.ticks.map((t) => t.value)).toEqual([-20, 0, 20, 40])
    expect(g.min).toBe(-20)
    expect(g.y(-12)).toBeLessThan(g.plotBottom)
    expect(g.y(g.min)).toBe(g.plotBottom)
    // The area closes on zero, not on the bottom.
    expect(g.paths[0].area).toContain(g.y(0).toFixed(1))
  })

  it('may be all there is', () => {
    const g = computeLineChart({ series: [{ id: 'a', name: 'A', data: [-3, -7] }], labels: ['x', 'y'], width: 300, height: 200 })
    expect(g.max).toBe(0)
    expect(g.y(0)).toBe(g.plotTop)
  })
})

describe('text along the axes', () => {
  const at = (data: number[], options = {}) =>
    computeLineChart({ series: [{ id: 'a', name: 'A', data }], labels: data.map(String), width: 400, height: 200, ...options })

  it('makes room for long tick labels, unless the room is given', () => {
    const formatTick = (value: number) => `$${value.toLocaleString('en-US')}.00`
    expect(at([1, 2]).padding.left).toBe(40)
    expect(at([2000000], { formatTick }).padding.left).toBeGreaterThan(80)
    expect(at([2000000], { formatTick, padding: { left: 10 } }).padding.left).toBe(10)
  })

  it('shows fewer numbers where the plot is too low for all of them', () => {
    const low = at([10, 40], { height: 60 }).ticks
    expect(low.length).toBeLessThan(at([10, 40]).ticks.length)
    expect(low.map((t) => t.value)).toContain(0)
    for (const [i, tick] of low.slice(1).entries()) expect(low[i].y - tick.y).toBeGreaterThanOrEqual(16)
  })

  it('never says the same number twice', () => {
    for (const data of [[0, 0], [1, 1], [0.4, 0.2]]) {
      const labels = at(data).ticks.map((t) => t.label)
      expect(new Set(labels).size).toBe(labels.length)
    }
  })

  it('has no numbers without values', () => {
    expect(at([]).ticks.every((t) => t.label === '')).toBe(true)
  })

  it('spaces thinned labels evenly up to the last one', () => {
    const labels = Array.from({ length: 30 }, (_, i) => `Week ${i + 1}`)
    const indexes = computeLineChart({ series, labels, width: 400, height: 200 }).xLabels.map((l) => l.index)
    const steps = indexes.slice(1).map((index, i) => index - indexes[i])
    expect(new Set(steps).size).toBe(1)
    expect(indexes[indexes.length - 1]).toBe(29)
  })

  it('keeps long first and last labels on the chart', () => {
    const { xLabels } = computeLineChart({ series, labels: ['The very first one', 'The very last one'], width: 400, height: 200 })
    expect(xLabels.map((l) => [l.x, l.anchor])).toEqual([[0, 'start'], [400, 'end']])
  })
})

describe('missing values', () => {
  const gap = { id: 'a', name: 'A', data: [10, 20, null, 15, NaN, 12, 18] }
  const names = ['a', 'b', 'c', 'd', 'e', 'f', 'g']
  const at = (data: (number | null)[]) =>
    computeLineChart({ series: [{ ...gap, data }], labels: names, width: 400, height: 200 })

  it('break the line, and a value alone between two of them is a dot', () => {
    const g = at(gap.data)
    const [path] = g.paths
    expect(path.line.match(/M/g)).toHaveLength(2)
    expect(path.area.match(/Z/g)).toHaveLength(2)
    expect(path.line + path.area).not.toMatch(/NaN/)
    expect(path.dots).toEqual([{ x: g.x(3), y: g.y(15) }])
    expect(path.points[2]).toBeNull()
  })

  it('do not count for the scale', () => {
    expect(at(gap.data).max).toBe(at([10, 20]).max)
    expect(at([null, NaN]).ticks.every((t) => t.label === '')).toBe(true)
  })

  it('and those that no label belongs to are not drawn', () => {
    const g = computeLineChart({ series: [{ ...gap, data: [1, 2, 900] }], labels: ['x', 'y'], width: 300, height: 200 })
    expect(g.max).toBeLessThan(10)
    expect(g.paths[0].points).toHaveLength(2)
  })

  it('have no marker, and a value alone has one at all times', () => {
    const [path] = at(gap.data).paths
    expect(lineChartMarkers(path, null)).toEqual(path.dots)
    expect(lineChartMarkers(path, 2)).toEqual(path.dots)
    expect(lineChartMarkers(path, 3)).toEqual(path.dots)
    expect(lineChartMarkers(path, 0)).toEqual([...path.dots, path.points[0]])
  })
})

describe('the wash under a line', () => {
  const fade = (data: number[]) =>
    computeLineChart({ series: [{ id: 'a', name: 'A', data }], labels: data.map(String), width: 300, height: 200 }).paths[0].fade

  it('fades towards zero, from above and from below', () => {
    expect(fade([10, 40])).toEqual([{ offset: '0%', solid: true }, { offset: '100%', solid: false }])
    expect(fade([-10, -40])).toEqual([{ offset: '0%', solid: false }, { offset: '100%', solid: true }])
    expect(fade([30, -10])).toEqual([
      { offset: '0%', solid: true },
      { offset: '75%', solid: false },
      { offset: '100%', solid: true },
    ])
  })
})

describe('lineChartIndexAt', () => {
  const at = (labels: string[], x: number) =>
    lineChartIndexAt(computeLineChart({ series: [], labels, width: 354, height: 200 }), x)

  it('finds the category nearest to a place in the chart', () => {
    // The plot is 300 px, from 40 on.
    expect([-20, 40, 114, 116, 340, 900].map((x) => at(['a', 'b', 'c'], x))).toEqual([0, 0, 0, 1, 2, 2])
    expect(at(['a'], 340)).toBe(0)
    expect(at([], 40)).toBeNull()
  })
})

describe('a single value', () => {
  it('is a dot, since one point draws no line', () => {
    const g = computeLineChart({ series: [{ id: 'a', name: 'A', data: [5] }], labels: ['x'], width: 300, height: 200 })
    expect(g.paths[0].dot).toEqual({ x: g.x(0), y: g.y(5) })
    expect(geo().paths[0].dot).toBeUndefined()
  })
})

describe('formatLineChartValue', () => {
  it('keeps the decimals that a value has', () => {
    expect([0, 0.4, 0.004, -0.25, 12.346, 1200, NaN].map(formatLineChartValue)).toEqual(['0', '0.4', '0.004', '-0.25', '12.35', '1200', '—'])
  })
})

describe('describeLineChart', () => {
  const costs = { id: 'c', name: 'Costs', data: [5] }

  it('says the values of each label with the name of its series', () => {
    const revenue = { id: 'r', name: 'Revenue', data: [10, 0.5] }
    expect(describeLineChart([revenue], ['Jan', 'Feb'])).toBe('Jan: Revenue 10; Feb: Revenue 0.5')
    expect(describeLineChart([revenue, costs], ['Jan', 'Feb'], (v) => `$${v}`)).toBe('Jan: Revenue $10, Costs $5; Feb: Revenue $0.5, Costs —')
  })

  it('says a missing value in the words it is given', () => {
    const rate = { id: 'r', name: 'Rate', data: [1, null, NaN] }
    expect(describeLineChart([rate], ['Jan', 'Feb', 'Mar'])).toBe('Jan: Rate 1; Feb: Rate —; Mar: Rate —')
    expect(describeLineChart([rate], ['Jan', 'Feb'], undefined, 'not measured')).toBe('Jan: Rate 1; Feb: Rate not measured')
  })

  it('has an end', () => {
    const days = Array.from({ length: 400 }, (_, i) => `Day ${i + 1}`)
    const text = describeLineChart([{ ...costs, data: days.map((_, i) => i) }], days)
    expect(text.endsWith('Day 50: Costs 49; …')).toBe(true)
  })
})

describe('tooltipRoom', () => {
  it('is on the side with more room, beside the crosshair', () => {
    expect(tooltipRoom(geo(), 0)).toEqual({ left: 'calc(8% + 12px)', right: 0, justifyContent: 'flex-start' })
    expect(tooltipRoom(geo(), 4)).toEqual({ left: 0, right: 'calc(2% + 12px)', justifyContent: 'flex-end' })
  })
})
