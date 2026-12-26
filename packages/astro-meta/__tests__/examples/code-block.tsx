import { CodeBlock, CodeBlockContent, CodeBlockHeader } from '@refraction-ui/react-code-block'

const code = `const tags = ['<b>', "a" + 1] // two
print(tags)`

export const withItsCode = <CodeBlock code={code} language="js" />
export const withoutALanguage = <CodeBlock code={code} aria-label="Tags" />
export const withoutAButton = <CodeBlock code={code} language="js" showCopyButton={false} />
export const bare = <CodeBlock code="npm test" showCopyButton={false} />

export const inParts = (
  <CodeBlock>
    <CodeBlockHeader>
      <span>orders.sql</span>
      <span>SQL</span>
    </CodeBlockHeader>
    <CodeBlockContent>SELECT 1</CodeBlockContent>
  </CodeBlock>
)
