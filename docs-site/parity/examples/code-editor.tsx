import { CodeEditor } from '@refraction-ui/react-code-editor'
import type { Examples } from '../main'

const greet = `// Say hello to somebody.
function greet(name) {
  return \`Hello, \${name}!\`
}`

const long = Array.from({ length: 14 }, (_, index) =>
  index === 0
    ? 'const message = "A line of code that is much longer than the room there is for it, so it wraps or scrolls"'
    : `const line${index + 1} = ${index + 1}`,
).join('\n')

const column = 'flex flex-col gap-4'

const examples: Examples = {
  basic: () => (
    <CodeEditor
      language="js"
      defaultValue={greet}
      actions={[
        { label: 'Copy', onClick: () => {} },
        { label: 'Run', onClick: () => {} },
      ]}
    />
  ),
  empty: () => <CodeEditor language="sql" placeholder="Write a query" />,
  readonly: () => <CodeEditor language="python" readOnly defaultValue={'print("Ada Lovelace")'} />,
  sizes: () => (
    <div className={column}>
      <CodeEditor size="sm" defaultValue="Small" />
      <CodeEditor size="lg" defaultValue="Large" />
    </div>
  ),
  long: () => <CodeEditor language="typescript" defaultValue={long} />,
  dark: () => <CodeEditor theme="dark" language="go" defaultValue={'package main\n\nfunc main() {}'} />,
  rtl: () => (
    <div dir="rtl">
      <CodeEditor language="js" defaultValue={greet} actions={[{ label: 'Run', onClick: () => {} }]} />
    </div>
  ),
}
export default examples
