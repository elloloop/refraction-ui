import {
  conversationActionsVariants,
  conversationButtonVariants,
  conversationChipStyles,
  conversationEditFieldStyles,
  conversationEmojiButtonStyles,
  conversationEmojiMenuStyles,
  conversationIconButtonVariants,
  conversationIconPaths,
  conversationModeOptionVariants,
  conversationOwnColumnVariants,
} from '@refraction-ui/conversation'
import { enhanceUnicodeEmojiDisplay } from '@refraction-ui/emoji-picker'
import type { Format } from './chat-icons.js'

const QUICK_EMOJIS = ['👍', '❤️', '😂', '🎉', '👀', '🙏']

const SHORTCUTS: Record<string, Format> = { b: 'bold', i: 'italic', e: 'code', k: 'link' }

function button(className: string, text: string, onClick: () => void): HTMLButtonElement {
  const el = document.createElement('button')
  el.type = 'button'
  el.className = className
  el.textContent = text
  el.addEventListener('click', onClick)
  return el
}

/** Wraps the selected text, or starts its lines, with the markdown of one tool. */
function format(field: HTMLTextAreaElement, kind: Format) {
  const { value, selectionStart: start, selectionEnd: end } = field
  const selected = value.slice(start, end)
  let text: string
  if (kind === 'bold') text = `**${selected || 'bold'}**`
  else if (kind === 'italic') text = `*${selected || 'italic'}*`
  else if (kind === 'code') text = selected.includes('\n') ? `\n\`\`\`\n${selected}\n\`\`\`\n` : `\`${selected || 'code'}\``
  else if (kind === 'link') text = `[${selected || 'text'}](url)`
  else {
    const mark = { quote: '> ', ul: '- ', ol: '1. ' }[kind]
    const lines = (selected || 'item').split('\n').map((line) => mark + line)
    text = (start > 0 && value[start - 1] !== '\n' ? '\n' : '') + lines.join('\n')
  }
  field.setRangeText(text, start, end, 'end')
  // The address of a link is what is left to write.
  if (kind === 'link') field.setSelectionRange(field.selectionEnd - 4, field.selectionEnd - 4)
  field.focus()
  field.dispatchEvent(new Event('input', { bubbles: true }))
}

type Fire = (name: string, detail: Record<string, unknown>) => void

