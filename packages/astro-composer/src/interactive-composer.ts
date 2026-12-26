import { unicodeEmojiRuns, unicodeEmojiHtml, hydrateUnicodeEmojiArtwork } from '@refraction-ui/emoji-picker'
import {
  composerAttachmentChipVariants,
  composerChipIconVariants,
  composerChipNameClass,
  composerChipRemoveClass,
  composerClipboardImages,
  composerPrimaryActionVariants,
  composerSurfaceVariants,
  createComposer,
  pasteComposerField,
} from '@refraction-ui/composer'
import type { ComposerAPI, ComposerAttachment, ComposerState, ComposerSubmission } from '@refraction-ui/composer'

const iconAttributes =
  'xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="14" height="14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"'
const removeIcon = `<svg ${iconAttributes}><path d="M18 6 6 18"/><path d="m6 6 12 12"/></svg>`
const failedIconPaths = '<circle cx="12" cy="12" r="9"/><path d="M12 7.5v5"/><path d="M12 16.5h.01"/>'
const kindIconPaths: Record<ComposerAttachment['kind'], string> = {
  text: '<path d="M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7Z"/><path d="M14 2v4a2 2 0 0 0 2 2h4"/><path d="M8 13h8"/><path d="M8 17h5"/>',
  image: '<rect x="3" y="3" width="18" height="18" rx="2"/><circle cx="9" cy="9" r="2"/><path d="m21 15-3.1-3.1a2 2 0 0 0-2.8 0L6 21"/>',
  video: '<rect x="2" y="6" width="14" height="12" rx="2"/><path d="m16 13 5.2 3.5a.5.5 0 0 0 .8-.4V7.9a.5.5 0 0 0-.8-.4L16 10.5"/>',
  audio: '<path d="M9 18V5l12-2v13"/><circle cx="6" cy="18" r="3"/><circle cx="18" cy="16" r="3"/>',
  file: '<path d="M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7Z"/><path d="M14 2v4a2 2 0 0 0 2 2h4"/>',
}

/** What a chip starts with: how far an upload is, that it failed, or its kind. */
function attachmentIcon(attachment: ComposerAttachment): string {
  const className = composerChipIconVariants({ status: attachment.status })
  if (attachment.status === 'uploading') {
    const known = attachment.progress !== undefined
    const done = known ? Math.min(1, Math.max(0, Number(attachment.progress))) : 0.25
    const arc = done > 0 ? `<circle cx="12" cy="12" r="9" stroke-width="3" pathLength="1" stroke-linecap="butt" stroke-dasharray="${done} 1"/>` : ''
    return `<svg ${iconAttributes} class="${className} -rotate-90${known ? '' : ' motion-safe:animate-spin'}"><circle cx="12" cy="12" r="9" stroke-width="3" opacity="0.25"/>${arc}</svg>`
  }
  const paths = attachment.status === 'error' ? failedIconPaths : kindIconPaths[attachment.kind]
  return `<svg ${iconAttributes} class="${className}">${paths}</svg>`
}

export interface RefractionComposerImagePasteDetail {
  images: File[]
  /** Host stages/uploads via this same core; bytes never enter serialized drafts. */
  api: ComposerAPI
}

export interface RefractionInteractiveComposerElement extends HTMLElement {
  readonly api: ComposerAPI | undefined
}

