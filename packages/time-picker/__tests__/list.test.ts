import { describe, expect, it } from 'vitest'
import { computeTimePickerListPlacement } from '../src/index.js'

describe('computeTimePickerListPlacement', () => {
  it('goes under the field while it fits', () => {
    expect(computeTimePickerListPlacement({ top: 100, bottom: 140 }, 240, 600)).toEqual({ side: 'bottom', room: 448 })
  })

  it('goes above it when only there is room', () => {
    expect(computeTimePickerListPlacement({ top: 500, bottom: 540 }, 240, 600)).toEqual({ side: 'top', room: 488 })
  })

  it('stays below with what room there is when above has less', () => {
    expect(computeTimePickerListPlacement({ top: 60, bottom: 100 }, 240, 300)).toEqual({ side: 'bottom', room: 188 })
  })

  it('never has less than no room', () => {
    expect(computeTimePickerListPlacement({ top: -80, bottom: 700 }, 240, 300).room).toBe(0)
  })
})
