import { describe, it, expect } from 'vitest'
import * as linkCard from '../src/index.js'

const { linkCardTokens, linkCardVariants } = linkCard
const classes = linkCardVariants()
const everyClass = [
  classes,
  linkCardVariants({ disabled: 'true' }),
  ...Object.entries(linkCard).flatMap(([name, value]) => (name.endsWith('Class') ? [value as string] : [])),
].join(' ')

describe('linkCardTokens', () => {
  it.each(Object.entries(linkCardTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-link-card-/)
    expect(token.description).toBeTruthy()
    expect(everyClass).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })
})

describe('linkCardVariants', () => {
  it('lets every class of a consumer win', () => {
    const drawn = classes.split(' ').filter((name) => /(?:p|bg|text|border|rounded|block)(?:-\[|$)|box-shadow/.test(name))
    expect(drawn.length).toBeGreaterThan(8)
    for (const name of drawn) expect(name).toContain(':where(&')
  })

  it('shows where the keyboard is', () => {
    expect(classes).toContain('focus-visible:[outline:2px_solid_')
  })
})
