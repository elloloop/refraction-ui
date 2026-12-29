// @vitest-environment jsdom
import { afterEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import type { ConversationConfig } from '@refraction-ui/conversation'
import { Chat, type ChatProps } from '../src/chat.js'
import { Composer, type ComposerProps } from '../src/composer.js'
import { useConversation } from '../src/use-conversation.js'

Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true })

const NOW = new Date('2024-01-01T12:00:00Z')
const me = { id: 'u1', name: 'Ada' }
const assistant = { id: 'asst', name: 'Assistant' }

const config: ConversationConfig = {
  now: () => NOW,
  currentUser: me,
  assistant,
  activeConversationId: 'c1',
  conversations: [
    { id: 'c1', title: 'First chat', createdAt: NOW, updatedAt: NOW },
    { id: 'c2', title: 'Second chat', createdAt: NOW, updatedAt: NOW },
  ],
  messages: {
    c1: [
      { id: 'm1', conversationId: 'c1', role: 'user', author: me, content: 'Use **this**:\n\n```ts\nconst a = 1\n```', timestamp: NOW, status: 'sent' },
      {
        id: 'm2',
        conversationId: 'c1',
        role: 'assistant',
        author: assistant,
        content: 'Thanks',
        timestamp: NOW,
        status: 'sent',
        parentId: 'm1',
        reactions: [{ emoji: '🎉', count: 1, userReacted: true }],
      },
      { id: 'm3', conversationId: 'c1', role: 'user', author: me, content: 'Lost', timestamp: NOW, status: 'error', error: 'No connection.' },
    ],
  },
}

let root: Root | undefined

afterEach(async () => {
  if (root) await act(async () => { root!.unmount() })
  root = undefined
  document.body.replaceChildren()
})

async function render(node: React.ReactNode) {
  const host = document.createElement('div')
  document.body.appendChild(host)
  root = createRoot(host)
  await act(async () => { root!.render(node) })
}

function Harness(props: Partial<ChatProps>) {
  return <Chat currentUserId="u1" {...props} conversation={useConversation(config)} />
}

const button = (name: string, within: ParentNode = document) =>
  [...within.querySelectorAll('button')].find((b) => (b.getAttribute('aria-label') ?? b.textContent) === name)!
const message = (id: string) => document.querySelector<HTMLElement>(`[data-message-id="${id}"]`)!
const click = (element: Element) => act(async () => { element.dispatchEvent(new MouseEvent('click', { bubbles: true })) })
const press = (element: Element, key: string) =>
  act(async () => {
    element.dispatchEvent(new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true }))
    element.dispatchEvent(new KeyboardEvent('keyup', { key, bubbles: true }))
  })

describe('the list of conversations', () => {
  it('has a button for each conversation, and its delete button beside it, not in it', async () => {
    await render(<Harness />)
    const entry = document.querySelector<HTMLButtonElement>('button[aria-current="true"]')!
    expect(entry.textContent).toContain('First chat')
    expect(entry.querySelector('button')).toBeNull()
    expect(button('Delete First chat').closest('[aria-current]')).toBeNull()

    const second = [...document.querySelectorAll('button')].find((b) => b.textContent?.startsWith('Second chat'))!
    expect(second.hasAttribute('aria-current')).toBe(false)
    await click(second)
    expect(document.querySelector('button[aria-current="true"]')!.textContent).toContain('Second chat')
  })
})

