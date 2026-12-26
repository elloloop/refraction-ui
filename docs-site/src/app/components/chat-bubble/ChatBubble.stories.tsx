import { ChatBubble, type ChatMessageStatus } from '@refraction-ui/react-chat-bubble'
import { at, film, picture, plan, sheet, sound } from './content'
import { Alone, ChatBubbleExamples } from './examples'

const meta = { title: 'Chat & AI/ChatBubble' }
export default meta

export const Basic = { render: () => <ChatBubbleExamples section="basic" /> }
export const Attachments = { render: () => <ChatBubbleExamples section="attachments" /> }
export const EmojiAndStickers = { render: () => <ChatBubbleExamples section="large" /> }
export const OpenYourself = { render: () => <ChatBubbleExamples section="open" /> }

const long =
  'A message long enough to run over several lines, so that the time goes below it, and with a word nobody can break: https://docs.example.dev/guides/messages/in/one/very/long/address/that/never/ends/anywhere\n\nA second paragraph.'

const statuses: ChatMessageStatus[] = ['sending', 'sent', 'delivered', 'read', 'failed']

function Side({ outgoing }: { outgoing: boolean }) {
  return (
    <>
      <ChatBubble outgoing={outgoing} authorName="Ada Lovelace" text="Short" createdAt={at(9, 5)} status="read" />
      <ChatBubble outgoing={outgoing} text={long} createdAt={at(9, 5)} status="failed" />
      <ChatBubble outgoing={outgoing} authorName="Ada Lovelace" attachments={[picture('noon')]} text="One picture" createdAt={at(9, 6)} status="sent" />
      <ChatBubble outgoing={outgoing} attachments={[picture('morning'), picture('evening')]} />
      <ChatBubble outgoing={outgoing} attachments={[picture('morning'), film, picture('evening')]} text="Three" />
      <ChatBubble outgoing={outgoing} attachments={[{ ...picture('noon'), id: 'gone', url: 'data:image/png;base64,AAAA' }]} text="Cannot be shown" />
      <ChatBubble outgoing={outgoing} authorName="Ada Lovelace" attachments={[plan, sheet, sound]} text="Files" createdAt={at(9, 7)} status="delivered" />
      <ChatBubble outgoing={outgoing} attachments={[{ ...plan, url: '' }]} />
      <ChatBubble outgoing={outgoing} text="🎉" createdAt={at(9, 8)} status="read" />
    </>
  )
}

/** Both sides with everything a message can hold; then every state of one, from right to left, and in a narrow place. */
export const Everything = {
  render: () => (
    <div className="w-[36rem] max-w-full space-y-8">
      <div>
        <Side outgoing={false} />
        <Side outgoing />
      </div>
      <div>
        {statuses.map((status) => (
          <ChatBubble key={status} outgoing text={status} createdAt={at(9, 5)} status={status} />
        ))}
      </div>
      <div dir="rtl">
        <ChatBubble authorName="Ada Lovelace" text="Short" createdAt={at(9, 5)} />
        <ChatBubble outgoing attachments={[plan, sound]} text="Files" createdAt={at(9, 7)} status="read" />
      </div>
      <div className="w-48">
        <ChatBubble authorName="Ada Lovelace, from the first floor" text={long} createdAt={at(9, 5)} />
        <ChatBubble outgoing attachments={[picture('noon'), plan]} createdAt={at(9, 7)} status="read" />
      </div>
      <Alone />
    </div>
  ),
}

/** A brand's own look, from custom properties alone. */
export const Branded = { render: () => <ChatBubbleExamples section="branded" /> }
