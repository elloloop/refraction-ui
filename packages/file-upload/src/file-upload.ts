import type { AccessibilityProps } from '@refraction-ui/shared'
import { generateId } from '@refraction-ui/shared'

export type FileStatus = 'pending' | 'uploading' | 'complete' | 'error'

export interface FileEntry {
  /** Unique ID for this file entry */
  id: string
  /** Original file name */
  name: string
  /** File size in bytes */
  size: number
  /** MIME type */
  type: string
  /** Upload progress 0-100 */
  progress: number
  /** Current status */
  status: FileStatus
  /** Error message if status is 'error' */
  error?: string
  /** The chosen file, to upload. Not there on an entry the app made itself. */
  file?: File
}

/** What is known of a file before it is on the list. */
export type FileInput = Pick<FileEntry, 'name' | 'size' | 'type' | 'file'>

/** The words of a file upload. */
export interface FileUploadLabels {
  /** What to do, and the name of the drop zone. */
  title: string
  /** The types it takes, named as people call them: `Images, PDF`. */
  accepted: (types: string) => string
  /** The largest file it takes: `10.0 MB`. */
  maxSize: (size: string) => string
  /** A file that is up. */
  uploaded: string
  /** A failed file that says no reason of its own. */
  failed: string
  /** The name of a progress bar. */
  uploading: (name: string) => string
  /** The name of the button that tries a file again. */
  retry: (name: string) => string
  /** The name of the button that takes a file off the list. */
  remove: (name: string) => string
}

export const FILE_UPLOAD_DEFAULT_LABELS: FileUploadLabels = {
  title: 'Drop files here or click to upload',
  accepted: (types) => `Accepted: ${types}`,
  maxSize: (size) => `Max size: ${size}`,
  uploaded: 'Uploaded',
  failed: 'Upload failed',
  uploading: (name) => `Uploading ${name}`,
  retry: (name) => `Retry ${name}`,
  remove: (name) => `Remove ${name}`,
}

export interface FileUploadProps {
  /** Takes no files. Those on the list can still be removed. */
  disabled?: boolean
  /** The words it says, each with an English default */
  labels?: Partial<FileUploadLabels>
  /** Accepted file types (e.g., 'image/*,.pdf') */
  accept?: string
  /** Max file size in bytes */
  maxSize?: number
  /** Max number of files */
  maxFiles?: number
  /** Allow multiple file selection */
  multiple?: boolean
  /**
   * The list, when the app keeps it. Changes are then only reported to
   * `onFilesChange`; hand the list that comes of them to `setFiles`.
   */
  files?: FileEntry[]
  /** Called with the new list whenever it changes: a file added, removed, tried again, or further along */
  onFilesChange?: (files: FileEntry[]) => void
  /** Callback when files are selected/added */
  onFilesSelected?: (files: FileEntry[]) => void
  /** Called with a failed file that is to be uploaded again. It is `pending` by then */
  onRetry?: (file: FileEntry) => void
  /** Callback when a validation error occurs */
  onError?: (errors: FileUploadError[]) => void
  /** Prefix for generated ids; an adapter passes a stable one for hydration. */
  idPrefix?: string
}

export interface FileUploadError {
  file: string
  code: 'type' | 'size' | 'count'
  message: string
}

export interface FileUploadState {
  files: FileEntry[]
  isDragging: boolean
}

export interface FileUploadAPI {
  /** Current state */
  state: FileUploadState
  /** Add files (validates type, size, count) */
  addFiles(files: FileInput[]): void
  /** Remove a file by ID */
  removeFile(id: string): void
  /** Put a failed file back to `pending`, and ask the app to upload it again */
  retryFile(id: string): void
  /** Take over a list the app has changed, without reporting it back */
  setFiles(files: FileEntry[]): void
  /** Update a file's progress */
  updateProgress(id: string, progress: number): void
  /** Set a file's status */
  setStatus(id: string, status: FileStatus, error?: string): void
  /** ARIA props for the drop zone */
  dropZoneProps: Partial<AccessibilityProps> & Record<string, unknown>
  /** ARIA props for the file input */
  inputProps: Record<string, unknown>
  /** Drag event handlers (for headless use) */
  dragHandlers: {
    onDragEnter(): void
    onDragLeave(): void
    onDragOver(): void
    onDrop(): void
  }
  /** Generated IDs */
  ids: {
    dropZone: string
    input: string
    label: string
    fileList: string
  }
}

