import type * as React from 'react'
import { CodeBlock } from '@refraction-ui/react-code-block'

const code = `import { Button } from './ui'

export function Save() {
  return <Button>Save</Button>
}`

/** What the components page shows for CodeBlock. */
export default function Preview() {
  return (
    <div
      className="w-full max-w-80"
      style={{ '--rfr-code-block-font-size': '0.75rem' } as React.CSSProperties}
    >
      <CodeBlock code={code} language="tsx" header={<span className="font-medium">save.tsx</span>} />
    </div>
  )
}
