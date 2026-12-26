import { describe, it, expect } from 'vitest'
import { jumpToLatestIconClass, jumpToLatestTokens, jumpToLatestVariants } from '../src/jump-to-latest.styles.js'

const classes = `${jumpToLatestVariants({ visible: 'true' })} ${jumpToLatestIconClass}`

describe('jumpToLatestTokens', () => {
  it.each(Object.entries(jumpToLatestTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-jump-to-latest-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replace(/ /g, '_')})`)
  })

  it('is never see-through: messages run under it', () => {
    expect(classes).not.toMatch(/hsl\(var\(--primary\)\/|bg-primary\//)
  })
})
