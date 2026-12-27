import { describe, expect, it } from 'vitest'
import { createTurns } from './turns'

describe('createTurns', () => {
  it('lets as many go as it may, and the next one when a turn is given back', () => {
    const take = createTurns(2)
    const started: string[] = []
    const first = take(() => started.push('first'))
    take(() => started.push('second'))
    take(() => started.push('third'))
    expect(started).toEqual(['first', 'second'])

    first()
    expect(started).toEqual(['first', 'second', 'third'])
  })

  it('takes back a request whose turn has not come', () => {
    const take = createTurns(1)
    const started: string[] = []
    const first = take(() => started.push('first'))
    const second = take(() => started.push('second'))
    take(() => started.push('third'))
    second()
    first()
    expect(started).toEqual(['first', 'third'])
  })

  it('gives a turn back once, however often it is told', () => {
    const take = createTurns(1)
    const started: string[] = []
    const first = take(() => started.push('first'))
    take(() => started.push('second'))
    take(() => started.push('third'))
    first()
    first()
    expect(started).toEqual(['first', 'second'])
  })
})
