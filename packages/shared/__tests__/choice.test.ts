import { describe, expect, it } from 'vitest'
import { nextChoice } from '../src/index'

const arrows = ['ArrowRight', 'ArrowLeft', 'ArrowDown', 'ArrowUp']

describe('nextChoice', () => {
  it('goes to the next and the one before, around the ends', () => {
    expect(arrows.map((key) => nextChoice(key, 0, 3))).toEqual([1, 2, 1, 2])
    expect(arrows.map((key) => nextChoice(key, 2, 3))).toEqual([0, 1, 0, 1])
  })

  it('moves the way an arrow points where text runs right to left', () => {
    expect(arrows.map((key) => nextChoice(key, 1, 4, { rtl: true }))).toEqual([0, 2, 2, 0])
  })

  it('stays at the ends of a scale, on which up is more', () => {
    const scale = { wrap: false, upIsMore: true }
    expect(arrows.map((key) => nextChoice(key, 0, 3, scale))).toEqual([1, 0, 0, 1])
    expect(arrows.map((key) => nextChoice(key, 2, 3, scale))).toEqual([2, 1, 1, 2])
  })

  it('jumps to the ends with Home and End', () => {
    expect(nextChoice('Home', 2, 4)).toBe(0)
    expect(nextChoice('End', 1, 4)).toBe(3)
  })

  it('has nothing to say about another key, or an empty group', () => {
    expect(nextChoice('a', 1, 4)).toBeUndefined()
    expect(nextChoice('ArrowDown', -1, 0)).toBeUndefined()
  })
})
