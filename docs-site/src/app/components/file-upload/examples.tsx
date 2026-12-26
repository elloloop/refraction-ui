'use client'
import { useEffect, useRef, useState } from 'react'
import { FileUpload, type FileEntry } from '@refraction-ui/react-file-upload'
interface FileUploadExamplesProps { section: 'basic' | 'progress' }

const started: FileEntry[] = [
  { id: 'kitchen', name: 'Kitchen.jpg', size: 2539520, type: 'image/jpeg', status: 'uploading', progress: 62 },
  { id: 'survey', name: 'Survey.pdf', size: 8908800, type: 'application/pdf', status: 'error', progress: 40, error: 'The connection was lost.' },
  { id: 'hallway', name: 'Hallway.jpg', size: 1966080, type: 'image/jpeg', status: 'complete', progress: 100 },
]

/** A list the page keeps. A timer stands in for the server. */
function WithProgress() {
  const [files, setFiles] = useState(started)
  const timers = useRef(new Set<ReturnType<typeof setInterval>>())
  useEffect(() => {
    const running = timers.current
    return () => running.forEach(clearInterval)
  }, [])

  const upload = ({ id }: FileEntry) => {
    let progress = 0
    const timer = setInterval(() => {
      progress += 10
      const status = progress < 100 ? 'uploading' : 'complete'
      setFiles((all) => all.map((file) => (file.id === id ? { ...file, status, progress } : file)))
      if (progress < 100) return
      clearInterval(timer)
      timers.current.delete(timer)
    }, 250)
    timers.current.add(timer)
  }

  return (
    <FileUpload
      multiple
      files={files}
      onFilesChange={setFiles}
      onFilesSelected={(all) => all.filter((file) => !files.some(({ id }) => id === file.id)).forEach(upload)}
      onRetry={upload}
    />
  )
}

export function FileUploadExamples({ section }: FileUploadExamplesProps) {
  return (
    <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8">
      <div className="mx-auto max-w-md">
        {section === 'basic' ? (
          <FileUpload
            multiple
            accept="image/*,.pdf"
            maxFiles={5}
            maxSize={10 * 1024 * 1024}
          />
        ) : (
          <WithProgress />
        )}
      </div>
    </div>
  )
}
