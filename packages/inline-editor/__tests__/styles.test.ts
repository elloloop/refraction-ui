import { describe, it, expect } from 'vitest'
import * as styles from '../src/inline-editor.styles.js'
import { createInlineEditor } from '../src/index.js'

const sizes = ['sm', 'md', 'lg'] as const

const classes = [
  ...(['viewing', 'editing'] as const).map((state) => styles.editorVariants({ state })),
  ...sizes.map((size) => styles.toolbarVariants({ size })),
  ...sizes.map((size) => styles.previewVariants({ size })),
  ...(['primary', 'ghost'] as const).map((variant) => styles.editorButtonVariants({ variant })),
  ...Object.values(styles).filter((value) => typeof value === 'string'),
].join(' ')

describe('inlineEditorTokens', () => {
  it.each(Object.entries(styles.inlineEditorTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-inline-editor-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replace(/ /g, '_')})`)
  })

  it('draws Cancel and Save as Button does, so a brand sets them once', () => {
    for (const name of ['--rfr-button-bg', '--rfr-button-fg', '--rfr-button-radius', '--rfr-button-ghost-bg-hover']) {
      expect(classes).toContain(`var(${name},`)
    }
  })
})

describe('the look of an inline editor', () => {
  it('has an icon for each action of the toolbar', () => {
    for (const { name } of createInlineEditor({ value: '' }).toolbarActions) {
      expect(styles.toolbarIconPaths[name]).toMatch(/^M/)
    }
  })

  it('keeps the line breaks of the text, and breaks a word that is too long', () => {
    expect(styles.previewVariants()).toContain('whitespace-pre-wrap')
    expect(styles.previewVariants()).toContain('[overflow-wrap:anywhere]')
  })

  it('shows a ring for the keyboard in both states', () => {
    expect(styles.editorVariants({ state: 'viewing' })).toContain('focus-visible:[outline:2px_solid')
    expect(styles.editorVariants({ state: 'editing' })).toContain('has-[textarea:focus-visible]:[outline:2px_solid')
  })
})
