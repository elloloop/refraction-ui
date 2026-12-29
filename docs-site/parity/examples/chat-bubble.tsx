import * as React from 'react'
import { ChatBubble } from '@refraction-ui/react-chat-bubble'
import type { Examples } from '../main'

const at = (minute: number) => new Date(2024, 2, 5, 9, minute)
const picture = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAgAAAAFCAIAAAD38zoCAAAAEUlEQVR42mMIaDqBFTHQQQIAkoZAEdbA2ioAAAAASUVORK5CYII='
const open = () => {}
const shade = () => <div style={{ width: '100%', height: '100%', minHeight: 120, background: '#5082c8' }} />
const photo = (id: number) => ({ id: `p${id}`, name: `Photo ${id}`, url: `https://example.com/${id}.png`, type: 'image/png' })

const examples: Examples = {
  states: () => (
    <div>
      <ChatBubble authorName="Ada Lovelace" text="Are the figures ready?" createdAt={at(5)} />
      <ChatBubble outgoing text="Nearly. Give me ten minutes." createdAt={at(6)} status="read" />
      <ChatBubble text="Great." createdAt={at(7)} />
      <ChatBubble
        outgoing
        text="I checked every table twice and the totals now agree with the ledger, so you can send it to the whole team whenever you like."
        createdAt={at(8)}
        status="delivered"
      />
      <ChatBubble text={'First line\nSecond line'} />
    </div>
  ),
  statuses: () => (
    <div>
      {(['sending', 'sent', 'delivered', 'read', 'failed'] as const).map((status, i) => (
        <ChatBubble key={status} outgoing text={`Message ${status}`} createdAt={at(10 + i)} status={status} />
      ))}
    </div>
  ),
  emoji: () => (
    <div>
      <ChatBubble text="🎉" createdAt={at(5)} />
      <ChatBubble outgoing text="👍🔥" createdAt={at(6)} status="read" />
      <ChatBubble text="😀😀😀" />
      <ChatBubble outgoing text="🇮🇳" />
      <ChatBubble text="Well done 🎉" />
    </div>
  ),
  files: () => (
    <div>
      <ChatBubble
        authorName="Grace Hopper"
        attachments={[{ id: 'f', name: 'Quarterly report.pdf', url: 'https://example.com/report.pdf', type: 'application/pdf', size: 1258291 }]}
        createdAt={at(5)}
        onAttachmentClick={open}
      />
      <ChatBubble
        outgoing
        text="And the numbers behind it."
        attachments={[{ id: 's', name: 'ledger.xlsx', url: 'https://example.com/ledger.xlsx', type: 'application/vnd.ms-excel', size: 48200 }]}
        createdAt={at(6)}
        status="sent"
        onAttachmentClick={open}
      />
      <ChatBubble
        attachments={[{ id: 'a', name: 'note.m4a', url: 'https://example.com/note.m4a', type: 'audio/mp4', size: 204800 }]}
        createdAt={at(7)}
        onAttachmentClick={open}
      />
      <ChatBubble
        outgoing
        attachments={[{ id: 'b', name: 'reply.m4a', url: 'https://example.com/reply.m4a', type: 'audio/mp4' }]}
        createdAt={at(8)}
        onAttachmentClick={open}
      />
    </div>
  ),
  pictures: () => (
    <div>
      <ChatBubble
        authorName="Ada Lovelace"
        text="The harbour this morning."
        attachments={[{ id: 'd', name: 'Harbour', url: picture, type: 'image/png' }]}
        createdAt={at(5)}
      />
      <ChatBubble outgoing attachments={[{ id: 'm', name: 'Missing picture', url: '', type: 'image/png' }]} createdAt={at(6)} status="sent" />
      <ChatBubble attachments={[{ id: 'v', name: 'Clip', url: '', type: 'video/mp4', size: 5242880 }]} createdAt={at(7)} />
    </div>
  ),
  grid: () => (
    <div>
      <ChatBubble attachments={[1, 2, 3].map(photo)} renderImage={shade} createdAt={at(5)} />
      <ChatBubble outgoing attachments={[1, 2, 3, 4, 5, 6].map(photo)} renderImage={shade} createdAt={at(6)} status="read" />
    </div>
  ),
  long: () => (
    <div>
      <ChatBubble
        authorName="Ada Augusta King, Countess of Lovelace, writing from the analytical engine room"
        text="https://example.com/a/very/long/address/that/has/no/space/anywhere/in/it/at/all"
        createdAt={at(5)}
      />
      <ChatBubble
        outgoing
        attachments={[{ id: 'l', name: 'Minutes of the meeting about the second quarter forecast, final version.docx', url: '', type: 'application/msword', size: 900 }]}
        createdAt={at(6)}
      />
    </div>
  ),
  sticker: () => (
    <div>
      <ChatBubble
        sticker={{ id: 'dot', label: 'Green dot', kind: 'svg', source: '<svg viewBox="0 0 10 10"><circle cx="5" cy="5" r="5" fill="#2e9e5b"/></svg>' }}
        createdAt={at(5)}
      />
      <ChatBubble outgoing text="Nice one" createdAt={at(6)} status="sent" />
    </div>
  ),
  rtl: () => (
    <div dir="rtl">
      <ChatBubble authorName="Ada Lovelace" text="مرحبا، هل الأرقام جاهزة؟" createdAt={at(5)} />
      <ChatBubble outgoing text="نعم، تقريبا." createdAt={at(6)} status="read" />
      <ChatBubble
        attachments={[{ id: 'r', name: 'report.pdf', url: 'https://example.com/report.pdf', type: 'application/pdf', size: 1258291 }]}
        onAttachmentClick={open}
      />
    </div>
  ),
}
export default examples
