import { VirtualListExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const virtualListProps = [
  {
    name: 'items',
    type: 'readonly T[]',
    description: 'All of them, however many. Only those near the view are on the page.',
  },
  {
    name: 'getItemKey',
    type: '(item: T, index: number) => string | number',
    description:
      'What tells one item from the others, mostly its `id`. The list remembers heights and its place by it, so older items can be added above without a jump.',
  },
  {
    name: 'renderItem',
    type: '(item: T, index: number) => ReactNode',
    description: 'Draws one item, of any height. The list measures it, with the margins inside it.',
  },
  {
    name: 'estimatedItemSize',
    type: 'number',
    default: '48',
    description: 'The height, in pixels, to expect of an item that has not been measured yet. A good guess keeps the scrollbar steady.',
  },
  {
    name: 'overscan',
    type: 'number',
    default: '4',
    description: 'How many items to keep ready above and below the view.',
  },
  {
    name: 'anchor',
    type: "'start' | 'end'",
    default: "'start'",
    description:
      '`end` is for conversations: the list opens at the bottom, a short one sits at the bottom, and it follows new items while the reader is there.',
  },
  {
    name: 'atEndThreshold',
    type: 'number',
    default: '32',
    description: 'How many pixels from the end still count as being at the end.',
  },
  {
    name: 'onAtEndChange',
    type: '(atEnd: boolean) => void',
    description: 'Called when the reader leaves the end or comes back to it, and once at first.',
  },
  {
    name: 'onRangeChange',
    type: '(range: { start: number; end: number }) => void',
    description:
      'Called when other items come into view: from `start` up to, not including, `end`. Load older ones when `start` is `0`.',
  },
  {
    name: 'initialItemCount',
    type: 'number',
    default: '10',
    description: 'How many items to draw before the size of the list is known, as in a page from the server.',
  },
  {
    name: 'role',
    type: "'list' | 'log'",
    default: "'list'",
    description:
      '`log` has screen readers read out new items, as a conversation needs, while the reader is at the end.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Classes of the list. Give it a height, such as `h-96`.',
  },
  {
    name: 'itemClassName',
    type: 'string',
    description: 'Classes of the element around each item.',
  },
  {
    name: 'ref',
    type: 'Ref<VirtualListHandle>',
    description:
      'Moves the list: `scrollToIndex(index, options)`, `scrollToKey(key, options)`, `scrollToEnd(options)`, `isAtEnd()` and `getScrollElement()`.',
  },
]

const usageCode = `import { VirtualList } from '@refraction-ui/react'

type Message = { id: string; author: string; text: string }

export function Messages({ messages }: { messages: Message[] }) {
  return (
    <VirtualList
      items={messages}
      getItemKey={(message) => message.id}
      renderItem={(message) => (
        <div className="border-b border-border px-4 py-3 text-sm">
          <p className="font-medium">{message.author}</p>
          <p className="text-muted-foreground">{message.text}</p>
        </div>
      )}
      estimatedItemSize={72}
      className="h-96"
      aria-label="Messages"
    />
  )
}`

const conversationCode = `import { useRef, useState, type ReactNode } from 'react'
import { Button, VirtualList, type VirtualListHandle } from '@refraction-ui/react'

type Message = { id: string; content: ReactNode }
type ConversationProps = { messages: Message[]; onLoadOlder: () => void }

export function Conversation({ messages, onLoadOlder }: ConversationProps) {
  const list = useRef<VirtualListHandle>(null)
  const [atEnd, setAtEnd] = useState(true)

  return (
    <>
      <VirtualList
        ref={list}
        items={messages}
        getItemKey={(message) => message.id}
        renderItem={(message) => message.content}
        anchor="end"
        role="log"
        onAtEndChange={setAtEnd}
        onRangeChange={({ start }) => {
          if (start === 0) onLoadOlder()
        }}
        className="h-[32rem]"
        aria-label="Conversation"
      />
      {!atEnd && (
        <Button variant="outline" onClick={() => list.current?.scrollToEnd({ behavior: 'smooth' })}>
          Jump to latest
        </Button>
      )}
    </>
  )
}`

const scrollCode = `// By place, or by the key from getItemKey.
list.current?.scrollToIndex(4999, { align: 'center', behavior: 'smooth' })
list.current?.scrollToKey('message-5000', { align: 'start' })`

const brandCode = `/* Once for the whole app, or on any element around a list. */
:root {
  --rfr-virtual-list-ring: hsl(var(--primary));
}`

const code = 'rounded-sm bg-muted px-1 py-0.5 text-xs text-foreground'

export default function VirtualListPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Virtual List</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A list that stays fast however long it is. Only the rows near the view are on the page,
          and each can have a height of its own, as in a conversation or an activity feed.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          Ten thousand messages, of which about a dozen are on the page at any time. Scroll, or
          drag the scrollbar to the end.
        </p>
        <VirtualListExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react' }} />
        <p className="text-sm text-muted-foreground">
          For React only: the rows are drawn while the reader scrolls, which needs code in the
          browser.
        </p>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          Give the list a height, a key for each item and a function that draws one. There is no
          need to know how high the rows are: the list measures them.
        </p>
        <CodeBlock frameworks={{ react: usageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Conversations</h2>
        <p className="text-sm text-muted-foreground">
          With <code className={code}>anchor=&quot;end&quot;</code> the list opens at the newest
          message and follows new ones while the reader is at the end. Scroll up and it stops
          following. Scroll to the top and 50 older messages are added above, while the one you
          were reading stays where it was.
        </p>
        <VirtualListExamples section="chat" />
        <CodeBlock frameworks={{ react: conversationCode }} />
        <p className="text-sm text-muted-foreground">
          For a scrolling area of your own, <code className={code}>isVirtualListAtEnd</code> tells
          by the same rule whether the reader is at the end.
        </p>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Go to a row</h2>
        <p className="text-sm text-muted-foreground">
          The <code className={code}>ref</code> takes the reader to any row, also one that has
          never been on the page, and puts it at the top, in the middle or at the bottom of the
          view. <code className={code}>auto</code> scrolls no further than it has to.
        </p>
        <VirtualListExamples section="scroll-to" />
        <CodeBlock frameworks={{ react: scrollCode }} />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>
            While there is something to scroll to, Tab reaches the list and shows a focus ring.
            The arrow keys, Page Up and Page Down scroll it, and Home and End go to the first and
            last item.
          </li>
          <li>
            Screen readers say &ldquo;item 512 of 10,000&rdquo;, though only a few rows are on the
            page.
          </li>
          <li>
            With <code className={code}>role=&quot;log&quot;</code> new messages are read out, but
            only while the reader is at the end. Old ones that come into view while scrolling back
            are not taken for new.
          </li>
          <li>The row with the keyboard focus stays on the page when it scrolls out of view.</li>
          <li>For people who asked their system for less motion, the list jumps instead of gliding.</li>
        </ul>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The rows are yours, and so is the frame, through{' '}
          <code className={code}>className</code>. The one thing the list draws itself is the ring
          around it when it has the keyboard focus, and that is a custom property.
        </p>
        <VirtualListExamples section="branded" />
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={virtualListProps} />
      </section>
    </div>
  )
}
