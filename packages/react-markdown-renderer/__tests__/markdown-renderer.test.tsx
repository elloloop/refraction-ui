import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { MarkdownRenderer } from '../src/MarkdownRenderer.js'

describe('MarkdownRenderer (React)', () => {
  it('renders markdown content as HTML', () => {
    const html = renderToString(
      React.createElement(MarkdownRenderer, { content: '# Hello World' }),
    )
    expect(html).toContain('<h1>Hello World</h1>')
    expect(html).toContain('role="document"')
  })

  it('renders bold and italic', () => {
    const html = renderToString(
      React.createElement(MarkdownRenderer, { content: '**bold** and *italic*' }),
    )
    expect(html).toContain('<strong>bold</strong>')
    expect(html).toContain('<em>italic</em>')
  })

  it('renders links', () => {
    const html = renderToString(
      React.createElement(MarkdownRenderer, {
        content: '[Click here](https://example.com)',
      }),
    )
    expect(html).toContain('<a href="https://example.com">Click here</a>')
  })

  it('applies custom className', () => {
    const html = renderToString(
      React.createElement(MarkdownRenderer, {
        content: 'Hello',
        className: 'my-class',
      }),
    )
    expect(html).toContain('my-class')
  })

  it('applies size variant', () => {
    const html = renderToString(
      React.createElement(MarkdownRenderer, { content: 'Hello', size: 'sm' }),
    )
    expect(html).toContain('prose-sm text-[length:var(--rfr-markdown-renderer-font-size-sm,')
  })

  it('lets the keyboard reach a block of code, which scrolls', () => {
    const html = renderToString(
      React.createElement(MarkdownRenderer, { content: '```js\nconst x = 1\n```\n\nText `<pre>`' }),
    )
    expect(html).toContain('<pre tabindex="0"><code class="language-js">')
    expect(html.match(/tabindex/g)).toHaveLength(1)
  })

  it('gives its element what a div takes', () => {
    const html = renderToString(
      React.createElement(MarkdownRenderer, { content: 'x', id: 'notes', 'aria-label': 'Notes', lang: 'en' }),
    )
    expect(html).toContain('id="notes"')
    expect(html).toContain('aria-label="Notes"')
    expect(html).toContain('lang="en"')
    expect(html).not.toContain('Rendered markdown content')
  })

  it('colours blocks of code', () => {
    const html = renderToString(React.createElement(MarkdownRenderer, { content: '```js\nreturn\n```' }))
    expect(html).toContain('<span class="token keyword">return</span>')
  })

  it('passes on what the text is read with', () => {
    const html = renderToString(
      React.createElement(MarkdownRenderer, { content: 'a\n![b](/c)', lineBreaks: true, images: false }),
    )
    expect(html).toContain('a<br />\n<a href="/c">b</a>')
  })

  describe('XSS sanitization', () => {
    it('strips script tags', () => {
      const html = renderToString(
        React.createElement(MarkdownRenderer, {
          content: 'Hello <script>alert("xss")</script> world',
        }),
      )
      expect(html).not.toContain('<script>')
      expect(html).not.toContain('alert("xss")')
    })

    it('strips on* event handlers', () => {
      const html = renderToString(
        React.createElement(MarkdownRenderer, {
          content: 'Hello <img onerror="alert(1)" src="x"> world',
        }),
      )
      expect(html).not.toContain('onerror')
    })

    it('keeps the ids of headings', () => {
      const html = renderToString(React.createElement(MarkdownRenderer, { content: '## What to pack', headingIds: true }))
      expect(html).toContain('<h2 id="what-to-pack">What to pack</h2>')
    })

    it('strips javascript: URLs from markdown links', () => {
      const html = renderToString(
        React.createElement(MarkdownRenderer, {
          content: '[Click here](javascript:alert(1))',
        }),
      )
      expect(html).not.toContain('javascript:')
      expect(html).toContain('Click here')
    })
  })
})