describe('a message', () => {
  it('quotes the message it answers in plain words', async () => {
    await render(<Harness />)
    const quote = [...message('m2').querySelectorAll('button')].find((b) => b.textContent?.startsWith('Ada'))!
    expect(quote.textContent).toBe('AdaUse this: const a = 1')
  })

  it('says which reactions are the reader’s', async () => {
    await render(<Harness />)
    expect(button('🎉 1').getAttribute('aria-pressed')).toBe('true')
  })

  it('says under the bubble, not in it, that it was not sent', async () => {
    await render(<Harness />)
    const alert = message('m3').querySelector('[role="alert"]')!
    expect(alert.textContent).toBe('No connection.')
    expect(alert.className).toContain('--destructive-text')
    expect(alert.parentElement!.className).not.toContain('--rfr-conversation-bubble-bg')
  })

  it('offers its reactions in a group that Escape closes, and keeps the focus', async () => {
    await render(<Harness />)
    const react = button('React', message('m2'))
    expect(react.getAttribute('aria-expanded')).toBe('false')
    await click(react)
    expect(react.getAttribute('aria-expanded')).toBe('true')
    const group = message('m2').querySelector('[role="group"][aria-label="Add a reaction"]')!
    expect(group.querySelectorAll('button')).toHaveLength(6)

    await press(group.querySelector('button')!, 'Escape')
    expect(message('m2').querySelector('[role="group"]')).toBeNull()
    expect(document.activeElement).toBe(react)

    await click(react)
    await click(button('👍', message('m2')))
    expect(button('👍 1', message('m2')).getAttribute('aria-pressed')).toBe('true')
    expect(message('m2').querySelector('[role="group"]')).toBeNull()
    expect(document.activeElement).toBe(react)
  })

  it('closes the reactions when somebody presses elsewhere', async () => {
    await render(<Harness />)
    await click(button('React', message('m2')))
    await act(async () => { message('m1').dispatchEvent(new Event('pointerdown', { bubbles: true })) })
    expect(message('m2').querySelector('[role="group"]')).toBeNull()
  })

  it('is edited in a field with a name, and saved or left as it was', async () => {
    await render(<Harness />)
    await click(button('Edit', message('m3')))
    const field = document.querySelector<HTMLTextAreaElement>('textarea[aria-label="Edit message"]')!
    expect(field.value).toBe('Lost')
    // Enter is for the word that is being composed.
    await act(async () => { field.dispatchEvent(new KeyboardEvent('keydown', { key: 'Enter', isComposing: true, bubbles: true })) })
    expect(document.contains(field)).toBe(true)
    await click(button('Cancel', message('m3')))
    expect(document.querySelector('textarea[aria-label="Edit message"]')).toBeNull()

    await click(button('Edit', message('m3')))
    await typeInto(document.querySelector<HTMLTextAreaElement>('textarea[aria-label="Edit message"]')!, 'Found')
    await click(button('Save', message('m3')))
    expect(message('m3').textContent).toContain('Found')
    expect(message('m3').textContent).toContain('(edited)')
  })
})

function typeInto(field: HTMLTextAreaElement, text: string) {
  return act(async () => {
    Object.getOwnPropertyDescriptor(HTMLTextAreaElement.prototype, 'value')!.set!.call(field, text)
    field.setSelectionRange(text.length, text.length)
    field.dispatchEvent(new Event('input', { bubbles: true }))
  })
}

describe('the emojis under React', () => {
  it('open towards the end under the message of somebody else', async () => {
    await render(<Harness />)
    await click(button('React', message('m2')))
    const group = document.querySelector<HTMLElement>('[aria-label="Add a reaction"]')!
    expect(group.className.split(' ')).toContain('start-0')
  })
})

describe('threads', () => {
  it('open beside the messages, and close with a button that has a name', async () => {
    await render(<Harness />)
    await click(button('1 reply', message('m1')))
    const thread = document.querySelector<HTMLElement>('[aria-label="Thread"]')!
    expect(thread.textContent).toContain('Thread · 1 reply')
    await click(button('Reply', thread.querySelector('[data-message-id="m2"]')!))
    expect(thread.textContent).toContain('Replying to Assistant')
    await click(button('Close thread'))
    expect(document.querySelector('[aria-label="Thread"]')).toBeNull()
  })

  it('counts no replies in the heading of a thread without any', async () => {
    await render(<Harness />)
    await click(button('Threads'))
    await click(button('Reply', message('m3')))
    const thread = document.querySelector<HTMLElement>('[aria-label="Thread"]')!
    expect(thread.firstElementChild!.textContent).toBe('Thread')
  })

  it('says which way of threading is chosen', async () => {
    await render(<Harness />)
    expect(button('Inline').getAttribute('aria-pressed')).toBe('true')
    await click(button('Threads'))
    expect(button('Inline').getAttribute('aria-pressed')).toBe('false')
    expect(button('Threads').getAttribute('aria-pressed')).toBe('true')
  })
})

