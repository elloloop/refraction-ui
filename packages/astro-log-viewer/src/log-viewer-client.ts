import {
  formatLogLines,
  formatLogTime,
  logViewerCopiedDuration,
  logViewerCopyIconPaths,
  logViewerLabels,
  type LogLine,
} from '@refraction-ui/log-viewer'
import { copyText } from '@refraction-ui/shared'

const timers = new WeakMap<Element, ReturnType<typeof setTimeout>>()
const text = (node: Node | null | undefined) => node?.textContent ?? ''

/** The entries that are shown, or all of them. */
const entriesOf = (viewer: Element, which = '') => [...viewer.querySelectorAll<HTMLElement>(`[data-rfr-log-level]${which}`)]

function readLine(entry: Element): LogLine {
  const [time, level, words] = entry.children
  const data = words?.firstElementChild
  // The message is the text before the data.
  const message = words?.firstChild === data ? '' : text(words?.firstChild)
  return { time: text(time), level: text(level), message, ...(data && { data: text(data) }) }
}

function toggleLevel(viewer: Element, filter: Element): void {
  const isShown = filter.getAttribute('aria-pressed') !== 'true'
  filter.setAttribute('aria-pressed', String(isShown))
  const level = filter.getAttribute('data-rfr-log-filter')
  for (const entry of entriesOf(viewer)) if (entry.dataset.rfrLogLevel === level) entry.hidden = !isShown

  const isEmpty = entriesOf(viewer, ':not([hidden])').length === 0
  const list = viewer.querySelector<HTMLElement>('[role=log]')
  if (list) list.hidden = isEmpty
  if (list?.nextElementSibling instanceof HTMLElement) list.nextElementSibling.hidden = !isEmpty
  viewer.querySelector('[data-rfr-log-copy]')?.toggleAttribute('disabled', isEmpty)
}

function showCopied(button: Element, copied: boolean): void {
  button.toggleAttribute('data-copied', copied)
  button.querySelector('path')?.setAttribute('d', logViewerCopyIconPaths[copied ? 'copied' : 'copy'])
  if (button.nextElementSibling) button.nextElementSibling.textContent = copied ? logViewerLabels.copied : ''
}

async function onClick(event: MouseEvent): Promise<void> {
  const button = event.target instanceof Element && event.target.closest('[data-rfr-log-filter], [data-rfr-log-copy]')
  const viewer = button && button.closest('[data-rfr-log-viewer]')
  if (!button || !viewer) return
  if (button.hasAttribute('data-rfr-log-filter')) return toggleLevel(viewer, button)
  if (!(await copyText(formatLogLines(entriesOf(viewer, ':not([hidden])').map(readLine))))) return
  clearTimeout(timers.get(button))
  showCopied(button, true)
  timers.set(button, setTimeout(() => showCopied(button, false), logViewerCopiedDuration))
}

/**
 * Lets the buttons of the Astro `LogViewer` work, and puts its times into the
 * time zone of the reader, which the server did not know.
 */
export function initLogViewers(): void {
  for (const time of document.querySelectorAll<HTMLTimeElement>('[data-rfr-log-level] > time[datetime]')) time.textContent = formatLogTime(time.dateTime)
  // The same function again is no second listener.
  document.addEventListener('click', onClick)
}
