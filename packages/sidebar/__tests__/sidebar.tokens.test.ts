import { describe, it, expect } from 'vitest'
import {
  sidebarBodyClass,
  sidebarHeadingClass,
  sidebarIconClass,
  sidebarItemVariants,
  sidebarListClass,
  sidebarParentItemClass,
  sidebarSublistClass,
  sidebarToggleIconClass,
  sidebarToggleVariants,
  sidebarTokens,
  sidebarVariants,
} from '../src/sidebar.styles.js'

const classes = [
  sidebarVariants({ collapsed: 'true' }),
  sidebarVariants({ collapsed: 'false' }),
  sidebarBodyClass,
  sidebarHeadingClass,
  sidebarListClass,
  sidebarItemVariants({ active: 'true' }),
  sidebarItemVariants({ active: 'false', collapsed: 'true' }),
  sidebarIconClass,
  sidebarParentItemClass,
  sidebarSublistClass,
  sidebarToggleIconClass,
  sidebarToggleVariants({ active: 'true' }),
  sidebarToggleVariants({ active: 'false' }),
].join(' ')

describe('sidebarTokens', () => {
  it.each(Object.entries(sidebarTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-(sidebar|nav)-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })

  it('uses the tracking-wider token on section headings instead of a raw value', () => {
    expect(sidebarHeadingClass).toContain('tracking-wider')
    expect(sidebarHeadingClass).not.toContain('tracking-[0.05em]')
  })
})
