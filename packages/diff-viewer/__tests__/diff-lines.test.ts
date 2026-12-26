import { describe, it, expect } from 'vitest'
import { computeDiffLines, pairDiffLines } from '../src/index.js'

const brief = (original: string, modified: string) =>
  computeDiffLines(original, modified).map(({ type, content }) => `${{ same: ' ', add: '+', del: '-' }[type]}${content}`)

describe('computeDiffLines', () => {
  it('names what was deleted before what replaced it', () => {
    expect(brief('a\nb\nc\n', 'a\nB\nc\n')).toEqual([' a', '-b', '+B', ' c'])
  })

  it('counts the lines of each side on their own', () => {
    expect(computeDiffLines('a\nb', 'x\na\nb')).toEqual([
      { type: 'add', modifiedNumber: 1, content: 'x' },
      { type: 'same', originalNumber: 1, modifiedNumber: 2, content: 'a' },
      { type: 'same', originalNumber: 2, modifiedNumber: 3, content: 'b' },
    ])
  })

  it('draws no empty line for a final newline, and none for no text', () => {
    expect(brief('a\n', 'a')).toEqual([' a'])
    expect(brief('', 'a\n')).toEqual(['+a'])
    expect(brief('', '')).toEqual([])
  })

  it('keeps empty lines within a text', () => {
    expect(brief('a\n\nb', 'a\n\nc')).toEqual([' a', ' ', '-b', '+c'])
  })
})

describe('pairDiffLines', () => {
  it('sets replaced lines level and leaves a gap where one side has fewer', () => {
    const rows = pairDiffLines(computeDiffLines('a\nb\nc', 'a\nB\nB2\nc'))
    expect(rows.map(({ original, modified }) => [original?.content, modified?.content])).toEqual([
      ['a', 'a'],
      ['b', 'B'],
      [undefined, 'B2'],
      ['c', 'c'],
    ])
  })
})
