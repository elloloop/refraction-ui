'use client'

import { ChatBubble } from '@refraction-ui/react-chat-bubble'
import { at, picture } from './content'

/** What the components page shows for ChatBubble. */
export default function Preview() {
  return (
    <div className="w-full max-w-72">
      <ChatBubble authorName="Grace Hopper" text="Is the hall booked?" createdAt={at(9, 41)} />
      <ChatBubble outgoing maxWidth={176} attachments={[picture('morning'), picture('evening')]} text="From nine" createdAt={at(9, 43)} status="read" />
    </div>
  )
}
