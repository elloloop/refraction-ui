import { expect, it } from 'vitest'
import { createNavbar } from '../src/index'

it('marks a link for its page and the pages below it, not for a longer name', () => {
  expect(createNavbar({ currentPath: '/doc/install' }).isActive('/doc')).toBe(true)
  expect(createNavbar({ currentPath: '/documents' }).isActive('/doc')).toBe(false)
})
