import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { MarkdownRenderer } from '@refraction-ui/react-markdown-renderer'

const sampleMarkdown = `# Hello World

This is a **markdown** renderer with *italic* and \`inline code\`.

## Features
- Headings
- Lists
- Code blocks
- Bold and italic text

\`\`\`js
const greeting = "Hello!"
console.log(greeting)
\`\`\`
`

const article = `# A bridge of a single span

The deck hangs from **two cables**, each of *27,572 wires*. Read [how it was built](https://example.com/built), or run \`bridge --plan\` and [\`--check\`](https://example.com/check) to see the plan yourself.

## What it carries

1. Six lanes of cars
2. A path for people, on the \`east\` side
3. Bicycles, on the west

> The towers lean apart by five centimetres, because the earth is round.
> Nobody can see it.

### In numbers

- 2,737 metres from shore to shore
- 227 metres from the water to the top of a tower, which is the height that averylongwordwithoutanyplacetobreakitatallinasentence needs

#### Load

##### At rest

###### In wind

---

\`\`\`js
const load = lanes.reduce((sum, lane) => sum + lane.cars.length * averageWeightOfACar, 0) // every lane, in both directions
\`\`\`

| Span | Metres | Opened |
| :--- | ---: | :---: |
| Main | 2,737 | 1937 |
| Side, ~~closed~~ open | 343 | 1937 |

- [x] Paint the north tower
- [ ] Paint the south tower
  - [ ] its cables
`

const meta: Meta<typeof MarkdownRenderer> = {
  title: 'Data Display/MarkdownRenderer',
  component: MarkdownRenderer,
  args: {
    content: sampleMarkdown,
  },
  argTypes: {
    content: { control: 'text' },
  },
}
export default meta

type Story = StoryObj<typeof MarkdownRenderer>

export const Default: Story = {
  render: (args) => (
    <div className="max-w-lg w-full">
      <MarkdownRenderer {...args} />
    </div>
  ),
}

export const KeyboardUnicode: Story = { args: { content: 'Message **🔥 👨‍👩‍👧‍👦 🇬🇧 1️⃣** · native 👍🏽 · `code 🔥`' } }

/** Every element, in the three sizes. */
export const Everything: Story = {
  render: () => (
    <div className="grid gap-12 sm:grid-cols-2">
      <MarkdownRenderer content={article} className="min-w-0" />
      <div className="grid min-w-0 content-start gap-12">
        <MarkdownRenderer size="sm" content={article} className="min-w-0" />
        <MarkdownRenderer size="lg" content={'## Large\n\nText with `code` and [a link](https://example.com).\n\n- One\n- Two'} />
      </div>
    </div>
  ),
}

/** Code and its colours stay as they are on a page that runs from right to left. */
export const RightToLeft: Story = {
  render: () => (
    <div dir="rtl" className="max-w-lg w-full">
      <MarkdownRenderer
        content={'## جسر من قوس واحد\n\nشغّل `bridge --plan` لترى الخطة.\n\n- ستة مسارات\n- [x] طلاء البرج\n\n> لا أحد يراه.\n\n```js\nconst load = 42 // tonnes\n```\n\n| الجسر | متر |\n| --- | --- |\n| الرئيسي | 2737 |'}
      />
    </div>
  ),
}

/** A brand's own document, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      className="max-w-lg"
      style={{
        '--rfr-markdown-renderer-heading-font-family': 'Georgia, serif',
        '--rfr-markdown-renderer-heading-font-weight': '400',
        '--rfr-markdown-renderer-heading-letter-spacing': '-0.02em',
        '--rfr-markdown-renderer-line-height': '1.75',
        '--rfr-markdown-renderer-marker': 'hsl(var(--primary-text))',
        '--rfr-markdown-renderer-quote-fg': 'hsl(var(--foreground))',
        '--rfr-markdown-renderer-quote-border': 'hsl(var(--primary))',
        '--rfr-markdown-renderer-quote-border-width': '2px',
        '--rfr-markdown-renderer-code-bg': 'transparent',
        '--rfr-markdown-renderer-code-padding-x': '0px',
        '--rfr-markdown-renderer-code-fg': 'hsl(var(--primary-text))',
        '--rfr-markdown-renderer-code-block-bg': 'hsl(var(--foreground))',
        '--rfr-markdown-renderer-code-block-fg': 'hsl(var(--background))',
        '--rfr-markdown-renderer-code-block-border': 'hsl(var(--foreground))',
        '--rfr-markdown-renderer-code-block-radius': '0px',
      } as React.CSSProperties}
    >
      <MarkdownRenderer
        content={'## Notes from the shore\n\nThe ferry leaves at `07:40`. Bring [a coat](https://example.com).\n\n1. Bread\n2. A map\n\n> No one waits for the tide.\n\n```sh\nferry book --from north --to south\n```'}
      />
    </div>
  ),
}
