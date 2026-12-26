import { describe, expect, it } from 'vitest'
import * as React from 'react'
import { renderToStaticMarkup } from 'react-dom/server'
import { MessageList, type MessageListItem } from '../src/index.js'

const render = (ui: React.ReactElement) => renderToStaticMarkup(ui)

const messages: MessageListItem[] = [
  { id: '1', role: 'system', content: 'Ada joined' },
  { id: '2', role: 'user', content: 'Is it done?', createdAt: new Date(2026, 0, 5, 9, 5) },
  { id: '3', role: 'assistant', content: 'Yes', authorName: 'Assistant', avatar: <i>A</i> },
]

/** The items of the list, one string for each. */
const items = (html: string) => html.split('<li').slice(1)

describe('MessageList', () => {
  it('is a list with one item for each message', () => {
    const html = render(<MessageList messages={messages} aria-label="Messages" />)
    expect(html).toMatch(/^<ul role="list" aria-label="Messages"/)
    expect(items(html)).toHaveLength(3)
  })

  it('puts the reader at the end, the answers at the start and the system in the middle', () => {
    const [system, user, assistant] = items(render(<MessageList messages={messages} />))
    expect(system).toContain('self-center')
    expect(system).toContain('--rfr-conversation-notice-bg')
    expect(system).not.toContain('--rfr-chat-bubble-bg')
    expect(user).toContain('justify-end')
    expect(user).toContain('data-outgoing="true"')
    expect(assistant).toContain('justify-start')
    expect(assistant).not.toContain('data-outgoing')
  })

  it('has the name above, the time below and the picture beside the bubble', () => {
    const [, user, assistant] = items(render(<MessageList messages={messages} />))
    expect(user).toMatch(/<time [^>]*row-start-3[^>]*>09:05<\/time>/)
    expect(assistant).toMatch(/row-start-1[^>]*>Assistant<\/div>/)
    expect(assistant).toContain('<i>A</i>')
  })

  it('shows files below the text, in the colours of the bubble', () => {
    const file = { id: 'f', name: 'plan.pdf', url: '/plan.pdf', type: 'application/pdf' }
    const html = render(<MessageList messages={[{ id: '1', role: 'user', content: 'Here', attachments: [file] }]} />)
    expect(html.indexOf('Here')).toBeLessThan(html.indexOf('plan.pdf'))
    expect(html).toContain('data-filled="true"')
    expect(html).toContain('href="/plan.pdf"')
  })

  it('takes content of your own, which may use the whole line', () => {
    const html = render(<MessageList messages={[{ id: '1', role: 'assistant', content: 'Hidden', customContent: <table /> }]} />)
    expect(html).toContain('<table>')
    expect(html).not.toContain('Hidden')
    expect(html).not.toContain('--rfr-conversation-bubble-max-width')
  })

  it('takes a drawing of your own for every message, also for those of the system', () => {
    const html = render(<MessageList messages={messages} renderMessage={({ id }) => <b>{id}</b>} />)
    expect(html.match(/<b>\d<\/b>/g)).toEqual(['<b>1</b>', '<b>2</b>', '<b>3</b>'])
  })

  it('says that an answer is on its way', () => {
    const html = render(<MessageList messages={messages} isLoading />)
    expect(items(html)).toHaveLength(4)
    expect(html).toContain('role="status" aria-label="Typing"')
    expect(render(<MessageList messages={[]} isLoading typingIndicator="Thinking" />)).toContain('<li>Thinking</li>')
  })

  it('shows what you give it while there is nothing to list', () => {
    expect(render(<MessageList messages={[]} emptyState="Say hello" />)).toBe('Say hello')
    expect(render(<MessageList messages={[]} emptyState="Say hello" isLoading />)).not.toContain('Say hello')
    expect(render(<MessageList messages={messages} emptyState="Say hello" />)).not.toContain('Say hello')
  })
})
