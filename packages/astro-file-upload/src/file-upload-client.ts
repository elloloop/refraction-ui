/**
 * Browser behaviour of the Astro `FileUpload`: takes files from the dialog or
 * a drop, keeps the list, and tells the page about it with events. The page
 * can hand back a changed list, with how far each file is.
 */

import {
  createFileUpload,
  FILE_UPLOAD_DEFAULT_LABELS,
  formatFileSize,
  type FileEntry,
  type FileUploadError,
} from '@refraction-ui/file-upload'

/** Sent when a file is added, removed or tried again: `detail.files` is the new list. */
export const FILE_UPLOAD_CHANGE_EVENT = 'rfr-file-upload-change'
/** Sent when a failed file is to be uploaded again: `detail.file`. */
export const FILE_UPLOAD_RETRY_EVENT = 'rfr-file-upload-retry'
/** Sent with the files that were refused: `detail.errors`. */
export const FILE_UPLOAD_ERROR_EVENT = 'rfr-file-upload-error'
/** For the page to send to the upload: shows the list in `detail.files`. */
export const FILE_UPLOAD_SET_EVENT = 'rfr-file-upload-set'

const INITIALIZED = 'data-rfr-file-upload-init'
const REMOVE = '[data-rfr-file-upload-remove]'
const RETRY = '[data-rfr-file-upload-retry]'

const entriesOf = (files: FileList | null | undefined) =>
  Array.from(files ?? []).map((file) => ({ name: file.name, size: file.size, type: file.type, file }))

/** The label the page wrote, with the name of the file in it. */
function label(element: Element | null, name: string, plain: (name: string) => string): void {
  const written = element?.getAttribute('data-rfr-file-upload-label')
  element?.setAttribute('aria-label', written ? written.replaceAll('{name}', () => name) : plain(name))
}

/** Write what is known of a file into its row. */
function fill(row: HTMLElement, file: FileEntry): void {
  const find = <T extends HTMLElement>(selector: string) => row.querySelector<T>(selector)
  row.setAttribute('data-rfr-file-upload-id', file.id)
  const name = find('[data-rfr-file-upload-name]')!
  name.textContent = file.name
  name.parentElement!.title = file.name
  find('[data-rfr-file-upload-size]')!.textContent = formatFileSize(file.size)
  label(find(REMOVE), file.name, FILE_UPLOAD_DEFAULT_LABELS.remove)
  label(find(RETRY), file.name, FILE_UPLOAD_DEFAULT_LABELS.retry)

  const bar = find('[role="progressbar"]')
  if (bar) {
    const percent = Math.round(file.progress)
    label(bar, file.name, FILE_UPLOAD_DEFAULT_LABELS.uploading)
    bar.setAttribute('aria-valuenow', String(percent))
    ;(bar.firstElementChild as HTMLElement).style.width = `${file.progress}%`
    find('[data-rfr-file-upload-percent]')!.textContent = `${percent}%`
  }
  const reason = find('[data-rfr-file-upload-reason]')
  const why = file.error || reason?.getAttribute('data-rfr-file-upload-reason') || FILE_UPLOAD_DEFAULT_LABELS.failed
  // Written once: a screen reader reads it out each time.
  if (reason && reason.textContent !== why) reason.textContent = why
}

