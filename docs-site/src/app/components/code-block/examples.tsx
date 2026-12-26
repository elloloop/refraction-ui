'use client'

import { CodeBlock as RuiCodeBlock, CodeBlockContent, CodeBlockHeader } from '@refraction-ui/react-code-block'

interface CodeBlockExamplesProps {
  section: 'syntax' | 'name' | 'bare' | 'parts' | 'dark'
}

const command = 'npx tsc --noEmit --watch'

const greet = `function greet(name) {
  return \`Hello, \${name}!\`
}

// Try it
greet('world')`

/** What a highlighter of your own makes of some code. */
const highlighted = `<span class="hljs-comment">-- Orders of this year</span>
<span class="hljs-keyword">SELECT</span> city, <span class="hljs-title">count</span>(*)
<span class="hljs-keyword">FROM</span> orders
<span class="hljs-keyword">LIMIT</span> <span class="hljs-number">10</span>`

const examples = {
  syntax: <RuiCodeBlock code={greet} language="JavaScript" />,
  name: <RuiCodeBlock code={greet} language="JavaScript" header="greet.js" />,
  bare: <RuiCodeBlock code={command} showCopyButton={false} />,
  parts: (
    <RuiCodeBlock>
      <CodeBlockHeader>
        <span className="font-medium">orders.sql</span>
        <span>4 lines</span>
      </CodeBlockHeader>
      <CodeBlockContent>
        <code dangerouslySetInnerHTML={{ __html: highlighted }} />
      </CodeBlockContent>
    </RuiCodeBlock>
  ),
  dark: <RuiCodeBlock className="dark" code={greet} language="JavaScript" />,
}

export function CodeBlockExamples({ section }: CodeBlockExamplesProps) {
  return <div className="rounded-xl border border-border bg-card p-4 sm:p-8">{examples[section]}</div>
}
