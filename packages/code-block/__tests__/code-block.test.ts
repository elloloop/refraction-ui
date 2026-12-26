import { describe, it, expect } from 'vitest'
import {
  createCodeBlock,
  createCodeBlockHeader,
  createCodeBlockContent,
  codeBlockLabel,
} from '../src/index.js'

describe('code-block core — data-slot contract', () => {
  it('exposes the code-block slot family', () => {
    expect({
      root: createCodeBlock().dataAttributes['data-slot'],
      header: createCodeBlockHeader().dataAttributes['data-slot'],
      content: createCodeBlockContent().dataAttributes['data-slot'],
    }).toEqual({
      root: 'code-block',
      header: 'code-block-header',
      content: 'code-block-content',
    })
  })
})

describe('what a screen reader calls the code', () => {
  it.each([
    ['How to install', 'bash', 'How to install'],
    [undefined, 'bash', 'bash'],
    [undefined, undefined, 'Code'],
  ])('label %s, language %s: %s', (label, language, name) => expect(codeBlockLabel(label, language)).toBe(name))
})
