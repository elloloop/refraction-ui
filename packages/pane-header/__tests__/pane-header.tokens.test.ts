import { describe, it, expect } from 'vitest'
import {
  paneHeaderActionsClass,
  paneHeaderAvatarClass,
  paneHeaderClass,
  paneHeaderHeadingClass,
  paneHeaderHintClass,
  paneHeaderLeadingClass,
  paneHeaderSubtitleClass,
  paneHeaderTextClass,
  paneHeaderTitleBlockVariants,
  paneHeaderTitleClass,
  paneHeaderTokens,
} from '../src/pane-header.styles.js'
import { createPaneHeader } from '../src/pane-header.js'

// The height is an inline style of the core, not a class.
const { height } = createPaneHeader({ baseId: 'pane' }).style

const classes = [
  height.replaceAll(', ', ','),
  paneHeaderClass,
  paneHeaderLeadingClass,
  paneHeaderTitleBlockVariants({ interactive: 'true' }),
  paneHeaderTitleBlockVariants({ interactive: 'false' }),
  paneHeaderHeadingClass,
  paneHeaderAvatarClass,
  paneHeaderTextClass,
  paneHeaderTitleClass,
  paneHeaderSubtitleClass,
  paneHeaderHintClass,
  paneHeaderActionsClass,
].join(' ')

describe('paneHeaderTokens', () => {
  it.each(Object.entries(paneHeaderTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--(rfr-pane-header-|pane-header-height$)/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })
})
