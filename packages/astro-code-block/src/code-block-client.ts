import { codeBlockCopiedDuration, codeBlockCopyIconPaths, codeBlockCopyLabels } from '@refraction-ui/code-block'
import { copyText } from '@refraction-ui/shared'

const timers = new WeakMap<Element, ReturnType<typeof setTimeout>>()

function show(button: Element, state: keyof typeof codeBlockCopyLabels): void {
  button.toggleAttribute('data-copied', state === 'copied')
  button.querySelector('path')?.setAttribute('d', codeBlockCopyIconPaths[state])
  const label = button.querySelector('[aria-live]')
  if (label) label.textContent = codeBlockCopyLabels[state]
}

async function onClick(event: MouseEvent): Promise<void> {
  const button = event.target instanceof Element && event.target.closest('[data-rfr-code-copy]')
  if (!button || !(await copyText(button.getAttribute('data-rfr-code-copy') ?? ''))) return
  clearTimeout(timers.get(button))
  show(button, 'copied')
  timers.set(button, setTimeout(() => show(button, 'copy'), codeBlockCopiedDuration))
}

/** Lets the copy buttons of the Astro `CodeBlock` work, those of a page that comes later too. */
export function initCodeBlocks(): void {
  // The same function again is no second listener.
  document.addEventListener('click', onClick)
}