function matchesAccept(fileType: string, fileName: string, accept: string): boolean {
  if (!accept) return true
  const acceptedTypes = accept.split(',').map((t) => t.trim())
  for (const accepted of acceptedTypes) {
    if (accepted.startsWith('.')) {
      // Extension match
      if (fileName.toLowerCase().endsWith(accepted.toLowerCase())) return true
    } else if (accepted.endsWith('/*')) {
      // Wildcard MIME match (e.g., 'image/*')
      const prefix = accepted.slice(0, -2)
      if (fileType.startsWith(prefix)) return true
    } else {
      // Exact MIME match
      if (fileType === accepted) return true
    }
  }
  return false
}

export function formatFileSize(bytes: number): string {
  if (bytes === 0) return '0 B'
  const units = ['B', 'KB', 'MB', 'GB']
  const i = Math.min(units.length - 1, Math.floor(Math.log(bytes) / Math.log(1024)))
  const size = bytes / Math.pow(1024, i)
  return `${size.toFixed(i === 0 ? 0 : 1)} ${units[i]}`
}

/** Types whose own name is not how people call them. */
const TYPE_NAMES: Record<string, string> = {
  'image/*': 'Images',
  'video/*': 'Videos',
  'audio/*': 'Audio',
  'text/*': 'Text',
  'text/plain': 'TXT',
  'image/svg+xml': 'SVG',
  'audio/mpeg': 'MP3',
  'video/quicktime': 'MOV',
  'application/msword': 'DOC',
  'application/vnd.ms-excel': 'XLS',
  'application/vnd.ms-powerpoint': 'PPT',
  'application/vnd.openxmlformats-officedocument.wordprocessingml.document': 'DOCX',
  'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet': 'XLSX',
  'application/vnd.openxmlformats-officedocument.presentationml.presentation': 'PPTX',
  'application/vnd.oasis.opendocument.text': 'ODT',
  'application/vnd.oasis.opendocument.spreadsheet': 'ODS',
  'application/vnd.oasis.opendocument.presentation': 'ODP',
}

/** `accept` as people say it: `image/*,.pdf` is `Images, PDF`. A type it does not know stays as it is. */
export function formatAccept(accept: string): string {
  const names = accept
    .split(',')
    .map((type) => type.trim())
    .filter(Boolean)
    .map((type) => {
      const short = /^(?:\.|[a-z]+\/)([a-z0-9]+)$/i.exec(type)?.[1]
      return TYPE_NAMES[type.toLowerCase()] ?? short?.toUpperCase() ?? type
    })
  return [...new Set(names)].join(', ')
}

