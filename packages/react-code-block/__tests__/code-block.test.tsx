import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { CodeBlock, CodeBlockHeader, CodeBlockContent } from '../src/code-block.js'

// SSR suite — structure and styling hooks only. This adapter is purely
// presentational (no interaction): it composes the core's data-slot attributes
// with the cva variant classes.

describe('CodeBlock (React)', () => {
  it('renders a div with the code-block data-slot and base classes', () => {
    const html = renderToString(React.createElement(CodeBlock, null, 'body'))
    expect(html).toContain('<div')
    expect(html).toContain('data-slot="code-block"')
    expect(html).toContain('rounded-[var(--rfr-code-block-radius,var(--card-radius,var(--radius)))] border-solid')
    expect(html).toContain('bg-[var(--rfr-code-block-bg,')
    expect(html).toContain('body')
  })

  it('appends a custom className to the root', () => {
    const html = renderToString(React.createElement(CodeBlock, { className: 'my-block' }, 'x'))
    expect(html).toContain('my-block')
    expect(html).toContain('bg-[var(--rfr-code-block-bg,')
  })

  it('spreads additional HTML attributes onto the root', () => {
    const html = renderToString(
      React.createElement(CodeBlock, { id: 'snippet', 'aria-label': 'Usage example' }, 'x'),
    )
    expect(html).toContain('id="snippet"')
    expect(html).toContain('aria-label="Usage example"')
  })
})

describe('CodeBlockHeader (React)', () => {
  it('renders the header data-slot with layout classes', () => {
    const html = renderToString(React.createElement(CodeBlockHeader, null, 'index.ts'))
    expect(html).toContain('data-slot="code-block-header"')
    expect(html).toContain('flex items-center justify-between')
    expect(html).toContain('index.ts')
  })

  it('appends a custom className', () => {
    const html = renderToString(React.createElement(CodeBlockHeader, { className: 'my-header' }, 'x'))
    expect(html).toContain('my-header')
  })
})

describe('CodeBlockContent (React)', () => {
  it('renders a pre element with the content data-slot and mono styling', () => {
    const html = renderToString(React.createElement(CodeBlockContent, null, 'const x = 1'))
    expect(html).toContain('<pre')
    expect(html).toContain('data-slot="code-block-content"')
    expect(html).toContain('font-mono')
    expect(html).toContain('const x = 1')
  })

  it('appends a custom className', () => {
    const html = renderToString(React.createElement(CodeBlockContent, { className: 'my-pre' }, 'x'))
    expect(html).toContain('my-pre')
  })
})

describe('CodeBlockContent and the keyboard (React)', () => {
  it('is a tab stop with a focus ring, so that arrow keys can scroll it', () => {
    const html = renderToString(React.createElement(CodeBlockContent, null, 'x'))
    expect(html).toContain('tabindex="0"')
    expect(html).toContain('focus-visible:[outline:2px_solid')
  })

  it('lets the caller take the tab stop away', () => {
    const html = renderToString(React.createElement(CodeBlockContent, { tabIndex: undefined }, 'x'))
    expect(html).not.toContain('tabindex')
  })
})

describe('CodeBlock composition (React)', () => {
  it('renders header and content inside the block', () => {
    const html = renderToString(
      React.createElement(
        CodeBlock,
        null,
        React.createElement(CodeBlockHeader, null, 'demo.ts'),
        React.createElement(CodeBlockContent, null, 'export {}'),
      ),
    )
    expect(html).toContain('data-slot="code-block"')
    expect(html).toContain('data-slot="code-block-header"')
    expect(html).toContain('data-slot="code-block-content"')
    expect(html).toContain('demo.ts')
    expect(html).toContain('export {}')
  })
})

describe('CodeBlock with its code (React)', () => {
  const render = (props: React.ComponentProps<typeof CodeBlock>) => renderToString(React.createElement(CodeBlock, props))

  it('draws the header, the copy button and the coloured code', () => {
    const html = render({ code: 'return 1', language: 'js' })
    expect(html).toContain('data-slot="code-block-header"')
    expect(html).toMatch(/<span class="min-w-0 truncate[^"]*">js<\/span>/)
    expect(html).toContain('>Copy</span>')
    expect(html).toContain('<span class="token keyword">return</span> <span class="token number">1</span></pre>')
  })

  it('names the code for a screen reader', () => {
    expect(render({ code: 'x', language: 'js' })).toContain('role="group" aria-label="js"')
    expect(render({ code: 'x', language: 'js', 'aria-label': 'Install' })).toContain('aria-label="Install"')
    expect(render({ code: 'x' })).toContain('aria-label="Code"')
  })

  it('has no header without a language and a copy button', () => {
    expect(render({ code: 'x', showCopyButton: false })).not.toContain('code-block-header')
    expect(render({ code: 'x', language: 'js', showCopyButton: false })).not.toContain('<button')
  })

  it('puts a header of your own in place of the language, which still colours the code', () => {
    const html = render({ code: 'return', language: 'js', header: 'index.js' })
    expect(html).toContain('index.js')
    expect(html).not.toContain('>js<')
    expect(html).toContain('token keyword')
  })

  it('shows markup in the code as text', () => {
    expect(render({ code: '<img src=x>' })).toContain('&lt;img src=x&gt;')
  })

  it('reads from left to right on every page', () => {
    expect(render({ code: 'x' })).toMatch(/<pre[^>]* dir="ltr"/)
  })
})
