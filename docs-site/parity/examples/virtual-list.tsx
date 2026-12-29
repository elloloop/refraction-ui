import { VirtualList, type VirtualListProps } from '@refraction-ui/react-virtual-list'
import type { Examples } from '../main'

const many = Array.from({ length: 200 }, (_, i) => i + 1)

const uneven = (i: number) =>
  i % 3 === 0
    ? `Message ${i}. This one is much longer than the others, so that it wraps over more than one line in the list.`
    : `Message ${i}`

const List = ({
  items = many,
  text = (i: number) => `Message ${i}`,
  ...props
}: Partial<VirtualListProps<number>> & { text?: (i: number) => string }) => (
  <VirtualList<number>
    aria-label="Messages"
    items={items}
    getItemKey={(i) => i}
    renderItem={(i) => <div className="border-b border-border px-3 py-3">{text(i)}</div>}
    style={{ height: 320 }}
    {...props}
  />
)

const examples: Examples = {
  start: () => <List />,
  end: () => <List anchor="end" />,
  uneven: () => <List text={uneven} />,
  short: () => <List anchor="end" items={[1, 2, 3]} />,
  empty: () => <List items={[]} />,
  rtl: () => (
    <div dir="rtl">
      <List />
    </div>
  ),
}
export default examples