export function createFileUpload(props: FileUploadProps = {}): FileUploadAPI {
  const {
    disabled = false,
    accept,
    maxSize,
    maxFiles,
    multiple = false,
    onFilesChange,
    onFilesSelected,
    onRetry,
    onError,
  } = props

  const labels = { ...FILE_UPLOAD_DEFAULT_LABELS, ...props.labels }
  const controlled = props.files !== undefined
  let files: FileEntry[] = props.files ?? []
  let isDragging = false

  const dropZoneId = props.idPrefix ? `${props.idPrefix}-drop-zone` : generateId('rfr-file-upload-zone')
  const inputId = props.idPrefix ? `${props.idPrefix}-input` : generateId('rfr-file-upload-input')
  const labelId = props.idPrefix ? `${props.idPrefix}-label` : generateId('rfr-file-upload-label')
  const fileListId = props.idPrefix ? `${props.idPrefix}-file-list` : generateId('rfr-file-upload-list')

  function setFiles(next: FileEntry[]): void {
    files = next
  }

  function change(next: FileEntry[]): void {
    if (!controlled) files = next
    onFilesChange?.(next)
  }

  function addFiles(incoming: FileInput[]): void {
    if (disabled) return
    const errors: FileUploadError[] = []
    const validFiles: FileEntry[] = []

    // Check count limit
    const availableSlots = maxFiles ? maxFiles - files.length : Infinity
    if (!multiple && incoming.length > 1) {
      // Only take the first file if not multiple
      incoming = [incoming[0]]
    }

    for (let i = 0; i < incoming.length; i++) {
      const file = incoming[i]

      if (validFiles.length >= availableSlots) {
        errors.push({
          file: file.name,
          code: 'count',
          message: `Maximum of ${maxFiles} files allowed`,
        })
        continue
      }

      // Validate type
      if (accept && !matchesAccept(file.type, file.name, accept)) {
        errors.push({
          file: file.name,
          code: 'type',
          message: `File type "${file.type || 'unknown'}" is not accepted`,
        })
        continue
      }

      // Validate size
      if (maxSize && file.size > maxSize) {
        errors.push({
          file: file.name,
          code: 'size',
          message: `File size ${formatFileSize(file.size)} exceeds limit of ${formatFileSize(maxSize)}`,
        })
        continue
      }

      validFiles.push({
        id: generateId('rfr-file'),
        name: file.name,
        size: file.size,
        type: file.type,
        progress: 0,
        status: 'pending',
        ...(file.file && { file: file.file }),
      })
    }

    if (errors.length > 0) {
      onError?.(errors)
    }

    if (validFiles.length > 0) {
      const next = multiple ? [...files, ...validFiles] : validFiles.slice(0, 1)
      change(next)
      onFilesSelected?.(next)
    }
  }

  function removeFile(id: string): void {
    const next = files.filter((f) => f.id !== id)
    if (next.length < files.length) change(next)
  }

  function retryFile(id: string): void {
    const failed = files.find((f) => f.id === id && f.status === 'error')
    if (!failed) return
    const again: FileEntry = { ...failed, status: 'pending', progress: 0, error: undefined }
    change(files.map((f) => (f === failed ? again : f)))
    onRetry?.(again)
  }

  function update(id: string, changed: (file: FileEntry) => Partial<FileEntry>): void {
    if (files.some((f) => f.id === id)) change(files.map((f) => (f.id === id ? { ...f, ...changed(f) } : f)))
  }

  function updateProgress(id: string, progress: number): void {
    update(id, () => ({ progress: Math.min(100, Math.max(0, progress)) }))
  }

  function setStatus(id: string, status: FileStatus, error?: string): void {
    update(id, (f) => ({ status, error, progress: status === 'complete' ? 100 : f.progress }))
  }

  const dropZoneProps: Partial<AccessibilityProps> & Record<string, unknown> = {
    role: 'button',
    'aria-label': labels.title,
    'aria-disabled': disabled || undefined,
    id: dropZoneId,
    tabIndex: disabled ? -1 : 0,
  }

  const inputProps: Record<string, unknown> = {
    type: 'file',
    id: inputId,
    accept: accept ?? undefined,
    multiple,
    disabled,
    'aria-hidden': true,
    tabIndex: -1,
    style: { display: 'none' },
  }

  const dragHandlers = {
    onDragEnter() {
      isDragging = true
    },
    onDragLeave() {
      isDragging = false
    },
    onDragOver() {
      isDragging = true
    },
    onDrop() {
      isDragging = false
    },
  }

  return {
    state: {
      get files() { return files },
      get isDragging() { return isDragging },
    },
    addFiles,
    removeFile,
    retryFile,
    setFiles,
    updateProgress,
    setStatus,
    dropZoneProps,
    inputProps,
    dragHandlers,
    ids: {
      dropZone: dropZoneId,
      input: inputId,
      label: labelId,
      fileList: fileListId,
    },
  }
}
