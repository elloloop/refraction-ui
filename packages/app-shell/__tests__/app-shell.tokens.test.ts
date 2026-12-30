import { describe, it, expect } from 'vitest'
import {
  appShellContentStyles,
  appShellHeaderStyles,
  appShellMobileNavInsetStyles,
  appShellMobileNavStyles,
  appShellOverlayStyles,
  appShellSidebarToggleStyles,
  appShellSidebarVariants,
  appShellStyles,
  appShellTokens,
  authShellCardVariants,
  authShellVariants,
  pageShellFooterGridVariants,
  pageShellFooterStyles,
  pageShellNavVariants,
  pageShellSectionBackgrounds,
  pageShellSectionStyles,
} from '../src/app-shell.styles.js'

const classes = [
  appShellStyles,
  appShellSidebarVariants({ position: 'left' }),
  appShellSidebarVariants({ position: 'right', drawer: 'true', open: 'true' }),
  appShellMobileNavInsetStyles,
  appShellHeaderStyles,
  appShellSidebarToggleStyles,
  appShellContentStyles,
  appShellMobileNavStyles,
  appShellOverlayStyles,
  pageShellNavVariants(),
  pageShellSectionStyles,
  ...Object.values(pageShellSectionBackgrounds),
  pageShellFooterStyles,
  pageShellFooterGridVariants(),
  authShellVariants(),
  authShellCardVariants(),
].join(' ')

describe('appShellTokens', () => {
  it.each(Object.entries(appShellTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-app-shell-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })

  it('delegates drawer-shadow to --shadow-lg without a raw rgb fallback', () => {
    expect(appShellTokens.tokens['drawer-shadow'].fallback).toBe('var(--shadow-lg)')
    expect(classes).not.toMatch(/rgb\(/)
  })
})
