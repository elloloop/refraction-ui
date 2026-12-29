import * as React from 'react'
import { MessageList, type MessageListItem } from '@refraction-ui/react-conversation'
import { Avatar, AvatarFallback } from '@refraction-ui/react-avatar'
import type { Examples } from '../main'

const at = (minute: number) => new Date(2024, 2, 5, 9, minute)
const face = (letters: string) => (
  <Avatar>
    <AvatarFallback>{letters}</AvatarFallback>
  </Avatar>
)

const thread: MessageListItem[] = [
  { id: '0', role: 'system', content: 'Ada Lovelace joined the conversation' },
  { id: '1', role: 'user', content: 'Are the figures ready?', createdAt: at(5) },
  { id: '2', role: 'assistant', content: 'Nearly. Give me ten minutes.', createdAt: at(6), authorName: 'Grace Hopper', avatar: face('GH') },
  { id: '3', role: 'user', content: 'I checked every table twice and the totals now agree with the ledger, so you can send it to the whole team whenever you like.', createdAt: at(8), avatar: face('AL') },
  { id: '4', role: 'assistant', content: 'First line\nSecond line' },
]

const attachments: MessageListItem[] = [
  { id: '1', role: 'assistant', authorName: 'Grace Hopper', content: 'The report.', createdAt: at(5), attachments: [{ id: 'a', url: '#report', name: 'Quarterly report.pdf', type: 'application/pdf', size: 1258291 }] },
  { id: '2', role: 'user', createdAt: at(6), attachments: [{ id: 'b', url: '#ledger', name: 'ledger.xlsx', type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet', size: 48230 }] },
]

const long: MessageListItem[] = [
  { id: '0', role: 'system', content: 'This conversation is kept for thirty days and then it is removed for everybody who took part in it.' },
  { id: '1', role: 'assistant', authorName: 'Ada Augusta King, Countess of Lovelace, writing from the old library', avatar: face('AL'), content: 'https://example.com/a/very/long/address/that/has/no/space/anywhere/in/it/at/all', createdAt: at(5) },
]

const examples: Examples = {
  thread: () => <MessageList messages={thread} />,
  attachments: () => <MessageList messages={attachments} />,
  long: () => <MessageList messages={long} />,
  loading: () => <MessageList messages={[thread[1]!]} isLoading />,
  empty: () => <MessageList messages={[]} emptyState={<p style={{ margin: 0 }}>No messages yet</p>} />,
  custom: () => (
    <MessageList
      messages={[
        { id: '1', role: 'assistant', avatar: face('GH'), customContent: <div style={{ border: '1px solid hsl(var(--border))', padding: 12 }}>A card of your own</div>, createdAt: at(5) },
      ]}
    />
  ),
  rtl: () => (
    <div dir="rtl">
      <MessageList
        messages={[
          { id: '1', role: 'user', content: 'هل الأرقام جاهزة؟', createdAt: at(5) },
          { id: '2', role: 'assistant', authorName: 'Ada Lovelace', avatar: face('AL'), content: 'نعم، تقريبا.', createdAt: at(6) },
        ]}
      />
    </div>
  ),
}
export default examples
