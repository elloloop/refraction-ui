import { TableOfContents } from '@refraction-ui/react-table-of-contents'
import type { Examples } from '../main'

const items = [
  { id: 'introduction', text: 'Introduction' },
  { id: 'installation', text: 'Installation' },
  { id: 'usage', text: 'Usage' },
]

const deep = [
  { id: 'engine', text: 'The engine', level: 2 },
  { id: 'store', text: 'The store', level: 3 },
  { id: 'columns', text: 'Columns of wheels', level: 4 },
  { id: 'mill', text: 'The mill', level: 3 },
  { id: 'cards', text: 'The cards', level: 2 },
]

const long = [
  { id: 'translator', text: 'Notes by the translator on the sketch of the Analytical Engine' },
  { id: 'numbers', text: 'How the numbers of Bernoulli are worked out, one operation after another', level: 3 },
  { id: 'end', text: 'Conclusion' },
]

const examples: Examples = {
  basic: () => <TableOfContents items={items} activeId="introduction" />,
  deep: () => <TableOfContents items={deep} activeId="columns" />,
  unmarked: () => <TableOfContents items={items} activeId="" />,
  long: () => (
    <div className="w-60">
      <TableOfContents items={long} activeId="numbers" />
    </div>
  ),
  rtl: () => (
    <div dir="rtl">
      <TableOfContents items={deep} activeId="store" />
    </div>
  ),
}
export default examples
