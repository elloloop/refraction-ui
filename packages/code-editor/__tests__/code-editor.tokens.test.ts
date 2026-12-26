import { describe, it, expect } from 'vitest'
import {
  codeEditorActionStyles,
  codeEditorActionsStyles,
  codeEditorHeaderStyles,
  codeEditorInputStyles,
  codeEditorTokens,
  codeEditorVariants,
} from '../src/index.js'

const classes = [
  codeEditorVariants({ size: 'sm' }),
  codeEditorVariants(),
  codeEditorVariants({ size: 'lg' }),
  codeEditorHeaderStyles,
  codeEditorActionsStyles,
  codeEditorActionStyles,
  codeEditorInputStyles,
].join(' ')

describe('code editor look', () => {
  it.each(Object.entries(codeEditorTokens.tokens))('reads %s with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-code-editor-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback})`)
  })

  it('sets one size of code at a time', () => {
    for (const size of ['sm', 'default', 'lg'] as const) {
      expect(codeEditorVariants({ size }).match(/text-\[length:/g)).toHaveLength(1)
    }
  })

  it('takes the dark palette of the theme for dark, and the palette of the page for light', () => {
    expect(codeEditorVariants({ theme: 'dark' }).split(' ')).toContain('dark')
    expect(codeEditorVariants({ theme: 'light' }).split(' ')).not.toContain('dark')
  })

  it('shows on the frame that the code has the focus', () => {
    expect(codeEditorVariants()).toContain('has-[textarea:focus-visible]:[outline:2px_solid')
    expect(codeEditorInputStyles).toContain('[outline:none]')
  })
})
