'use client'

import {
  CodeBlock as RuiCodeBlock,
  CodeBlockHeader,
  CodeBlockContent,
} from '@refraction-ui/react-code-block'

interface CodeBlockExamplesProps {
  section: 'syntax' | 'bare' | 'dark'
}

const command = 'npx tsc --noEmit --watch'

/** What a highlighter makes of some code. */
const highlighted = `<span class="token keyword">function</span> <span class="token function">greet</span><span class="token punctuation">(</span>name<span class="token punctuation">)</span> <span class="token punctuation">{</span>
  <span class="token keyword">return</span> <span class="token string">\`Hello, \${name}!\`</span>
<span class="token punctuation">}</span>

<span class="token comment">// Try it</span>
<span class="token function">greet</span><span class="token punctuation">(</span><span class="token string">'world'</span><span class="token punctuation">)</span>`

function Header() {
  return (
    <CodeBlockHeader>
      <span className="font-medium">greet.js</span>
      <span>JavaScript</span>
    </CodeBlockHeader>
  )
}

export function CodeBlockExamples({ section }: CodeBlockExamplesProps) {
  return (
    <div className="rounded-xl border border-border bg-card p-4 sm:p-8">
      {section === 'bare' ? (
        <RuiCodeBlock>
          <CodeBlockContent>{command}</CodeBlockContent>
        </RuiCodeBlock>
      ) : (
        <RuiCodeBlock className={section === 'dark' ? 'dark' : undefined}>
          <Header />
          <CodeBlockContent>
            <code dangerouslySetInnerHTML={{ __html: highlighted }} />
          </CodeBlockContent>
        </RuiCodeBlock>
      )}
    </div>
  )
}
