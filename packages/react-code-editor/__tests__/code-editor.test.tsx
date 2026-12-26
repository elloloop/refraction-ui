import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { CodeEditor } from '../src/CodeEditor.js'

describe('CodeEditor (React)', () => {
  it('renders a textarea element', () => {
    const html = renderToString(React.createElement(CodeEditor))
    expect(html).toContain('<textarea')
    expect(html).toContain('font-mono')
  })

  it('renders with value', () => {
    const html = renderToString(
      React.createElement(CodeEditor, { value: 'const x = 1' }),
    )
    expect(html).toContain('const x = 1')
  })

  it('renders language label in header', () => {
    const html = renderToString(
      React.createElement(CodeEditor, { language: 'typescript' }),
    )
    expect(html).toContain('TypeScript')
  })

  it('renders default language label', () => {
    const html = renderToString(React.createElement(CodeEditor))
    expect(html).toContain('Plaintext')
  })

  it('applies dark theme classes', () => {
    const html = renderToString(
      React.createElement(CodeEditor, { theme: 'dark' }),
    )
    expect(html).toMatch(/class="[^"]* dark [^"]*"/)
    expect(html).toContain('data-theme="dark"')
  })

  it('sets readOnly on textarea', () => {
    const html = renderToString(
      React.createElement(CodeEditor, { readOnly: true }),
    )
    expect(html).toContain('readonly')
  })

  it('renders action buttons', () => {
    const html = renderToString(
      React.createElement(CodeEditor, {
        actions: [
          { label: 'Run', onClick: () => {} },
          { label: 'Copy', onClick: () => {} },
        ],
      }),
    )
    expect(html).toContain('Run')
    expect(html).toContain('Copy')
  })

  it('applies custom className', () => {
    const html = renderToString(
      React.createElement(CodeEditor, { className: 'my-editor' }),
    )
    expect(html).toContain('my-editor')
  })

  it('renders aria attributes', () => {
    const html = renderToString(
      React.createElement(CodeEditor, { language: 'python' }),
    )
    expect(html).toContain('aria-multiline="true"')
    expect(html).toContain('role="textbox"')
  })

  it('is called after its language, or as it is told', () => {
    expect(renderToString(<CodeEditor language="python" />)).toContain('aria-label="Code editor - Python"')
    const named = renderToString(<CodeEditor aria-label="Query" />)
    expect(named).toContain('aria-label="Query"')
    expect(named).not.toContain('Code editor')
  })

  it('has three sizes, and runs from left to right', () => {
    expect(renderToString(<CodeEditor size="sm" />)).toContain('--rfr-code-editor-font-size-sm')
    expect(renderToString(<CodeEditor size="lg" />)).toContain('--rfr-code-editor-font-size-lg')
    expect(renderToString(<CodeEditor />)).toContain('[direction:ltr]')
  })

  it('sets spellcheck to false', () => {
    const html = renderToString(React.createElement(CodeEditor))
    expect(html).toContain('spellCheck="false"')
  })

  it('gives every action a hover fill and a focus ring', () => {
    const html = renderToString(
      React.createElement(CodeEditor, { actions: [{ label: 'Run', onClick: () => {} }] }),
    )
    const button = html.match(/<button[^>]*>/)![0]
    expect(button).toContain('hover:bg-')
    expect(button).toContain('focus-visible:')
  })

  it('shows no actions when there are none', () => {
    expect(renderToString(React.createElement(CodeEditor, { actions: [] }))).not.toContain('<button')
  })
})
