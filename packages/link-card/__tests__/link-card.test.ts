import { describe, it, expect } from 'vitest'
import { createLinkCard } from '../src/index.js'

describe('link-card core — data-slot contract', () => {
  it('exposes the link-card data-slot', () => {
    expect(createLinkCard()).toEqual({
      dataAttributes: { 'data-slot': 'link-card' },
    })
  })
})

describe('a disabled link card', () => {
  it('is still a link to a screen reader, and says that it cannot be followed', () => {
    expect(createLinkCard({ disabled: true }).ariaProps).toEqual({ role: 'link', 'aria-disabled': true })
    expect(createLinkCard().ariaProps).toBeUndefined()
  })
})
