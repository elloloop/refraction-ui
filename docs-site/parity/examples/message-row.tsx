import * as React from 'react'
import { Avatar, AvatarFallback } from '@refraction-ui/react-avatar'
import { MessageRow, type MessageRowAction } from '@refraction-ui/react-message-row'
import type { Examples } from '../main'

const icon = (path: string) => (
  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
    <path d={path} />
  </svg>
)
const nothing = () => {}
const actions: MessageRowAction[] = [
  { icon: icon('M9 17l-5-5 5-5M4 12h16v6'), label: 'Reply', onSelected: nothing },
  { icon: icon('M4 20h4L20 8l-4-4L4 16z'), label: 'Edit', onSelected: nothing },
  { icon: icon('M5 12h14M12 5v14'), label: 'Add to notes', onSelected: nothing },
  { icon: icon('M4 4h16v16H4z'), label: 'Save for later', onSelected: nothing },
  { icon: icon('M4 7h16M6 7l1 13h10l1-13M9 7V4h6v3'), label: 'Delete', onSelected: nothing, destructive: true },
]
const face = (initials: string) => (
  <Avatar>
    <AvatarFallback>{initials}</AvatarFallback>
  </Avatar>
)

const examples: Examples = {
  states: () => (
    <div style={{ paddingTop: 16 }}>
      <MessageRow authorName="Ada Lovelace" avatar={face('AL')} timestamp="10:42" body="The draft is ready for you." actions={actions} />
      <MessageRow authorName="Ada Lovelace" timestamp="10:43" continuation body="I put the figures at the end." actions={actions} />
      <MessageRow authorName="Grace Hopper" avatar={face('GH')} timestamp="10:45" outgoing body="Thank you, reading it now." actions={actions} />
    </div>
  ),
  extras: () => (
    <div>
      <MessageRow
        authorName="Ada Lovelace"
        avatar={face('AL')}
        timestamp="10:42"
        labels={<span>Forwarded</span>}
        quote="Can we move the review to Friday?"
        body="Friday works for me."
        editedLabel="(edited)"
        status="Read"
        footer={<span>3 replies</span>}
      />
      <MessageRow
        authorName="Grace Hopper"
        avatar={face('GH')}
        timestamp="10:45"
        outgoing
        quote="Friday works for me."
        body="Booked."
        editedLabel="(edited)"
        status="Sent"
        footer={<span>1 reply</span>}
      />
    </div>
  ),
  removed: () => (
    <div>
      <MessageRow authorName="Ada Lovelace" avatar={face('AL')} timestamp="10:42" tombstone actions={actions} />
      <MessageRow authorName="Grace Hopper" avatar={face('GH')} timestamp="10:45" highlighted body="This is the message you jumped to." />
    </div>
  ),
  tappable: () => (
    <div>
      <MessageRow authorName="Ada Lovelace" avatar={face('AL')} timestamp="10:42" body="Open the minutes" onTap={nothing} />
    </div>
  ),
  long: () => (
    <div style={{ paddingTop: 16 }}>
      <MessageRow
        authorName="Ada Augusta King, Countess of Lovelace, of the analytical engine"
        avatar={face('AL')}
        timestamp="10:42"
        body={'A long message that has to go onto several lines, because it says a great many things about the engine.\nAnd a second line.\nhttps://example.com/averyveryveryveryveryveryveryveryveryveryveryverylongaddress'}
      />
      <MessageRow authorName="Grace Hopper" timestamp="10:45" body="no avatar here" actions={actions.slice(0, 2)} />
    </div>
  ),
  rtl: () => (
    <div dir="rtl" style={{ paddingTop: 16 }}>
      <MessageRow authorName="Ada Lovelace" avatar={face('AL')} timestamp="10:42" quote="متى؟" body="المسودة جاهزة." actions={actions} />
      <MessageRow authorName="Grace Hopper" avatar={face('GH')} timestamp="10:45" outgoing body="شكرا." actions={actions} />
    </div>
  ),
}
export default examples
