import { describe, expect, it } from 'vitest'
import { areaFade } from '../src/area-fade.js'

describe('areaFade', () => {
  it('is clear at zero and solid where the line is furthest from it', () => {
    expect(areaFade(100, [20, 60])).toEqual([{ offset: '0%', solid: true }, { offset: '100%', solid: false }])
    expect(areaFade(0, [20, 60])).toEqual([{ offset: '0%', solid: false }, { offset: '100%', solid: true }])
  })

  it('is solid at both ends of a line that goes through zero', () => {
    expect(areaFade(25, [0, 100])).toEqual([
      { offset: '0%', solid: true },
      { offset: '25%', solid: false },
      { offset: '100%', solid: true },
    ])
  })

  it('holds for a line that lies on zero', () => {
    expect(areaFade(50, [50, 50])).toEqual([{ offset: '0%', solid: true }, { offset: '100%', solid: false }])
    expect(areaFade(50, [])).toHaveLength(2)
  })
})
