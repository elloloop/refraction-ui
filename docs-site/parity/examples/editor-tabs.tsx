import * as React from 'react'
import { EditorTabs, type EditorTabItem } from '@refraction-ui/react-editor-tabs'
import type { Examples } from '../main'
import { Mail, Plus } from '../icons'

const files: EditorTabItem[] = [
  { id: 'cart', label: 'cart.py', closable: true },
  { id: 'test', label: 'test_cart.py', closable: true, dirty: true },
  { id: 'notes', label: 'notes.md', closable: true },
]

const plain: EditorTabItem[] = [
  { id: 'cart', label: 'cart.py' },
  { id: 'test', label: 'test_cart.py', dirty: true },
  { id: 'notes', label: 'notes.md' },
]

const many: EditorTabItem[] = ['cart.py', 'test_cart.py', 'inventory_of_the_northern_warehouse.py', 'orders.py', 'notes.md', 'README.md'].map(
  (label) => ({ id: label, label, closable: true }),
)

function Bar({ tabs, open, closable = true }: { tabs: EditorTabItem[]; open: string; closable?: boolean }) {
  const [list, setList] = React.useState(tabs)
  const [active, setActive] = React.useState(open)
  return (
    <EditorTabs
      tabs={list}
      activeId={active}
      onSelect={setActive}
      onClose={
        closable
          ? (id) => {
              const at = list.findIndex((tab) => tab.id === id)
              const next = list.filter((tab) => tab.id !== id)
              setList(next)
              if (id === active) setActive(next[Math.min(at, next.length - 1)]?.id ?? '')
            }
          : undefined
      }
    />
  )
}

const examples: Examples = {
  files: () => <Bar tabs={files} open="cart" />,
  plain: () => <Bar tabs={plain} open="test" closable={false} />,
  icons: () => (
    <Bar
      tabs={[
        { id: 'cart', label: 'cart.py', icon: <Mail />, closable: true },
        { id: 'test', label: 'test_cart.py', icon: <Plus />, closable: true, dirty: true },
      ]}
      open="cart"
    />
  ),
  many: () => <Bar tabs={many} open="cart.py" />,
  one: () => <Bar tabs={[{ id: 'a', label: 'a.py', closable: true, dirty: true }]} open="a" />,
  empty: () => <Bar tabs={[]} open="" />,
  rtl: () => (
    <div dir="rtl">
      <Bar tabs={files} open="cart" />
    </div>
  ),
}
export default examples
