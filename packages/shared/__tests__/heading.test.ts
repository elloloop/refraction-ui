import { describe, it, expect } from 'vitest'
import { headingTag } from '../src/index.js'

describe('headingTag', () => {
  it('names the element of a level', () => {
    expect([1, 2, 3, 4, 5, 6].map(headingTag)).toEqual(['h1', 'h2', 'h3', 'h4', 'h5', 'h6'])
  })

  it('keeps to the levels there are', () => {
    expect([-1, 0, 2.4, 9].map(headingTag)).toEqual(['h1', 'h1', 'h2', 'h6'])
  })
})
