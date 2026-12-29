// @vitest-environment jsdom
import { describe, it, expect } from 'vitest'
import {
  barMark,
  chartMarks,
  describeMarks,
  formatChartValue,
  markAt,
  markAttributes,
  markText,
  nextMark,
  readMark,
  tooltipBox,
  type ChartMark,
} from '../src/index.js'

const mark = (x: number, y: number, rest: Partial<ChartMark> = {}): ChartMark => ({ x, y, reachX: 4, reachY: 4, value: '1', ...rest })

const drawn = (marks: ChartMark[]) => {
  const chart = document.createElement('div')
  for (const one of marks) {
    const element = chart.appendChild(document.createElement('i'))
    element.setAttribute('fill', 'teal')
    for (const [name, value] of Object.entries(markAttributes(one))) if (value !== undefined) element.setAttribute(name, value)
  }
  return chart
}

describe('formatChartValue', () => {
  it.each([
    [1200, '1,200'],
    [3.14159, '3.14'],
    [0.0042, '0.0042'],
    [-0.12345, '-0.123'],
    [0, '0'],
    [NaN, '—'],
  ])('%s is %s', (value, text) => expect(formatChartValue(value)).toBe(text))
})

describe('a mark', () => {
  it('is read as it was written', () => {
    const [element] = chartMarks(drawn([mark(10.123, 20, { name: 'Costs', label: 'March', value: '1,200' })]))
    expect(readMark(element)).toEqual({
      x: 10.12,
      y: 20,
      reachX: 4,
      reachY: 4,
      name: 'Costs',
      label: 'March',
      value: '1,200',
      fill: 'teal',
      fillOpacity: undefined,
    })
  })

  it('stands at the free end of its bar, also below zero', () => {
    const text = { label: 'May', value: '3' }
    expect(barMark({ x: 10, y: 20, width: 30, height: 40, below: false }, 60, text)).toMatchObject({ x: 25, y: 20 })
    expect(barMark({ x: 10, y: 20, width: 30, height: 40, below: true }, 60, text)).toMatchObject({ x: 25, y: 60 })
  })

  it('is said with its series and its label', () => {
    expect(markText({ name: 'Costs', label: 'March', value: '1,200' })).toBe('Costs, March: 1,200')
    expect(markText({ value: '7' })).toBe('7')
  })
})

describe('describeMarks', () => {
  const months = (count: number) => Array.from({ length: count }, (_, i) => ({ label: `M${i}`, value: `${i}` }))

  it('says every value', () => {
    expect(describeMarks(months(2), (one) => one)).toBe('M0: 0; M1: 1')
    expect(describeMarks([], (one) => one)).toBe('')
  })

  it('ends after fifty', () => {
    const description = describeMarks(months(80), (one) => one)
    expect(description).toContain('M49: 49; …')
    expect(description).not.toContain('M50')
  })
})

describe('markAt', () => {
  it('finds a bar from anywhere above it, and nothing far beside it', () => {
    const marks = chartMarks(drawn([mark(20, 90, { reachX: 10, reachY: 100 }), mark(100, 10, { reachX: 10, reachY: 100 })]))
    expect(markAt(marks, null, 24, 5)).toBe(0)
    expect(markAt(marks, null, 92, 80)).toBe(1)
    expect(markAt(marks, null, 60, 50)).toBeNull()
  })

  it('finds the nearest of two points', () => {
    const marks = chartMarks(drawn([mark(20, 20), mark(30, 20)]))
    expect(markAt(marks, null, 24, 20)).toBe(0)
    expect(markAt(marks, null, 27, 20)).toBe(1)
  })

  it('takes the mark under the pointer first', () => {
    const marks = chartMarks(drawn([mark(20, 20), mark(300, 300)]))
    expect(markAt(marks, marks[1], 20, 20)).toBe(1)
  })
})

describe('nextMark', () => {
  it('goes through the marks and stops at the ends', () => {
    expect(nextMark(null, 'ArrowRight', 3)).toBe(0)
    expect(nextMark(null, 'ArrowLeft', 3)).toBe(2)
    expect(nextMark(2, 'ArrowRight', 3)).toBe(2)
    expect(nextMark(0, 'ArrowLeft', 3)).toBe(0)
    expect(nextMark(1, 'Home', 3)).toBe(0)
    expect(nextMark(1, 'End', 3)).toBe(2)
    expect(nextMark(1, 'Escape', 3)).toBeNull()
    expect(nextMark(1, 'a', 3)).toBe(1)
    expect(nextMark(null, 'ArrowRight', 0)).toBeNull()
  })
})

describe('tooltipBox', () => {
  const size = { width: 300, height: 200 }
  const margin = { left: 20, top: 10 }

  it('is beside the mark, where there is more room, and inside the chart', () => {
    const left = tooltipBox(mark(30, 100, { reachX: 10 }), size, margin)
    expect(left).toMatchObject({ before: false, x: 68, width: 232 })
    const right = tooltipBox(mark(230, 100, { reachX: 10 }), size, margin)
    expect(right).toMatchObject({ before: true, x: 0, width: 232 })
  })

  it('is in the middle of the mark at the height it has', () => {
    const box = tooltipBox(mark(30, 100), size, margin, 40)
    expect([box.y, box.height]).toEqual([90, 40])
  })

  it('never goes over the top or the bottom', () => {
    expect(tooltipBox(mark(30, 0), size, margin).y).toBe(0)
    const low = tooltipBox(mark(30, 190), size, margin)
    expect(low.y + low.height).toBe(200)
  })
})
