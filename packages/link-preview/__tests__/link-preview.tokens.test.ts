import { describe, it, expect } from 'vitest'
import * as styles from '../src/link-preview.styles.js'

const classes = (['full', 'compact'] as const)
  .flatMap((variant) => [
    styles.linkPreviewVariants({ variant }),
    styles.linkPreviewCardVariants({ variant }),
    styles.linkPreviewMediaVariants({ variant }),
    styles.linkPreviewBodyVariants({ variant }),
    styles.linkPreviewTitleVariants({ variant }),
    styles.linkPreviewDescriptionVariants({ variant }),
  ])
  .concat(styles.linkPreviewSiteClass, styles.linkPreviewSiteIconClass)
  .join(' ')

describe('linkPreviewTokens', () => {
  it.each(Object.entries(styles.linkPreviewTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-link-preview-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replace(/ /g, '_')})`)
  })

  it('puts the dismiss button over the corner whatever position the button brings itself', () => {
    expect(styles.linkPreviewDismissClass.split(' ')).toContain('!absolute')
  })

  it('breaks an address that has no spaces instead of pushing the card wider', () => {
    expect(styles.linkPreviewTitleVariants()).toContain('break-words')
    expect(styles.linkPreviewDescriptionVariants()).toContain('break-words')
  })
})
