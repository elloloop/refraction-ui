/** The browser half of the Astro ThreadView: opens the answers, and tells the page what was clicked. */

/** Marks a thread that already listens. */
const INIT = 'data-rfr-thread-view-init'

/**
 * Wire every thread under `root` that is not wired yet. It shows and hides the
 * answers to a message, and sends, each with
 * its `detail` and bubbling:
 *
 * - `react` `{ messageId, emoji }`
 * - `reply` `{ messageId }`
 * - `attachment` `{ messageId, attachmentId, href }`; `preventDefault()` on it
 *   keeps the link from opening, for a page that opens the file itself
 */
export function initThreadViews(root: ParentNode = document): void {
  root.querySelectorAll<HTMLElement>('[data-rfr-thread-view]').forEach((thread) => {
    if (thread.hasAttribute(INIT)) return
    thread.setAttribute(INIT, '')
    thread.addEventListener('click', (event) => onClick(thread, event))
    // A picture that does not load says so to itself alone: heard on the way down.
    thread.addEventListener('error', showInitial, true)
  })
}

function onClick(thread: HTMLElement, event: MouseEvent): void {
  const target = event.target as Element
  const send = (name: string, detail: Record<string, string>, cancelable = false) =>
    thread.dispatchEvent(new CustomEvent(name, { detail, bubbles: true, cancelable }))
  const read = (el: Element, attribute: string) => el.getAttribute(attribute) ?? ''

  const replies = target.closest<HTMLElement>('[data-rfr-thread-replies]')
  if (replies) {
    toggleReplies(replies)
    return
  }
  const reaction = target.closest('[data-rfr-thread-reaction]')
  if (reaction) {
    send('react', { messageId: read(reaction, 'data-message-id'), emoji: read(reaction, 'data-emoji') })
    return
  }
  const reply = target.closest('[data-rfr-thread-reply]')
  if (reply) {
    send('reply', { messageId: read(reply, 'data-message-id') })
    return
  }
  const attachment = target.closest('[data-rfr-thread-attachment]')
  if (attachment) {
    const open = send(
      'attachment',
      {
        messageId: read(attachment, 'data-message-id'),
        attachmentId: read(attachment, 'data-rfr-thread-attachment'),
        href: read(attachment, 'href'),
      },
      true,
    )
    if (!open) event.preventDefault()
  }
}

/** The author's initial stands in for a picture that does not load. */
function showInitial(event: Event): void {
  const picture = event.target as Element
  const initial = picture.getAttribute('data-rfr-thread-avatar')
  if (initial === null) return
  const fallback = document.createElement('span')
  fallback.className = picture.getAttribute('data-initial-class') ?? ''
  fallback.textContent = initial
  picture.replaceWith(fallback)
}

function toggleReplies(button: HTMLElement): void {
  const answers = document.getElementById(button.getAttribute('aria-controls') ?? '')
  if (!answers) return
  answers.hidden = !answers.hidden
  button.setAttribute('aria-expanded', String(!answers.hidden))
  const icon = button.querySelector('[data-rfr-thread-replies-icon]')
  if (!icon) return
  // The arrow has one set of classes for each state.
  const other = icon.getAttribute('data-open-class') ?? ''
  icon.setAttribute('data-open-class', icon.getAttribute('class') ?? '')
  icon.setAttribute('class', other)
}
