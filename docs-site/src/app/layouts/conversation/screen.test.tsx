// @vitest-environment jsdom
import * as React from 'react'
import { act, cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import ConversationScreen from './screen'

const button = (name: string | RegExp) => screen.getByRole('button', { name })
const press = (name: string | RegExp) => fireEvent.click(button(name))
const later = (ms: number) => act(() => vi.advanceTimersByTime(ms))
const messages = () => screen.getByRole('log', { name: /^Messages in/ })
const field = () => screen.getByRole<HTMLTextAreaElement>('textbox', { name: 'Message' })
const thread = () => within(screen.getByRole('complementary', { name: 'Thread' }))
const rowOf = (text: string | RegExp) => within(messages()).getByText(text).closest<HTMLElement>('[role="article"]')!
const conversationRow = (name: RegExp) => within(screen.getByRole('navigation', { name: 'Conversations' })).getByRole('button', { name })

function write(text: string, into = field()) {
  fireEvent.change(into, { target: { value: text } })
  fireEvent.keyDown(into, { key: 'Enter' })
}

/** jsdom lays nothing out, so a test says how high things are. */
function layOut(element: HTMLElement, { scrollHeight, clientHeight, scrollTop }: Record<'scrollHeight' | 'clientHeight' | 'scrollTop', number>) {
  Object.defineProperties(element, {
    scrollHeight: { configurable: true, value: scrollHeight },
    clientHeight: { configurable: true, value: clientHeight },
    scrollTop: { configurable: true, writable: true, value: scrollTop },
  })
}

beforeEach(() => {
  vi.useFakeTimers()
})

afterEach(() => {
  cleanup()
  vi.useRealTimers()
  vi.unstubAllGlobals()
  vi.restoreAllMocks()
})

describe('ConversationScreen', () => {
  it.each([
    ['ready', 'Website relaunch'],
    ['loading', 'Website relaunch'],
    ['empty', 'Leila Haddad'],
    ['error', 'Website relaunch'],
  ] as const)('has one main heading and a composer when it is %s', (state, title) => {
    render(<ConversationScreen state={state} />)
    expect(screen.getAllByRole('heading', { level: 1 }).map((heading) => heading.textContent)).toEqual([title])
    expect(field()).toBeTruthy()
  })

  it('groups messages by day and by sender, and marks where the new ones start', () => {
    render(<ConversationScreen />)
    expect(within(messages()).getAllByRole('separator').map((line) => line.textContent)).toEqual(['Yesterday', 'Today', 'New'])

    // The name is on the first message of a group. On the next one only a screen reader gets it.
    const nameIn = (text: RegExp) => within(rowOf(text)).getByText(/Lindqvist|Costa/).className
    expect(nameIn(/new product pages are ready/)).not.toContain('sr-only')
    expect(nameIn(/read the delivery text most of all/)).toContain('sr-only')

    const firstNew = rowOf(/much clearer/)
    expect(firstNew.previousElementSibling?.textContent).toBe('New')
  })

  it('sends a message, shows that it is on its way, and gets an answer', () => {
    render(<ConversationScreen />)
    write('No reason. Go ahead.')
    expect(field().value).toBe('')
    expect(rowOf('No reason. Go ahead.').textContent).toContain('Sending…')
    expect(within(messages()).queryByText('New')).toBeNull()

    later(700)
    expect(rowOf('No reason. Go ahead.').textContent).not.toContain('Sending…')
    expect(screen.getByText('Maya is writing…')).toBeTruthy()

    later(2200)
    expect(rowOf(/14:00 it is/)).toBeTruthy()
    expect(screen.queryByText('Maya is writing…')).toBeNull()
  })

  it('keeps a message that was not sent, and sends it again', () => {
    vi.spyOn(navigator, 'onLine', 'get').mockReturnValue(false)
    render(<ConversationScreen />)
    write('Are the photos here?')
    later(700)
    const row = within(rowOf('Are the photos here?'))
    expect(row.getByText('Not sent')).toBeTruthy()

    vi.spyOn(navigator, 'onLine', 'get').mockReturnValue(true)
    fireEvent.click(row.getByRole('button', { name: 'Try again' }))
    expect(row.getByText('Sending…')).toBeTruthy()
    later(700)
    expect(row.queryByText('Sending…')).toBeNull()
    expect(row.queryByText('Not sent')).toBeNull()
  })

  it('deletes a message that was not sent', () => {
    render(<ConversationScreen />)
    expect(conversationRow(/Website relaunch/).textContent).toContain('Not sent')
    press('Delete')
    expect(within(messages()).queryByText(/changed the returns page/)).toBeNull()
    expect(conversationRow(/Website relaunch/).textContent).not.toContain('Not sent')
  })

  it('writes the answer of the assistant word by word, and can be stopped', () => {
    render(<ConversationScreen />)
    fireEvent.click(conversationRow(/Assistant/))
    expect(within(messages()).getByText('Writing…')).toBeTruthy()
    expect(messages().getAttribute('aria-busy')).toBe('true')
    expect(within(messages()).queryByText(/voucher/)).toBeNull()

    press('Stop')
    later(10_000)
    expect(within(messages()).queryByText(/voucher/)).toBeNull()

    press('Continue')
    later(10_000)
    expect(within(messages()).getByText(/voucher/)).toBeTruthy()
    expect(within(messages()).getAllByRole('listitem')).toHaveLength(2)
    expect(messages().getAttribute('aria-busy')).toBe('false')
    expect(button('Send')).toBeTruthy()
  })

  it('opens a thread beside the messages, replies in it and closes it', () => {
    render(<ConversationScreen />)
    press(/^3 replies/)
    expect(thread().getByText(/size table is cut off/)).toBeTruthy()
    expect(thread().getByText('Which phone is it?')).toBeTruthy()

    write('It looks right on mine now.', thread().getByRole<HTMLTextAreaElement>('textbox', { name: 'Reply' }))
    expect(thread().getByText('It looks right on mine now.')).toBeTruthy()
    expect(within(messages()).queryByText('It looks right on mine now.')).toBeNull()

    press('Close thread')
    expect(screen.queryByRole('complementary', { name: 'Thread' })).toBeNull()
    expect(document.activeElement).toBe(button(/^4 replies/))
  })

  it('starts a new conversation with openers that fill the composer and do not send', () => {
    render(<ConversationScreen />)
    press('New conversation')
    fireEvent.click(within(screen.getByRole('dialog')).getByRole('button', { name: /Leila Haddad/ }))
    expect(screen.getByRole('heading', { name: 'Say hello to Leila' })).toBeTruthy()

    press('Can you help me with something?')
    expect(field().value).toBe('Can you help me with something?')
    expect(within(messages()).queryAllByRole('article')).toHaveLength(0)

    press('Send')
    expect(within(messages()).getAllByRole('article')).toHaveLength(1)
    expect(screen.queryByRole('heading', { name: 'Say hello to Leila' })).toBeNull()
  })

  it('keeps what was typed for each conversation', () => {
    render(<ConversationScreen />)
    fireEvent.change(field(), { target: { value: 'One thing about the' } })
    fireEvent.click(conversationRow(/Jonas Weber/))
    expect(field().value).toBe('')
    expect(conversationRow(/Website relaunch/).textContent).toContain('Draft: One thing about the')

    fireEvent.click(conversationRow(/Website relaunch/))
    expect(field().value).toBe('One thing about the')
  })

  it('finds a conversation by name, and says when there is none', () => {
    render(<ConversationScreen />)
    const search = screen.getByLabelText('Search conversations')
    fireEvent.change(search, { target: { value: 'jonas' } })
    expect(conversationRow(/Support rota/)).toBeTruthy()
    expect(within(screen.getByRole('navigation', { name: 'Conversations' })).queryByRole('button', { name: /Maya/ })).toBeNull()

    fireEvent.change(search, { target: { value: 'invoce' } })
    expect(screen.getByText('No conversation matches “invoce”')).toBeTruthy()
    fireEvent.click(within(screen.getByText('No conversation matches “invoce”').parentElement!).getByRole('button', { name: 'Clear search' }))
    expect(conversationRow(/Maya Lindqvist/)).toBeTruthy()
  })

  it('does not move a reader who is further up, and offers the way to the new message', () => {
    render(<ConversationScreen />)
    write('Is the text final?')
    const list = messages()
    layOut(list, { scrollHeight: 2000, clientHeight: 500, scrollTop: 1500 })
    fireEvent.scroll(list)
    list.scrollTop = 300
    fireEvent.scroll(list)
    expect(button('Jump to latest')).toBeTruthy()

    later(700 + 2200)
    expect(list.scrollTop).toBe(300)
    expect(button('1 new message')).toBeTruthy()
    expect(rowOf(/14:00 it is/).previousElementSibling?.textContent).toBe('New')
  })

  it('counts what comes in while a phone shows the list as unread', () => {
    render(<ConversationScreen />)
    write('No reason. Go ahead.')
    press('Back to conversations')
    later(700 + 2200)
    expect(conversationRow(/Website relaunch/).textContent).toContain('1 new message')

    fireEvent.click(conversationRow(/Website relaunch/))
    expect(conversationRow(/Website relaunch/).textContent).not.toContain('new message')
    expect(rowOf(/14:00 it is/).previousElementSibling?.textContent).toBe('New')
  })

  it('loads again after an error', () => {
    render(<ConversationScreen state="error" />)
    expect(screen.getByText('The messages did not load')).toBeTruthy()
    expect(field().disabled).toBe(true)
    press('Try again')
    expect(screen.getByRole('status', { name: 'Loading messages' })).toBeTruthy()
    later(900)
    expect(rowOf(/much clearer/)).toBeTruthy()
    expect(field().disabled).toBe(false)
  })

  it('opens the actions of a message in a sheet after a long press, and not when a mouse is held down', () => {
    render(<ConversationScreen />)
    const row = rowOf(/photos for the front page/)
    const hold = (pointerType: string) => {
      fireEvent.pointerDown(row, { button: 0, pointerType })
      later(1000)
      fireEvent.pointerUp(row, { button: 0, pointerType })
    }
    hold('mouse')
    expect(screen.queryByRole('dialog')).toBeNull()

    hold('touch')
    fireEvent.click(within(screen.getByRole('dialog')).getByRole('button', { name: 'Agree' }))
    expect(screen.queryByRole('dialog')).toBeNull()
    expect(within(row).getByRole('button', { name: /👍/ }).getAttribute('aria-pressed')).toBe('true')
  })

  it('is as high as what an open keyboard leaves of the window', () => {
    const viewport = Object.assign(new EventTarget(), { height: 844, scale: 1 })
    vi.stubGlobal('visualViewport', viewport)
    vi.stubGlobal('innerHeight', 844)
    render(<ConversationScreen />)
    const whole = screen.getByRole('main')
    expect(whole.style.height).toBe('')

    viewport.height = 508
    act(() => void viewport.dispatchEvent(new Event('resize')))
    expect(whole.style.height).toBe('508px')

    viewport.height = 844
    act(() => void viewport.dispatchEvent(new Event('resize')))
    expect(whole.style.height).toBe('')
  })
})
