import { describe, it, expect } from 'vitest'
import {
  pageHeaderActionsClass,
  pageHeaderClass,
  pageHeaderDescriptionClass,
  pageHeaderKickerClass,
  pageHeaderTextClass,
  pageHeaderTitleClass,
  pageHeaderTokens,
} from '../src/page-header.styles.js'

const classes = [
  pageHeaderClass,
  pageHeaderTextClass,
  pageHeaderKickerClass,
  pageHeaderTitleClass,
  pageHeaderDescriptionClass,
  pageHeaderActionsClass,
].join(' ')

describe('pageHeaderTokens', () => {
  it.each(Object.entries(pageHeaderTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-page-header-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })
})

describe('pageHeaderTitleClass', () => {
  it('takes the line height of the headings of the theme', () => {
    expect(pageHeaderTitleClass).toContain('leading-[var(--heading-line-height,1.2)]')
  })
})

describe('pageHeaderTextClass', () => {
  it('puts a title alone level with the actions beside it', () => {
    expect(pageHeaderTextClass).toContain('[&:has(>:only-child)]:self-center')
  })
})