/** Wire one upload. Safe to call again: it is wired once. */
export function initFileUpload(root: HTMLElement): void {
  const input = root.querySelector<HTMLInputElement>('[data-rfr-file-upload-input]')
  const zone = root.querySelector<HTMLElement>('[data-rfr-file-upload-dropzone]')
  const list = root.querySelector<HTMLElement>('[data-rfr-file-upload-list]')
  if (!input || !zone || !list || root.hasAttribute(INITIALIZED)) return
  root.setAttribute(INITIALIZED, '')

  const tell = (name: string, detail: unknown) =>
    root.dispatchEvent(new CustomEvent(name, { detail, bubbles: true }))

  const limit = (name: string) => Number(root.getAttribute(`data-rfr-file-upload-${name}`)) || undefined
  const maxSize = limit('max-size')
  const wording = (error: FileUploadError) =>
    error.code === 'type'
      ? 'File type not accepted'
      : error.code === 'size'
        ? `File too large (max ${formatFileSize(maxSize!)})`
        : error.message

  const disabled = root.getAttribute('data-rfr-file-upload-disabled') === 'true'
  const api = createFileUpload({
    disabled,
    accept: root.getAttribute('data-rfr-file-upload-accept') || undefined,
    maxSize,
    maxFiles: limit('max-files'),
    multiple: root.getAttribute('data-rfr-file-upload-multiple') === 'true',
    onFilesChange(files) {
      draw()
      tell(FILE_UPLOAD_CHANGE_EVENT, { files: [...files] })
    },
    onRetry: (file) => tell(FILE_UPLOAD_RETRY_EVENT, { file }),
    onError: (errors) =>
      tell(FILE_UPLOAD_ERROR_EVENT, { errors: errors.map((error) => ({ ...error, message: wording(error) })) }),
  })
  api.setFiles(JSON.parse(root.getAttribute('data-rfr-file-upload-files') || '[]'))

  const rows = () => Array.from(list.children) as HTMLElement[]
  const idOf = (row: Element | null | undefined) => row?.getAttribute('data-rfr-file-upload-id') ?? ''

  function rowFor(file: FileEntry, old: HTMLElement | undefined): HTMLElement {
    if (old?.getAttribute('data-status') === file.status) return old
    const pattern = root.querySelector<HTMLTemplateElement>(`[data-rfr-file-upload-item="${file.status}"]`)!
    const row = pattern.content.firstElementChild!.cloneNode(true) as HTMLElement
    const focused = old?.contains(document.activeElement) ? document.activeElement : null
    old?.replaceWith(row)
    // The keyboard stays with the file, on its button if that is still there.
    if (focused) (focused.matches(REMOVE) ? row.querySelector<HTMLElement>(REMOVE)! : row).focus({ preventScroll: true })
    return row
  }

  // Rows stay where they are: a bar moves on, and the keyboard keeps its place.
  function draw(): void {
    const { files } = api.state
    const old = new Map(rows().map((row) => [idOf(row), row]))
    for (const [id, row] of old) if (!files.some((file) => file.id === id)) row.remove()
    files.forEach((file, i) => {
      const row = rowFor(file, old.get(file.id))
      fill(row, file)
      if (list!.children[i] !== row) list!.insertBefore(row, list!.children[i] ?? null)
    })
    list!.style.display = files.length === 0 ? 'none' : ''
  }

  root.addEventListener(FILE_UPLOAD_SET_EVENT, (event) => {
    // An upload inside this one has its own list.
    if (event.target !== root) return
    api.setFiles((event as CustomEvent<{ files: FileEntry[] }>).detail.files)
    draw()
  })

  list.addEventListener('click', (event) => {
    const button = (event.target as Element).closest('button')
    const row = button?.closest<HTMLElement>('li')
    if (!button || !row) return
    event.stopPropagation()
    if (button.matches(RETRY)) {
      row.focus({ preventScroll: true })
      api.retryFile(idOf(row))
    } else if (button.matches(REMOVE)) {
      // The button goes away with its row; the keyboard goes on from the next.
      const next = (row.nextElementSibling ?? row.previousElementSibling ?? zone) as HTMLElement
      next.focus({ preventScroll: true })
      api.removeFile(idOf(row))
    }
  })

  zone.addEventListener('click', () => {
    if (!disabled) input.click()
  })
  zone.addEventListener('keydown', (event) => {
    if (event.key !== 'Enter' && event.key !== ' ') return
    event.preventDefault()
    if (!disabled) input.click()
  })

  const setDragging = (dragging: boolean) => {
    zone.className = zone.getAttribute(`data-rfr-file-upload-${dragging ? 'dragging' : 'idle'}`)!
  }
  const onDrag = (type: 'dragenter' | 'dragover' | 'dragleave' | 'drop', handle?: (event: DragEvent) => void) =>
    zone.addEventListener(type, (event) => {
      // Also where it takes no files: the browser would open the dropped one.
      event.preventDefault()
      event.stopPropagation()
      if (disabled && event.dataTransfer) event.dataTransfer.dropEffect = 'none'
      handle?.(event)
    })
  onDrag('dragenter', () => setDragging(!disabled))
  onDrag('dragover')
  onDrag('dragleave', (event) => {
    // Moving onto the text or the icon inside is not leaving.
    if (!zone.contains(event.relatedTarget as Node | null)) setDragging(false)
  })
  onDrag('drop', (event) => {
    setDragging(false)
    const dropped = entriesOf(event.dataTransfer?.files)
    if (dropped.length > 0) api.addFiles(dropped)
  })

  input.addEventListener('change', () => {
    const chosen = entriesOf(input.files)
    if (chosen.length > 0) api.addFiles(chosen)
    // So that the same file can be chosen again.
    input.value = ''
  })
}

/** Wire every upload under `scope`. */
export function initFileUploads(scope: ParentNode = document): void {
  scope.querySelectorAll<HTMLElement>('[data-rfr-file-upload]').forEach(initFileUpload)
}
