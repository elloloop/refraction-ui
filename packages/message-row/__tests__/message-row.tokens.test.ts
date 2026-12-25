import { describe, it, expect } from 'vitest'
import * as styles from '../src/message-row.styles.js'

const classes = [
  ...Object.values(styles).filter((value) => typeof value === 'string'),
  styles.messageRowVariants({ active: 'true' }),
  styles.messageRowVariants({ active: 'false' }),
  styles.messageRowHighlightVariants({ phase: 'on' }),
  styles.messageRowGutterTimeVariants({ visible: 'true' }),
  styles.messageRowToolbarVariants({ visible: 'true' }),
  styles.messageRowMenuItemVariants({ destructive: 'true' }),
].join(' ')

describe('messageRowTokens', () => {
  it.each(Object.entries(styles.messageRowTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-message-row-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replace(/ /g, '_')})`)
  })

  it('keeps a destructive item its colour while the menu marks it', () => {
    const item = styles.messageRowMenuItemVariants({ destructive: 'true' })
    expect(item).toContain('focus:text-[color:var(--rfr-message-row-destructive-fg,')
    expect(item).toContain('data-[highlighted]:text-[color:var(--rfr-message-row-destructive-fg,')
  })
})
