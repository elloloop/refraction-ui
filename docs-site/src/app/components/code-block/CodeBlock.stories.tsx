import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import {
  CodeBlock as RuiCodeBlock,
  CodeBlockHeader,
  CodeBlockContent,
} from '@refraction-ui/react-code-block'

const meta: Meta<typeof RuiCodeBlock> = {
  title: 'Data Display/CodeBlock',
  component: RuiCodeBlock,
  args: {},
}
export default meta

type Story = StoryObj<typeof RuiCodeBlock>

const snippet = `function greet(name) {
  return \`Hello, \${name}!\`
}

greet('world')`

/** What Prism makes of a snippet that has every kind of token. */
const prism = `<span class="token comment">// Says hello, twice.</span>
<span class="token keyword">class</span> <span class="token class-name">Greeter</span> <span class="token punctuation">{</span>
  times <span class="token operator">=</span> <span class="token number">2</span>
  <span class="token function">greet</span><span class="token punctuation">(</span>name<span class="token punctuation">)</span> <span class="token punctuation">{</span>
    <span class="token keyword">return</span> <span class="token string">'Hello, '</span> <span class="token operator">+</span> name
  <span class="token punctuation">}</span>
<span class="token punctuation">}</span>`

const highlight = `<span class="hljs-comment">-- Orders of this year</span>
<span class="hljs-keyword">SELECT</span> city, <span class="hljs-title">count</span>(*)
<span class="hljs-keyword">FROM</span> orders
<span class="hljs-keyword">WHERE</span> placed_at <span class="hljs-operator">&gt;</span> <span class="hljs-string">'2026-01-01'</span>
<span class="hljs-keyword">LIMIT</span> <span class="hljs-number">10</span>`

const Coloured = ({ html }: { html: string }) => (
  <CodeBlockContent>
    <code dangerouslySetInnerHTML={{ __html: html }} />
  </CodeBlockContent>
)

export const Basic: Story = {
  render: (args) => (
    <RuiCodeBlock {...args}>
      <CodeBlockContent>{snippet}</CodeBlockContent>
    </RuiCodeBlock>
  ),
}

/** The block colours the code, and its header holds the language and a button that copies. */
export const WithCode: Story = {
  args: { code: snippet, language: 'JavaScript' },
}

/** A file name in place of the language, and code without any header. */
export const WithName: Story = {
  render: () => (
    <div className="grid gap-4">
      <RuiCodeBlock code={snippet} language="js" header="greet.js" />
      <RuiCodeBlock code="npm install @refraction-ui/react" showCopyButton={false} />
    </div>
  ),
}

/** The code runs from left to right on this page as well. */
export const RightToLeft: Story = {
  render: () => (
    <div dir="rtl">
      <RuiCodeBlock code={snippet} language="JavaScript" />
    </div>
  ),
}

export const WithHeader: Story = {
  render: (args) => (
    <RuiCodeBlock {...args}>
      <CodeBlockHeader>
        <span className="font-medium">greet.js</span>
        <span>JavaScript</span>
      </CodeBlockHeader>
      <CodeBlockContent>{snippet}</CodeBlockContent>
    </RuiCodeBlock>
  ),
}

/** Plain, coloured by two highlighters, a long line, one line, a header alone, and the dark palette of the theme. */
export const Everything: Story = {
  render: () => (
    <div className="grid gap-4 sm:grid-cols-2">
      <RuiCodeBlock>
        <CodeBlockHeader>
          <span className="font-medium">greeter.js</span>
          <span>JavaScript</span>
        </CodeBlockHeader>
        <Coloured html={prism} />
      </RuiCodeBlock>
      <RuiCodeBlock>
        <CodeBlockHeader>
          <span className="font-medium">orders.sql</span>
          <span>SQL</span>
        </CodeBlockHeader>
        <Coloured html={highlight} />
      </RuiCodeBlock>
      <RuiCodeBlock className="min-w-0">
        <CodeBlockHeader>
          <span className="truncate font-medium">src/components/navigation/internal/breadcrumb-overflow-menu.tsx</span>
          <span>TSX</span>
        </CodeBlockHeader>
        <CodeBlockContent>{`export const path = '${'segment/'.repeat(16)}'`}</CodeBlockContent>
      </RuiCodeBlock>
      <div className="grid content-start gap-4">
        <RuiCodeBlock>
          <CodeBlockContent>npm install @refraction-ui/react</CodeBlockContent>
        </RuiCodeBlock>
        <RuiCodeBlock>
          <CodeBlockHeader>empty.txt</CodeBlockHeader>
          <CodeBlockContent />
        </RuiCodeBlock>
      </div>
      {/* Its colours are those of the dark theme, not of the page. */}
      <div data-brand-colour className="sm:col-span-2">
        <RuiCodeBlock className="dark">
          <Coloured html={prism} />
        </RuiCodeBlock>
      </div>
    </div>
  ),
}

/** A brand's own block, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      className="max-w-lg"
      style={{
        '--rfr-code-block-radius': '1.25rem',
        '--rfr-code-block-bg': 'hsl(var(--card))',
        '--rfr-code-block-border': 'hsl(var(--foreground))',
        '--rfr-code-block-border-width': '2px',
        '--rfr-code-block-shadow': '0 4px 0 hsl(var(--foreground))',
        '--rfr-code-block-header-bg': 'hsl(var(--foreground))',
        '--rfr-code-block-header-fg': 'hsl(var(--background))',
        '--rfr-code-block-header-height': '3rem',
        '--rfr-code-block-header-font-size': '0.875rem',
        '--rfr-code-block-padding-x': '1.25rem',
        '--rfr-code-block-padding-y': '1.25rem',
        '--rfr-code-block-line-height': '1.8',
        '--rfr-code-block-syntax-keyword': 'hsl(var(--foreground))',
        '--rfr-code-block-syntax-string': 'hsl(var(--info-text))',
        '--rfr-code-block-syntax-function': 'hsl(var(--primary-text))',
      } as React.CSSProperties}
    >
      <RuiCodeBlock>
        <CodeBlockHeader>
          <span className="font-semibold">greeter.js</span>
          <span>JavaScript</span>
        </CodeBlockHeader>
        <Coloured html={prism} />
      </RuiCodeBlock>
    </div>
  ),
}
