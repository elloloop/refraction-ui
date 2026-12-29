import { MarkdownRenderer } from '@refraction-ui/react-markdown-renderer'
import type { Examples } from '../main'

const prose = `# Release notes

A paragraph with **bold**, *italic*, ~~struck~~ and \`code\` words, and [a link](#x).

## Second level

### Third level

---

The end.`

const blocks = `- Apples
- Pears
  - Conference
- Plums

1. First
2. Second

- [x] Written
- [ ] Reviewed

> A quote that says something worth keeping,
> over two lines of the source.`

const code = `\`\`\`ts
const total = items.reduce((sum, item) => sum + item.price * item.count, 0) // the whole basket
\`\`\`

| Name | Role | Count |
| :--- | :---: | ---: |
| Ada Lovelace | Author | 12 |
| Grace Hopper | Reviewer | 3 |`

const sample = `## Title

Some **text** with \`code\`.

- One item`

const edges = `An address that does not fit: https://example.com/a/very/long/path/that/goes/on/and/on/without/any/space/to/break

<b>HTML is shown</b> as written.

A claim with a footnote.[^1]

![A chart of sales](chart.png)

[^1]: The source of the claim.`

const examples: Examples = {
  prose: () => <MarkdownRenderer content={prose} />,
  blocks: () => <MarkdownRenderer content={blocks} />,
  code: () => <MarkdownRenderer content={code} />,
  sizes: () => (
    <div className="flex flex-col gap-4">
      <MarkdownRenderer size="sm" content={sample} />
      <MarkdownRenderer content={sample} />
      <MarkdownRenderer size="lg" content={sample} />
    </div>
  ),
  edges: () => <MarkdownRenderer content={edges} images={false} />,
  rtl: () => (
    <div dir="rtl">
      <MarkdownRenderer content={blocks} />
    </div>
  ),
}
export default examples
