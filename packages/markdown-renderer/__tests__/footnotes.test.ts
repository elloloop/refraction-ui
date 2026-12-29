import { describe, expect, it } from 'vitest'
import { parseMarkdown } from '../src/parse-blocks'

describe('footnotes', () => {
  it('numbers them as they are pointed to and lists what they say at the end', () => {
    const html = parseMarkdown('One[^b] two[^a] again[^b].\n\n[^a]: Second\n[^b]: First *one*\n  goes on')
    expect(html).toContain('One<sup class="footnote-ref"><a href="#fn-1" id="fnref-1">1</a></sup>')
    expect(html).toContain('id="fnref-1-2"')
    expect(html).toContain('<li id="fn-1">\n<p>First <em>one</em>\ngoes on ')
    expect(html).toContain('<li id="fn-2">\n<p>Second ')
    expect(html).not.toContain('[^')
  })

  it('leaves a name without a text, and code, as they stand', () => {
    expect(parseMarkdown('Lost[^x]')).toBe('<p>Lost[^x]</p>')
    expect(parseMarkdown('```\n[^a]: kept\n```')).toContain('[^a]: kept')
    expect(parseMarkdown('`[^a]`\n\n[^a]: unused')).not.toContain('footnotes')
  })
})
