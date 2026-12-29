import { PinnedBar } from '@refraction-ui/react-pinned-bar'
import type { Examples } from '../main'

const nothing = () => {}
const items = [
  { id: 'a', author: 'Ada Lovelace', snippet: 'The review is on Thursday at ten.' },
  { id: 'b', author: 'Grace Hopper', snippet: 'Please read the notes before we meet.' },
  { id: 'c', author: 'Alan Turing', snippet: 'The room has changed to the second floor.' },
]
const long = [
  {
    id: 'a',
    author: 'Augusta Ada King, Countess of Lovelace and first of the programmers',
    snippet:
      'The analytical engine weaves algebraical patterns just as the loom weaves flowers and leaves, and this line goes on and on.',
  },
  items[1],
]

const Three = () => <PinnedBar items={items} onOpen={nothing} onOpenList={nothing} onUnpin={nothing} />

const examples: Examples = {
  three: () => <Three />,
  one: () => <PinnedBar items={[items[0]]} onOpen={nothing} onOpenList={nothing} onUnpin={nothing} />,
  long: () => <PinnedBar items={long} onOpen={nothing} onOpenList={nothing} onUnpin={nothing} />,
  'without-actions': () => <PinnedBar items={items} />,
  'starts-collapsed': () => <PinnedBar items={items} defaultCollapsed onOpen={nothing} />,
  'starts-second': () => <PinnedBar items={items} defaultIndex={1} onOpen={nothing} />,
  empty: () => (
    <div className="flex flex-col gap-2">
      <span>Above</span>
      <PinnedBar items={[]} />
      <span>Below</span>
    </div>
  ),
  rtl: () => (
    <div dir="rtl">
      <Three />
    </div>
  ),
}
export default examples