describe('the composer', () => {
  const field = () => document.querySelector<HTMLTextAreaElement>('textarea[aria-label="Message"]')!
  const menu = () => document.querySelector<HTMLElement>('[role="listbox"]')
  const composer = (props: Partial<ComposerProps> = {}) => render(<Composer onSubmit={() => {}} {...props} />)

  it('names the menu and tells the field which row is active', async () => {
    await composer({ slashCommands: [{ id: 'a', label: 'First', insertText: 'one' }, { id: 'b', label: 'Second', insertText: 'two' }] })
    await typeInto(field(), '/')
    expect(menu()!.getAttribute('aria-label')).toBe('Commands')
    expect(field().getAttribute('aria-controls')).toBe(menu()!.id)
    await press(field(), 'ArrowDown')
    const active = menu()!.querySelector('[aria-selected="true"]')!
    expect(active.textContent).toBe('Second')
    expect(field().getAttribute('aria-activedescendant')).toBe(active.id)
  })

  it('keeps Enter for the word that is being composed', async () => {
    const onSubmit = vi.fn()
    await composer({ onSubmit })
    await typeInto(field(), 'にほん')
    const enter = (isComposing: boolean) =>
      act(async () => { field().dispatchEvent(new KeyboardEvent('keydown', { key: 'Enter', isComposing, bubbles: true, cancelable: true })) })
    await enter(true)
    expect(onSubmit).not.toHaveBeenCalled()
    await enter(false)
    expect(onSubmit).toHaveBeenCalledWith('にほん', undefined)
  })

  it('stays closed after Escape until something else is typed', async () => {
    await composer({ slashCommands: [{ id: 'a', label: 'First', insertText: 'one' }] })
    await typeInto(field(), '/')
    await press(field(), 'Escape')
    expect(menu()).toBeNull()
    await typeInto(field(), '/f')
    expect(menu()).not.toBeNull()
  })

  it('shows the picture of a person who has one', async () => {
    await composer({ mentions: [{ id: 'a', label: 'Ada', avatarUrl: 'data:image/png;base64,AA==' }, { id: 'g', label: 'Grace' }] })
    await typeInto(field(), '@')
    const [ada, grace] = menu()!.querySelectorAll('[role="option"]')
    expect(ada.querySelector('img')!.getAttribute('src')).toContain('data:image/png')
    expect(ada.textContent).toBe('Ada')
    expect(grace.querySelector('img')).toBeNull()
  })

  it('shows an error whole, with a button to try again', async () => {
    const onRetry = vi.fn()
    await composer({ error: 'The answer did not arrive.', onRetry })
    const alert = document.querySelector('[role="alert"]')!
    expect(alert.innerHTML).not.toContain('truncate')
    await click(button('Retry'))
    expect(onRetry).toHaveBeenCalledOnce()
  })

  it('names the button that removes a file', async () => {
    URL.createObjectURL = () => 'blob:picture'
    await composer()
    const input = document.querySelector<HTMLInputElement>('input[type="file"]')!
    Object.defineProperty(input, 'files', { value: [new File(['x'], 'picture.png', { type: 'image/png' })], configurable: true })
    await act(async () => { input.dispatchEvent(new Event('change', { bubbles: true })) })
    expect(document.body.textContent).toContain('picture.png')
    await click(button('Remove picture.png'))
    expect(document.body.textContent).not.toContain('picture.png')
  })
})

describe('names in a chat', () => {
  it('read the way their own letters do', async () => {
    await render(<Harness />)
    for (const name of ['First chat', 'Assistant', 'Ada']) {
      const found = [...document.querySelectorAll('span')].filter((span) => span.textContent === name)
      expect(found.length).toBeGreaterThan(0)
      for (const span of found) expect(span.getAttribute('dir')).toBe('auto')
    }
  })
})
