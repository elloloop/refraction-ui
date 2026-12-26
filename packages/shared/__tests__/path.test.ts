import { describe, expect, it } from 'vitest'
import { isWithinPath } from '../src/index'

describe('isWithinPath', () => {
  it.each([
    ['/docs', '/docs'],
    ['/docs/install', '/docs'],
    ['/docs/', '/docs'],
    ['/docs', '/docs/'],
    ['/docs?tab=2', '/docs'],
    ['/docs#top', '/docs'],
    ['/', '/'],
    ['/?tab=2', '/'],
    ['/docs?tab=2', '/docs?tab=2'],
  ])('%s is within %s', (path, href) => expect(isWithinPath(path, href)).toBe(true))

  it.each([
    ['/documents', '/doc'],
    ['/docs', '/'],
    ['/docs', '/docs/install'],
    ['/docs', ''],
    ['/docs', '#top'],
    ['/docs', 'https://example.com/docs'],
  ])('%s is not within %s', (path, href) => expect(isWithinPath(path, href)).toBe(false))
})
