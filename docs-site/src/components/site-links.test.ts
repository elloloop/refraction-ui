import { describe, expect, it } from 'vitest'
import { guideIdOf, isScreenAlone } from './site-links'

describe('the pages of the layouts', () => {
  it.each([
    ['/layouts/', undefined, false],
    ['/layouts/data-list/', 'data-list', false],
    ['/layouts/data-list', 'data-list', false],
    ['/layouts/data-list/view/', undefined, true],
    ['/layouts/data-list/view', undefined, true],
    ['/components/data-table/', undefined, false],
  ])('%s', (pathname, guide, alone) => {
    expect(guideIdOf(pathname)).toBe(guide)
    expect(isScreenAlone(pathname)).toBe(alone)
  })
})
