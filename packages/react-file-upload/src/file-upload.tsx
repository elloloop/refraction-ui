import * as React from 'react'
import {
  createFileUpload,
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
} from '@refraction-ui/file-upload'

export interface FileUploadProps {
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
  onRetry?: () => void
  onRemove?: (row: HTMLElement) => void
}

function FileItem({ file, onRetry, onRemove }: FileItemProps) {
  const uploading = file.status === 'uploading'
  const row = React.useRef<HTMLLIElement>(null)
  return (
    <li ref={row} tabIndex={-1} className={fileUploadFileItemStyles} data-status={file.status}>
      <span
        className={fileUploadFileIconVariants({ status: file.status })}
        {...(file.status === 'complete' && { role: 'img', 'aria-label': 'Uploaded' })}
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
            aria-label={`Uploading ${file.name}`}
            aria-valuemin={0}
            aria-valuemax={100}
            aria-valuenow={Math.round(file.progress)}
          >
            <div className={fileUploadProgressBarStyles} style={{ width: `${file.progress}%` }} />
          </div>
        )}
        {file.error && (
          <div role="alert" className={fileUploadFileErrorStyles}>
            {file.error}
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
          aria-label={`Retry ${file.name}`}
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
          aria-label={`Remove ${file.name}`}
        >
          <Icon name="remove" />
        </button>
      )}
    </li>
  )
}

export const FileUpload = React.forwardRef<HTMLDivElement, FileUploadProps>(function FileUpload(
  {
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
    [idPrefix, accept, maxSize, maxFiles, multiple, controlled],
  )
  // What is added or removed next starts from the list on the screen.
  api.setFiles(files)

  const stop = (e: React.DragEvent) => {
    e.preventDefault()
    e.stopPropagation()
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
    inputRef.current?.click()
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
        aria-describedby={hasHint ? hintId : undefined}
        className={fileUploadDropZoneVariants({ state: isDragging ? 'dragging' : 'idle' })}
        onClick={handleClick}
        onKeyDown={handleKeyDown}
        onDragEnter={(e) => {
          stop(e)
          setIsDragging(true)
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
              <p className={fileUploadTitleStyles}>Drag &amp; drop files here, or click to select</p>
              {hasHint && (
                <p id={hintId} className={fileUploadHintStyles}>
                  {accept && <span>{`Accepted: ${formatAccept(accept)}`}</span>}
                  {maxSize ? <span>{`Max size: ${formatFileSize(maxSize)}`}</span> : null}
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
              onRetry={onRetry && (() => api.retryFile(file.id))}
              onRemove={controlled && !onFilesChange ? undefined : (row) => handleRemove(file.id, row)}
            />
          ))}
        </ul>
      )}
    </div>
  )
})
