'use client'

import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { EditorTabs, type EditorTabItem } from '@refraction-ui/react-editor-tabs'
import { Keycap } from '@refraction-ui/react-keycap'
import { LineNumbers } from '../editor-status-bar/examples'

function Icon({ children }: { children: React.ReactNode }) {
  return (
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.75" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      {children}
    </svg>
  )
}

const page = (
  <>
    <path d="M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8z" />
    <path d="M14 3v5h5" />
  </>
)

export const CodeFileIcon = () => (
  <Icon>
    {page}
    <path d="m10.5 12.5-2 2 2 2M13.5 12.5l2 2-2 2" />
  </Icon>
)

export const TestFileIcon = () => (
  <Icon>
    {page}
    <path d="m9 14.5 2 2 4-4" />
  </Icon>
)

export const TextFileIcon = () => (
  <Icon>
    {page}
    <path d="M9 13h6M9 17h4" />
  </Icon>
)

interface EditorWindowProps {
  tabs: React.ReactNode
  /** The id of the tab that is open. What is below the tabs is its panel. */
  open: string
  children: React.ReactNode
}

/** The window the tabs stand in: the open tab runs into the editor below it. */
export function EditorWindow({ children, tabs, open }: EditorWindowProps) {
  return (
    <div className="overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-background">
      {tabs}
      <div role="tabpanel" id={`tabpanel-${open}`} aria-labelledby={`tab-${open}`} className="p-4">
        {children}
      </div>
    </div>
  )
}

interface OpenFile extends EditorTabItem {
  text: string
}

const files: OpenFile[] = [
  {
    id: 'cart',
    label: 'cart.py',
    icon: <CodeFileIcon />,
    closable: true,
    text: `def total(cart, shipping=4.9, free_from=50):
    items = sum(item.price * item.count for item in cart)
    if items >= free_from:
        return items
    return items + shipping`,
  },
  {
    id: 'test-cart',
    label: 'test_cart.py',
    icon: <TestFileIcon />,
    closable: true,
    dirty: true,
    text: `from cart import total


def test_large_orders_ship_for_free():
    assert total([Item("Desk lamp", 60, 1)]) == 60`,
  },
  {
    id: 'notes',
    label: 'notes.md',
    icon: <TextFileIcon />,
    closable: true,
    text: `# Shipping

- 4.90 for every order
- Free from 50
- No express yet`,
  },
]

export function EditorTabsExample() {
  const [open, setOpen] = React.useState(files)
  const [activeId, setActiveId] = React.useState('cart')
  const file = open.find((each) => each.id === activeId)

  const close = (id: string) => {
    const index = open.findIndex((each) => each.id === id)
    const rest = open.filter((each) => each.id !== id)
    setOpen(rest)
    if (id === activeId) setActiveId((rest[index] ?? rest[index - 1])?.id ?? '')
  }

  if (!file)
    return (
      <div className="flex h-48 flex-col items-center justify-center gap-3 rounded-[var(--card-radius,var(--radius))] border border-border bg-background">
        <p className="text-sm text-muted-foreground">No file is open.</p>
        <Button
          variant="outline"
          size="sm"
          onClick={() => {
            setOpen(files)
            setActiveId('cart')
          }}
        >
          Open them again
        </Button>
      </div>
    )

  return (
    <EditorWindow
      open={file.id}
      tabs={<EditorTabs aria-label="Open files" tabs={open} activeId={activeId} onSelect={setActiveId} onClose={close} />}
    >
      <div className="flex min-h-32 gap-4 overflow-x-auto font-mono text-sm leading-relaxed">
        <LineNumbers code={file.text} />
        <pre className="text-foreground">{file.text}</pre>
      </div>
    </EditorWindow>
  )
}

const keys: { press: string[]; does: string }[] = [
  { press: ['ArrowLeft', 'ArrowRight'], does: 'The tab before or after, and round the ends' },
  { press: ['Home', 'End'], does: 'The first or the last tab' },
  { press: ['Delete'], does: 'Closes the tab, if it can be closed' },
]

export function EditorTabsKeys() {
  return (
    <dl className="grid grid-cols-[auto_1fr] items-center gap-x-4 gap-y-3 text-sm text-muted-foreground">
      {keys.map(({ press, does }) => (
        <React.Fragment key={does}>
          <dt className="flex gap-1">
            {press.map((key) => (
              <Keycap key={key} size="sm" legend={key} />
            ))}
          </dt>
          <dd>{does}</dd>
        </React.Fragment>
      ))}
    </dl>
  )
}
