import * as React from 'react'
import {
  createFileUpload,
  FILE_UPLOAD_DEFAULT_LABELS,
  formatAccept,
  formatFileSize,
  fileUploadDropZoneVariants,
  fileUploadIconStyles,
  fileUploadTitleStyles,
  fileUploadHintStyles,
  fileUploadFileListStyles,
  fileUploadFileItemStyles,
  fileUploadFileIconVariants,
  fileUploadFileNameStyles,
  fileUploadFileMetaStyles,
  fileUploadFileErrorStyles,
  fileUploadProgressStyles,
  fileUploadProgressBarStyles,
  fileUploadRetryButtonStyles,
  fileUploadRemoveButtonStyles,
  fileUploadIconPaths,
  type FileEntry,
  type FileUploadError,
  type FileUploadLabels,
} from '@refraction-ui/file-upload'

export interface FileUploadProps {
  /** Takes no files. Those on the list can still be removed. */
  disabled?: boolean
  /** The words it says, each with an English default. */
  labels?: Partial<FileUploadLabels>
  accept?: string
  maxSize?: number
  maxFiles?: number
  multiple?: boolean
  /**
   * The list, when the app keeps it: how far each file is, whether it is up,
   * and why it failed. Without `onFilesChange` nothing can be removed from it.
   */
  files?: FileEntry[]
  /** Called with the new list when files are added, one is removed, or one is tried again. */
  onFilesChange?: (files: FileEntry[]) => void
  /** Called with a failed file to upload again. Gives such a file its button. */
  onRetry?: (file: FileEntry) => void
  onFilesSelected?: (files: FileEntry[]) => void
  onError?: (errors: FileUploadError[]) => void
  className?: string
  children?: React.ReactNode
}

function Icon({ name }: { name: keyof typeof fileUploadIconPaths }) {
  return (
    <svg
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth={1.75}
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      data-icon={name}
    >
      {fileUploadIconPaths[name].map((d) => (
        <path key={d} d={d} />
      ))}
    </svg>
  )
}

const entriesOf = (files: FileList | null) =>
  Array.from(files ?? []).map((file) => ({ name: file.name, size: file.size, type: file.type, file }))

interface FileItemProps {
  file: FileEntry
  labels: FileUploadLabels
  onRetry?: () => void
  onRemove?: (row: HTMLElement) => void
}

function FileItem({ file, labels, onRetry, onRemove }: FileItemProps) {
  const uploading = file.status === 'uploading'
  const reason = file.error || (file.status === 'error' && labels.failed)
  const row = React.useRef<HTMLLIElement>(null)
  return (
    <li ref={row} tabIndex={-1} className={fileUploadFileItemStyles} data-status={file.status}>
      <span
        className={fileUploadFileIconVariants({ status: file.status })}
        {...(file.status === 'complete' && { role: 'img', 'aria-label': labels.uploaded })}
      >
        <Icon name={file.status === 'complete' || file.status === 'error' ? file.status : 'file'} />
      </span>
      <div className="min-w-0 flex-1">
        <div className={fileUploadFileNameStyles} title={file.name}>
          <bdi>{file.name}</bdi>
        </div>
        <div className={fileUploadFileMetaStyles}>
          <span>{formatFileSize(file.size)}</span>
          {uploading && <span aria-hidden="true">{`${Math.round(file.progress)}%`}</span>}
        </div>
        {uploading && (
          <div
            className={fileUploadProgressStyles}
            role="progressbar"
            aria-label={labels.uploading(file.name)}
            aria-valuemin={0}
            aria-valuemax={100}
            aria-valuenow={Math.round(file.progress)}
          >
            <div className={fileUploadProgressBarStyles} style={{ width: `${file.progress}%` }} />
          </div>
        )}
        {reason && (
          <div role="alert" className={fileUploadFileErrorStyles}>
            {reason}
          </div>
        )}
      </div>
      {onRetry && file.status === 'error' && (
        <button
          type="button"
          className={fileUploadRetryButtonStyles}
          onClick={(e) => {
            e.stopPropagation()
            // This button goes away; the keyboard stays with the file.
            row.current?.focus({ preventScroll: true })
            onRetry()
          }}
          aria-label={labels.retry(file.name)}
        >
          <Icon name="retry" />
        </button>
      )}
      {onRemove && (
        <button
          type="button"
          className={fileUploadRemoveButtonStyles}
          onClick={(e) => {
            e.stopPropagation()
            onRemove(row.current!)
          }}
          aria-label={labels.remove(file.name)}
        >
          <Icon name="remove" />
        </button>
      )}
    </li>
  )
}