function initComposer(composer: HTMLElement, fire: Fire) {
  const field = composer.querySelector('textarea')
  const send = composer.querySelector<HTMLButtonElement>('[data-rfr-send]')
  const picker = composer.querySelector<HTMLInputElement>('input[type=file]')
  const chips = composer.querySelector<HTMLElement>('[data-rfr-attachments]')
  if (!field || !send) return
  let files: File[] = []

  const update = () => {
    send.disabled = !field.value.trim() && files.length === 0
    if (!chips) return
    chips.hidden = files.length === 0
    chips.replaceChildren(
      ...files.map((file) => {
        const chip = document.createElement('span')
        chip.className = conversationChipStyles
        const name = document.createElement('span')
        name.className = 'min-w-0 max-w-56 truncate'
        name.title = name.textContent = file.name
        const remove = button(conversationIconButtonVariants({ size: 'xs' }), '', () => {
          files = files.filter((one) => one !== file)
          update()
          field.focus()
        })
        remove.setAttribute('aria-label', `Remove ${file.name}`)
        remove.innerHTML = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="${conversationIconPaths.close}" /></svg>`
        chip.append(name, remove)
        return chip
      }),
    )
  }

  const submit = () => {
    if (send.disabled) return
    fire('send', { content: field.value.trim(), attachments: files })
    field.value = ''
    files = []
    update()
  }

  send.addEventListener('click', submit)
  field.addEventListener('input', update)
  field.addEventListener('keydown', (event) => {
    const kind = event.metaKey || event.ctrlKey ? SHORTCUTS[event.key.toLowerCase()] : undefined
    if (kind) {
      event.preventDefault()
      format(field, kind)
    } else if (event.key === 'Enter' && !event.shiftKey && !event.isComposing) {
      event.preventDefault()
      submit()
    }
  })
  picker?.addEventListener('change', () => {
    files = [...files, ...(picker.files ?? [])]
    picker.value = ''
    update()
  })
  composer.querySelector('[data-rfr-attach]')?.addEventListener('click', () => picker?.click())
  composer.querySelectorAll<HTMLElement>('[data-rfr-format]').forEach((tool) => {
    // The text stays selected while the button is pressed.
    tool.addEventListener('mousedown', (event) => event.preventDefault())
    tool.addEventListener('click', () => format(field, tool.dataset.rfrFormat as Format))
  })
  // The browser may have put an earlier draft back.
  update()
}

/** Puts a field with the text of a message in place of the message. */
function editMessage(row: HTMLElement, fire: Fire) {
  const column = row.querySelector<HTMLElement>('[data-rfr-chat-own-column]')
  const bubble = column?.querySelector<HTMLElement>('[data-rfr-chat-bubble]')
  if (!column || !bubble || bubble.hidden) return
  const text = row.dataset.rfrMessageContent ?? ''

  const editor = document.createElement('div')
  editor.className = 'w-full'
  const field = document.createElement('textarea')
  field.className = conversationEditFieldStyles
  field.value = text
  field.setAttribute('aria-label', 'Edit message')

  const close = () => {
    editor.remove()
    bubble.hidden = false
    column.className = conversationOwnColumnVariants()
    row.querySelector<HTMLElement>('[data-rfr-edit]')?.focus()
  }
  const save = () => {
    const content = field.value.trim()
    if (content && content !== text) fire('edit-message', { messageId: row.dataset.messageId, content })
    close()
  }
  field.addEventListener('keydown', (event) => {
    if (event.key === 'Enter' && !event.shiftKey && !event.isComposing) {
      event.preventDefault()
      save()
    }
    if (event.key === 'Escape') close()
  })

  const buttons = document.createElement('div')
  buttons.className = 'mt-2 flex justify-end gap-2'
  buttons.append(
    button(conversationButtonVariants({ variant: 'ghost', size: 'xs' }), 'Cancel', close),
    button(conversationButtonVariants({ size: 'xs' }), 'Save', save),
  )
  editor.append(field, buttons)
  column.className = conversationOwnColumnVariants({ editing: 'true' })
  bubble.hidden = true
  bubble.before(editor)
  field.focus()
  field.setSelectionRange(text.length, text.length)
}

/** Opens the emoji of a message, or closes them. */
function initReactions(opener: HTMLElement, fire: Fire) {
  const actions = opener.parentElement
  if (!actions) return
  const own = opener.dataset.own as 'true' | 'false'
  let menu: HTMLElement | undefined

  const onPointerDown = (event: PointerEvent) => {
    if (!actions.contains(event.target as Node)) close()
  }
  function close(focus = false) {
    menu?.remove()
    menu = undefined
    actions!.className = conversationActionsVariants({ own })
    opener.setAttribute('aria-expanded', 'false')
    document.removeEventListener('pointerdown', onPointerDown)
    if (focus) opener.focus()
  }

  opener.addEventListener('click', () => {
    if (menu) return close()
    menu = document.createElement('div')
    menu.className = conversationEmojiMenuStyles
    menu.setAttribute('role', 'group')
    menu.setAttribute('aria-label', 'Add a reaction')
    menu.append(
      ...QUICK_EMOJIS.map((emoji) =>
        button(conversationEmojiButtonStyles, emoji, () => {
          fire('react', { messageId: opener.dataset.messageId, emoji })
          close(true)
        }),
      ),
    )
    opener.after(menu)
    actions.className = conversationActionsVariants({ own, open: 'true' })
    opener.setAttribute('aria-expanded', 'true')
    document.addEventListener('pointerdown', onPointerDown)
  })
  actions.addEventListener('keydown', (event) => {
    if (menu && event.key === 'Escape') {
      event.stopPropagation()
      close(true)
    }
  })
  actions.addEventListener('focusout', (event) => {
    if (menu && event.relatedTarget && !actions.contains(event.relatedTarget as Node)) close()
  })
}

/**
 * Makes every chat on the page work. What a reader wants done is told as an
 * event of its own, such as `rfr:send`, for the page to pass on to its backend.
 */
export function initChats(): void {
  document.querySelectorAll<HTMLElement>('[data-rfr-chat]').forEach((root) => {
    if (root.hasAttribute('data-rfr-chat-init')) return
    root.setAttribute('data-rfr-chat-init', '')

    if (root.dataset.rfrChatEmojiArtwork === 'true')
      root
        .querySelectorAll<HTMLElement>('[data-rfr-chat-message-body]')
        .forEach((body) => enhanceUnicodeEmojiDisplay(body, root.dataset.rfrChatEmojiBaseUrl))

    const fire: Fire = (name, detail) => root.dispatchEvent(new CustomEvent(`rfr:${name}`, { detail, bubbles: true }))

    const actions: [string, (el: HTMLElement) => void][] = [
      ['[data-rfr-react]', (el) => fire('react', { messageId: el.dataset.messageId, emoji: el.dataset.emoji })],
      ['[data-rfr-open-thread]', (el) => fire('open-thread', { rootId: el.dataset.rootId })],
      ['[data-rfr-reply]', (el) => fire('reply', { messageId: el.dataset.messageId })],
      ['[data-rfr-edit]', (el) => editMessage(el.closest<HTMLElement>('[data-rfr-message]')!, fire)],
      ['[data-rfr-delete-message]', (el) => fire('delete-message', { messageId: el.dataset.messageId })],
      ['[data-rfr-new-conversation]', () => fire('new-conversation', {})],
      ['[data-rfr-delete-conversation]', (el) => fire('delete-conversation', { conversationId: el.dataset.conversationId })],
      ['[data-rfr-conversation]', (el) => fire('select-conversation', { conversationId: el.dataset.conversationId })],
      [
        '[data-rfr-threading-mode]',
        (el) => {
          root.querySelectorAll<HTMLElement>('[data-rfr-threading-mode]').forEach((option) => {
            option.setAttribute('aria-pressed', String(option === el))
            option.className = conversationModeOptionVariants({ chosen: option === el ? 'true' : 'false' })
          })
          fire('threading-mode', { mode: el.dataset.rfrThreadingMode })
        },
      ],
    ]
    root.addEventListener('click', (event) => {
      for (const [selector, act] of actions) {
        const el = (event.target as Element).closest<HTMLElement>(selector)
        if (el) return act(el)
      }
    })

    root.querySelectorAll<HTMLElement>('[data-rfr-pick-reaction]').forEach((opener) => initReactions(opener, fire))
    const composer = root.querySelector<HTMLElement>('[data-rfr-composer]')
    if (composer) initComposer(composer, fire)
  })
}
