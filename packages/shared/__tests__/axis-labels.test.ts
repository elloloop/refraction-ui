import { describe, expect, it } from 'vitest'
import { axisTextWidth, fittingLabels } from '../src/axis-labels.js'

/** Labels of `width` px, `step` px from one to the next. */
const row = (count: number, step: number, width: number) =>
  Array.from({ length: count }, (_, i) => ({ start: i * step - width / 2, end: i * step + width / 2 }))

describe('axisTextWidth', () => {
  it('takes more for characters that are as wide as they are high', () => {
    expect(axisTextWidth('')).toBe(0)
    expect(axisTextWidth('Jan')).toBe(21)
    expect(axisTextWidth('四半期')).toBe(36)
  })
})

describe('fittingLabels', () => {
  it('keeps all that have room', () => {
    expect(fittingLabels(row(4, 40, 28), 12)).toEqual([0, 1, 2, 3])
    expect(fittingLabels([])).toEqual([])
    expect(fittingLabels(row(1, 40, 90), 12)).toEqual([0])
  })

  it('leaves out as few as it must, counted back from the last', () => {
    expect(fittingLabels(row(4, 40, 29), 12)).toEqual([1, 3])
    expect(fittingLabels(row(6, 20, 40), 12)).toEqual([2, 5])
  })

  it('goes by the labels that meet, not by the longest one', () => {
    const labels = row(4, 40, 20)
    labels[0] = { start: 0, end: 50 }
    expect(fittingLabels(labels, 12)).toEqual([1, 3])
    labels[0] = { start: 0, end: 15 }
    expect(fittingLabels(labels, 12)).toEqual([0, 1, 2, 3])
  })

  it('goes up an axis as well as along it', () => {
    expect(fittingLabels(row(4, -12, 16))).toEqual([1, 3])
    expect(fittingLabels(row(4, -16, 16))).toEqual([0, 1, 2, 3])
  })
})
