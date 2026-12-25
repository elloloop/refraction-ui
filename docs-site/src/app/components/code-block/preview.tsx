import type * as React from 'react'
import { CodeBlock, CodeBlockContent, CodeBlockHeader } from '@refraction-ui/react-code-block'

const code = `<span class="token keyword">import</span> <span class="token punctuation">{</span> Button <span class="token punctuation">}</span> <span class="token keyword">from</span> <span class="token string">'./ui'</span>

<span class="token keyword">export function</span> <span class="token function">Save</span><span class="token punctuation">()</span> <span class="token punctuation">{</span>
  <span class="token keyword">return</span> <span class="token punctuation">&lt;</span><span class="token class-name">Button</span><span class="token punctuation">&gt;</span>Save<span class="token punctuation">&lt;/</span><span class="token class-name">Button</span><span class="token punctuation">&gt;</span>
<span class="token punctuation">}</span>`

/** What the components page shows for CodeBlock. */
export default function Preview() {
  return (
    <div
      className="w-full max-w-80"
      style={{ '--rfr-code-block-font-size': '0.75rem' } as React.CSSProperties}
    >
      <CodeBlock>
        <CodeBlockHeader>
          <span className="font-medium">save.tsx</span>
          <span>TSX</span>
        </CodeBlockHeader>
        <CodeBlockContent tabIndex={undefined}>
          <code dangerouslySetInnerHTML={{ __html: code }} />
        </CodeBlockContent>
      </CodeBlock>
    </div>
  )
}
