import { describe, it, expect } from 'vitest'
import * as styles from '../src/pinned-bar.styles.js'

const classes = [
  ...Object.values(styles).filter((value) => typeof value === 'string'),
  styles.pinnedBarSnippetVariants({ interactive: 'true' }),
].join(' ')

describe('pinnedBarTokens', () => {
  it.each(Object.entries(styles.pinnedBarTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-pinned-bar-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replace(/ /g, '_')})`)
  })

  it('keeps the pin and the toggle beside the message, and in the middle of a collapsed bar', () => {
    expect(styles.pinnedBarBesideVariants({ collapsed: 'false' })).toContain('self-start')
    expect(styles.pinnedBarBesideVariants({ collapsed: 'true' })).not.toContain('self-start')
  })

  it('changes nothing under the pointer when the message cannot be pressed', () => {
    expect(styles.pinnedBarSnippetVariants({ interactive: 'false' })).not.toMatch(/hover:|cursor-pointer/)
  })
})
