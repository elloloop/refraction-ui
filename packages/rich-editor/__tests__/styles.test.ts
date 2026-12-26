import { describe, it, expect } from 'vitest'
import * as styles from '../src/rich-editor.styles.js'
import { richEditorTools } from '../src/rich-text.js'

const classes = [
  ...(['editable', 'readOnly'] as const).map((state) => styles.richEditorVariants({ state })),
  ...(['apply', 'remove'] as const).map((action) => styles.richEditorLinkButtonVariants({ action })),
  ...Object.values(styles).filter((value) => typeof value === 'string'),
].join(' ')

describe('richEditorTokens', () => {
  it.each(Object.entries(styles.richEditorTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-rich-editor-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replace(/ /g, '_')})`)
  })
})

describe('the look of a rich editor', () => {
  it('has an icon for each action of the toolbar', () => {
    const actions = richEditorTools.flat().map(({ action }) => action)
    expect(Object.keys(styles.richEditorIconPaths).sort()).toEqual([...actions].sort())
    for (const action of actions) expect(styles.richEditorIconPaths[action]).toMatch(/^[Mm]/)
  })

  it('looks different when the text can only be read', () => {
    const editable = styles.richEditorVariants()
    const readOnly = styles.richEditorVariants({ state: 'readOnly' })
    expect(readOnly).toContain('--rfr-rich-editor-readonly-bg')
    expect(readOnly).not.toContain('box-shadow')
    expect(editable).toContain('hover:border-')
    expect(readOnly).not.toContain('hover:border-')
  })

  it('shows a ring for the text on the frame, and one on each button', () => {
    expect(styles.richEditorVariants()).toContain('has-[[role=textbox]:focus-visible]:[outline:2px_solid')
    expect(styles.richEditorActionClass).toContain('focus-visible:[outline:2px_solid')
  })

  it('gives the text the colours of the theme, not greys of its own', () => {
    for (const part of ['body', 'headings', 'links', 'quotes', 'code', 'pre-code', 'pre-bg']) {
      expect(styles.richEditorContentClass).toContain(`[--tw-prose-${part}:`)
    }
    expect(styles.richEditorContentClass).not.toContain('dark:')
  })

  it('stands still for people who ask for less motion', () => {
    for (const list of [styles.richEditorVariants(), styles.richEditorActionClass]) {
      expect(list).toContain('motion-reduce:transition-none')
    }
  })
})
