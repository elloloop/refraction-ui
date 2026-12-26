import { expect, it } from 'vitest'
import { createBottomNav } from '../src/index'

it('marks a link for its page and the pages below it, not for a longer name', () => {
  expect(createBottomNav({ currentPath: '/doc/install' }).isActive('/doc')).toBe(true)
  expect(createBottomNav({ currentPath: '/documents' }).isActive('/doc')).toBe(false)
})