/** Install once; custom-element lifecycle also supports Astro view transitions. */
export function registerRefractionInteractiveComposer(): void {
  if (customElements.get('refraction-interactive-composer')) return
  customElements.define('refraction-interactive-composer', class extends HTMLElement {
    api?: ComposerAPI
    private controller?: AbortController
    private unsubscribe?: () => void
    private pasting = false

    connectedCallback(): void {
      if (this.api) return
      const field = this.querySelector('textarea')!
      const mirror = this.querySelector<HTMLElement>('[data-emoji-mirror]')!
      let mirrorKey = ''
      const send = this.querySelector<HTMLButtonElement>('[data-send]')!
      const tray = this.querySelector<HTMLElement>('[data-tray]')!
      const notice = this.querySelector<HTMLElement>('[data-notice]')!
      const surface = this.querySelector<HTMLElement>('[data-surface]')!
      const errorBanner = this.querySelector<HTMLElement>('[data-error]')!
      const emit = (name: string, detail: unknown) => this.dispatchEvent(new CustomEvent(`refraction:${name}`, { bubbles: true, detail }))
      const number = (name: string) => this.hasAttribute(name) ? Number(this.getAttribute(name)) : undefined
      const api = createComposer({
        initialValue: field.value,
        maxLength: number('max-length'),
        maxAttachments: number('max-attachments'),
        maxAttachmentSizeBytes: number('max-image-bytes'),
        onEvent: event => {
          if (event.type === 'paste-trimmed') notice.textContent = this.dataset.trimmedNotice ?? ''
          emit('composer-event', event)
        },
      })
      this.api = api
      const controller = new AbortController()
      this.controller = controller
      const options = { signal: controller.signal }
      const render = (state: ComposerState) => {
        if (!this.pasting && field.value !== state.value) field.value = state.value
        const paintArtwork = !this.hasAttribute('native-emoji') && !state.isComposing && unicodeEmojiRuns(state.value).length > 0
        const nextMirrorKey = JSON.stringify([state.value, paintArtwork, this.dataset.emojiBaseUrl])
        if (nextMirrorKey !== mirrorKey) {
          mirrorKey = nextMirrorKey
          if (paintArtwork) {
            mirror.innerHTML = unicodeEmojiHtml(state.value, this.dataset.emojiBaseUrl)
            // Match the textarea's final empty line and scroll height.
            if (state.value.endsWith('\n')) mirror.append(document.createTextNode('\u200b'))
            hydrateUnicodeEmojiArtwork(mirror)
          } else mirror.textContent = state.value
          mirror.style.color = paintArtwork ? '' : 'transparent'
          field.style.webkitTextFillColor = paintArtwork ? 'transparent' : ''
        }
        mirror.scrollTop = field.scrollTop
        field.disabled = state.disabled
        field.readOnly = state.readOnly
        send.disabled = !state.canSend
        send.setAttribute('aria-busy', String(state.isBusy))
        send.className = composerPrimaryActionVariants({ enabled: state.canSend ? 'true' : 'false' })
        surface.className = composerSurfaceVariants({
          disabled: state.disabled ? 'true' : 'false',
          error: state.error !== null ? 'true' : 'false',
        })
        surface.toggleAttribute('data-readonly', state.readOnly)
        if (errorBanner.textContent !== (state.error ?? '')) errorBanner.textContent = state.error ?? ''
        if (state.error !== null) field.setAttribute('aria-invalid', 'true')
        else field.removeAttribute('aria-invalid')
        tray.replaceChildren()
        for (const attachment of state.attachments) {
          const chip = document.createElement('span')
          chip.className = composerAttachmentChipVariants({ status: attachment.status })
          chip.innerHTML = attachmentIcon(attachment)
          const label = document.createElement('span')
          label.className = composerChipNameClass
          label.title = attachment.errorMessage ?? attachment.name
          label.textContent = attachment.name
          const status = document.createElement('span')
          status.className = 'sr-only'
          status.textContent = ` · ${attachment.errorMessage ?? attachment.status}`
          chip.append(label, status)
          const remove = document.createElement('button')
          remove.type = 'button'
          remove.className = `${composerChipRemoveClass} ${composerChipIconVariants({ status: attachment.status })}`
          remove.innerHTML = removeIcon
          remove.setAttribute('aria-label', `${this.dataset.removeLabel} ${attachment.name}`)
          remove.disabled = state.disabled || state.readOnly || state.isBusy
          remove.dataset.attachmentId = attachment.id
          chip.append(remove)
          tray.append(chip)
        }
      }
      tray.addEventListener('click', event => {
        const button = (event.target as Element).closest<HTMLButtonElement>('[data-attachment-id]')
        if (!button || button.disabled) return
        const attachment = api.getState().attachments.find(item => item.id === button.dataset.attachmentId)
        if (!attachment) return
        api.removeAttachment(attachment.id)
        emit('attachment-remove', attachment)
      }, options)
      const selection = () => api.setSelection({ start: field.selectionStart, end: field.selectionEnd })
      this.unsubscribe = api.subscribe(render)
      field.addEventListener('scroll', () => { mirror.scrollTop = field.scrollTop }, options)
      field.addEventListener('input', () => {
        if (!this.pasting) api.setValue(field.value, { start: field.selectionStart, end: field.selectionEnd })
      }, options)
      field.addEventListener('select', () => { if (!this.pasting) selection() }, options)
      field.addEventListener('compositionstart', () => api.setComposing(true), options)
      field.addEventListener('compositionend', () => api.setComposing(false), options)
      field.addEventListener('paste', event => {
        event.preventDefault()
        const state = api.getState()
        if (state.disabled || state.readOnly || state.isComposing) return
        notice.textContent = ''
        let images: File[]
        let text: string
        try {
          images = composerClipboardImages(Array.from(event.clipboardData?.files ?? []), number('max-image-bytes'))
          text = event.clipboardData?.getData('text/plain') ?? ''
        } catch (error) {
          notice.textContent = this.dataset.pasteFailedNotice ?? ''
          emit('paste-error', { error })
          return
        }
        this.pasting = true
        try {
          pasteComposerField(api, field, text, inserted => typeof document.execCommand === 'function' && document.execCommand('insertText', false, inserted))
        } finally {
          this.pasting = false
        }
        if (images.length > 0) emit('images-pasted', { images, api } satisfies RefractionComposerImagePasteDetail)
      }, options)
      const submit = () => {
        const submission = api.submit()
        if (submission) emit('submit', submission satisfies ComposerSubmission)
      }
      send.addEventListener('click', submit, options)
      const submitsOnEnter = () => {
        const asked = this.getAttribute('submit-on-enter')
        return asked === null ? !window.matchMedia('(pointer: coarse)').matches : asked !== 'false'
      }
      field.addEventListener('keydown', event => {
        if (event.key === 'Enter' && !event.shiftKey && !event.isComposing && submitsOnEnter()) {
          event.preventDefault()
          submit()
        }
      }, options)
      this.syncFlags()
      render(api.getState())
      emit('composer-ready', { api })
    }

    static get observedAttributes(): string[] { return ['disabled', 'read-only', 'busy'] }
    attributeChangedCallback(): void { this.syncFlags() }
    private syncFlags(): void {
      this.api?.setDisabled(this.hasAttribute('disabled'))
      this.api?.setReadOnly(this.hasAttribute('read-only'))
      this.api?.setBusy(this.hasAttribute('busy'))
    }
    disconnectedCallback(): void {
      this.controller?.abort()
      this.unsubscribe?.()
      this.api?.destroy()
      this.api = undefined
    }
  })
}
