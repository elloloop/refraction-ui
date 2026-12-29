import { CodeBlock } from '@refraction-ui/react-code-block'
import type { Examples } from '../main'

const greet = `// Say hello to somebody.
function greet(name) {
  const count = 42
  return \`Hello, \${name}!\`
}

greet('Ada Lovelace')`

const long = `const message = 'A line of code that is much longer than the room there is for it, so it has to scroll sideways'`

const sql = `SELECT city, count(*) AS total
FROM orders
WHERE placed_at > '2027-01-01'
LIMIT 10`

const python = `class Order:
    def total(self) -> float:
        return sum(self.prices)  # in euros`

const column = 'flex flex-col gap-4'

const examples: Examples = {
  basic: () => <CodeBlock code={greet} language="JavaScript" />,
  header: () => <CodeBlock code={greet} language="JavaScript" header="greet.js" />,
  bare: () => <CodeBlock code="npx tsc --noEmit --watch" showCopyButton={false} />,
  long: () => <CodeBlock code={long} language="TypeScript" header="A very long name of a file that does not fit beside the copy button.ts" />,
  languages: () => (
    <div className={column}>
      <CodeBlock code={sql} language="sql" />
      <CodeBlock code={python} language="python" />
      <CodeBlock code="pnpm install" />
    </div>
  ),
  empty: () => <CodeBlock code="" language="text" />,
  rtl: () => (
    <div dir="rtl">
      <CodeBlock code={greet} language="JavaScript" />
    </div>
  ),
}
export default examples
