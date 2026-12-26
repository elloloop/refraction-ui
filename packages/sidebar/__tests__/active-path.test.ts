import { expect, it } from 'vitest'
import { createSidebar } from '../src/index'

it('marks a link for its page and the pages below it, not for a longer name', () => {
  expect(createSidebar({ currentPath: '/doc/install' }).isActive('/doc')).toBe(true)
  expect(createSidebar({ currentPath: '/documents' }).isActive('/doc')).toBe(false)
})
