import { describe, it, expect } from 'vitest'
import {
  terminalLineVariants,
  terminalPromptClass,
  terminalTokens,
  terminalVariants,
  type TerminalLineKind,
} from '../src/index.js'

const kinds: TerminalLineKind[] = ['command', 'stdout', 'stderr', 'info', 'success']

const classes = [
  ...(['sm', 'md', 'lg', 'none'] as const).map((maxHeight) => terminalVariants({ maxHeight })),
  ...kinds.map((kind) => terminalLineVariants({ kind })),
  terminalPromptClass,
].join(' ')

describe('terminal look', () => {
  it.each(Object.entries(terminalTokens.tokens))('reads %s with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-terminal-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback})`)
  })

  it('has no limit to its height with `none`', () => {
    expect(terminalVariants({ maxHeight: 'none' })).not.toContain('max-h-')
    expect(terminalVariants()).toContain('max-h-[var(--rfr-terminal-max-height,')
  })

  it('runs from left to right on every page', () => {
    expect(terminalVariants()).toContain('[direction:ltr]')
  })

  it.each(kinds)('gives a line of kind %s one display', (kind) => {
    const names = terminalLineVariants({ kind }).split(' ')
    expect(names.filter((name) => name === 'block' || name === 'flex')).toHaveLength(1)
  })
})
