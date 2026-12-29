// @vitest-environment jsdom
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { initThreadViews } from '../src/thread-view-client.js'

/** The markup ThreadView.astro renders, with only the attributes the script reads. */
const MARKUP = `<div data-rfr-thread-view>
  <button data-rfr-thread-reaction data-message-id="m1" data-emoji="🎉"><span>🎉 1</span></button>
  <button data-rfr-thread-reply data-message-id="m1">Reply</button>
  <a data-rfr-thread-attachment="a1" data-message-id="m1" href="/files/a.pdf" target="_blank"><span>a.pdf</span></a>
  <p>Text</p>
  <button data-rfr-thread-replies aria-expanded="false" aria-controls="answers">2 replies<svg data-rfr-thread-replies-icon class="rotate-0" data-open-class="rotate-180"></svg></button>
  <div id="answers" hidden>Answers</div>
</div>`

const heard = vi.fn()
let thread: HTMLElement

beforeEach(() => {
  document.body.innerHTML = MARKUP
  thread = document.querySelector('[data-rfr-thread-view]')!
  heard.mockClear()
  for (const name of ['react', 'reply', 'attachment'])
    thread.addEventListener(name, (event) => heard(name, (event as CustomEvent).detail))
  initThreadViews()
})

/** Clicks and says whether the browser would still follow the link. */
function click(selector: string): boolean {
  let follows = true
  const settle = (event: Event) => {
    follows = !event.defaultPrevented
    // jsdom does not navigate.
    event.preventDefault()
  }
  window.addEventListener('click', settle, { once: true })
  thread.querySelector(selector)!.dispatchEvent(new MouseEvent('click', { bubbles: true, cancelable: true }))
  return follows
}

describe('initThreadViews', () => {
  it('says which reaction and which Reply was clicked', () => {
    click('[data-emoji] span')
    click('[data-rfr-thread-reply]')
    click('p')
    expect(heard.mock.calls).toEqual([
      ['react', { messageId: 'm1', emoji: '🎉' }],
      ['reply', { messageId: 'm1' }],
    ])
  })

  it('says which attachment was clicked, and lets the link open', () => {
    expect(click('a span')).toBe(true)
    expect(heard).toHaveBeenCalledWith('attachment', { messageId: 'm1', attachmentId: 'a1', href: '/files/a.pdf' })
  })

  it('keeps the link from opening when the page takes the click over', () => {
    thread.addEventListener('attachment', (event) => event.preventDefault())
    expect(click('a')).toBe(false)
  })

  it('shows the answers to a message, and hides them again', () => {
    const button = thread.querySelector('[data-rfr-thread-replies]')!
    const answers = document.getElementById('answers')!
    const state = () => [answers.hidden, button.getAttribute('aria-expanded'), button.querySelector('svg')!.getAttribute('class')]
    click('[data-rfr-thread-replies] svg')
    expect(state()).toEqual([false, 'true', 'rotate-180'])
    click('[data-rfr-thread-replies]')
    expect(state()).toEqual([true, 'false', 'rotate-0'])
    expect(heard).not.toHaveBeenCalled()
  })

  it('listens once, however often it is called', () => {
    initThreadViews()
    click('[data-rfr-thread-reply]')
    expect(heard).toHaveBeenCalledTimes(1)
  })
})

describe('an author picture that does not load', () => {
  it('gives way to the initial', () => {
    thread.insertAdjacentHTML(
      'beforeend',
      '<img data-rfr-thread-avatar="G" data-initial-class="initial" src="/missing.png" alt="Grace">',
    )
    thread.querySelector('img')!.dispatchEvent(new Event('error'))
    expect(thread.querySelector('img')).toBeNull()
    expect(thread.querySelector('.initial')?.textContent).toBe('G')
  })
})