export const FileUpload = React.forwardRef<HTMLDivElement, FileUploadProps>(function FileUpload(
  {
    disabled = false,
    labels: givenLabels,
    accept,
    maxSize,
    maxFiles,
    multiple = false,
    files: givenFiles,
    onFilesChange,
    onFilesSelected,
    onRetry,
    onError,
    className,
    children,
  },
  ref,
) {
  const labels = { ...FILE_UPLOAD_DEFAULT_LABELS, ...givenLabels }
  const [ownFiles, setOwnFiles] = React.useState<FileEntry[]>([])
  const controlled = givenFiles !== undefined
  const files = givenFiles ?? ownFiles
  const [isDragging, setIsDragging] = React.useState(false)
  const inputRef = React.useRef<HTMLInputElement>(null)
  const zoneRef = React.useRef<HTMLDivElement>(null)
  const hintId = React.useId()
  const hasHint = children == null && Boolean(accept || maxSize)

  // Handlers written inline are new on every render. The list lives in the
  // api, so a new api for each of them would forget the files chosen so far.
  const handlers = React.useRef({ onFilesChange, onFilesSelected, onRetry, onError })
  handlers.current = { onFilesChange, onFilesSelected, onRetry, onError }

  const idPrefix = `rfr-file-upload-${React.useId()}`
  const api = React.useMemo(
    () =>
      createFileUpload({
        idPrefix,
        disabled,
        accept,
        maxSize,
        maxFiles,
        multiple,
        files: controlled ? [] : undefined,
        onFilesChange: (next) => {
          if (!controlled) setOwnFiles(next)
          handlers.current.onFilesChange?.(next)
        },
        onFilesSelected: (all) => handlers.current.onFilesSelected?.(all),
        onRetry: (file) => handlers.current.onRetry?.(file),
        onError: (errors) => handlers.current.onError?.(errors),
      }),
    [idPrefix, disabled, accept, maxSize, maxFiles, multiple, controlled],
  )
  // What is added or removed next starts from the list on the screen.
  api.setFiles(files)

  const stop = (e: React.DragEvent) => {
    // Also where it takes no files: the browser would open the dropped one.
    e.preventDefault()
    e.stopPropagation()
    if (disabled) e.dataTransfer.dropEffect = 'none'
  }

  const handleDragLeave = (e: React.DragEvent) => {
    stop(e)
    // Moving onto the text or the icon inside is not leaving.
    if (!e.currentTarget.contains(e.relatedTarget as Node | null)) setIsDragging(false)
  }

  const handleDrop = (e: React.DragEvent) => {
    stop(e)
    setIsDragging(false)
    const dropped = entriesOf(e.dataTransfer.files)
    if (dropped.length > 0) api.addFiles(dropped)
  }

  const handleInputChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const selected = entriesOf(e.target.files)
    if (selected.length > 0) api.addFiles(selected)
    // Reset input so same file can be re-selected
    e.target.value = ''
  }

  const handleRemove = (id: string, row: HTMLElement) => {
    // The button goes away with its row; the keyboard goes on from the next.
    const next = row.nextElementSibling ?? row.previousElementSibling ?? zoneRef.current
    ;(next as HTMLElement | null)?.focus({ preventScroll: true })
    api.removeFile(id)
  }

  const handleClick = () => {
    if (!disabled) inputRef.current?.click()
  }

  const handleKeyDown = (e: React.KeyboardEvent) => {
    if (e.key === 'Enter' || e.key === ' ') {
      e.preventDefault()
      handleClick()
    }
  }

  return (
    <div ref={ref} className={className}>
      {/* Hidden file input */}
      <input ref={inputRef} {...api.inputProps} onChange={handleInputChange} />
      <div
        ref={zoneRef}
        {...api.dropZoneProps}
        aria-label={labels.title}
        aria-describedby={hasHint ? hintId : undefined}
        className={fileUploadDropZoneVariants({ state: disabled ? 'disabled' : isDragging ? 'dragging' : 'idle' })}
        onClick={handleClick}
        onKeyDown={handleKeyDown}
        onDragEnter={(e) => {
          stop(e)
          setIsDragging(!disabled)
        }}
        onDragLeave={handleDragLeave}
        onDragOver={stop}
        onDrop={handleDrop}
      >
        {children ?? (
          <>
            <span className={fileUploadIconStyles}>
              <Icon name="upload" />
            </span>
            <div>
              <p className={fileUploadTitleStyles}>{labels.title}</p>
              {hasHint && (
                <p id={hintId} className={fileUploadHintStyles}>
                  {accept && <span>{labels.accepted(formatAccept(accept))}</span>}
                  {maxSize ? <span>{labels.maxSize(formatFileSize(maxSize))}</span> : null}
                </p>
              )}
            </div>
          </>
        )}
      </div>
      {files.length > 0 && (
        <ul className={fileUploadFileListStyles}>
          {files.map((file) => (
            <FileItem
              key={file.id}
              file={file}
              labels={labels}
              onRetry={onRetry && (() => api.retryFile(file.id))}
              onRemove={controlled && !onFilesChange ? undefined : (row) => handleRemove(file.id, row)}
            />
          ))}
        </ul>
      )}
    </div>
  )
})
