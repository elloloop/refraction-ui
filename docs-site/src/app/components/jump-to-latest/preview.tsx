import { JumpToLatest, type JumpToLatestController } from '@refraction-ui/react-jump-to-latest'

/** A reader who scrolled back while three messages arrived. */
const away: JumpToLatestController = {
  atEnd: false,
  newCount: 3,
  firstUnreadKey: null,
  firstUnreadIndex: null,
  jump: () => {},
  jumpToFirstUnread: () => {},
  getScrollElement: () => null,
}

const messages = [
  { id: 'm1', author: 'Ada', text: 'The deploy finished.' },
  { id: 'm2', author: 'Grace', text: 'Dashboards look healthy.' },
  { id: 'm3', author: 'Alan', text: 'Closing the incident channel.' },
]

/** What the components page shows for JumpToLatest. */
export default function Preview() {
  return (
    <div className="relative w-full max-w-72 overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-card pb-12">
      {messages.map((message) => (
        <p key={message.id} className="px-4 pt-3 text-sm text-foreground">
          <span className="font-semibold">{message.author}</span> {message.text}
        </p>
      ))}
      <div className="absolute inset-x-0 bottom-2 flex justify-center [--rfr-jump-to-latest-height:2.25rem]">
        <JumpToLatest controller={away} />
      </div>
    </div>
  )
}
