import { FileUploadExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const fileUploadProps = [
  { name: 'files', type: 'FileEntry[]', description: 'The list, when your app keeps it: name, size, status, progress (0 to 100) and error of each file. Without it the component keeps its own.' },
  { name: 'onFilesChange', type: '(files: FileEntry[]) => void', description: 'Called with the new list when files are added, one is removed, or one is tried again. A list you keep can only be removed from with this.' },
  { name: 'onRetry', type: '(file: FileEntry) => void', description: 'Called with a failed file to upload again. Gives failed files a retry button.' },
  { name: 'onFilesSelected', type: '(files: FileEntry[]) => void', description: 'Called with every file on the list when files are added.' },
  { name: 'onError', type: '(errors: FileUploadError[]) => void', description: 'Called with the files that were refused, and why.' },
  { name: 'accept', type: 'string', description: 'The files to take, as in a file input: `image/*,.pdf`. The drop zone names them.' },
  { name: 'multiple', type: 'boolean', default: 'false', description: 'Take more than one file.' },
  { name: 'maxFiles', type: 'number', description: 'The most files on the list.' },
  { name: 'maxSize', type: 'number', description: 'The largest file to take, in bytes.' },
  { name: 'disabled', type: 'boolean', default: 'false', description: 'Take no files. Those on the list can still be removed.' },
  { name: 'labels', type: 'Partial<FileUploadLabels>', description: 'The words it says, for another language or wording: title, accepted, maxSize, uploaded, failed, uploading, retry and remove.' },
  { name: 'children', type: 'ReactNode', description: 'What the drop zone shows, in place of the icon and text.' },
  { name: 'className', type: 'string', description: 'Classes for the whole component.' },
]

const usageCode = `import { useState } from 'react'
import { Button, FileUpload, type FileEntry } from '@refraction-ui/react'

export function Photos({ onSend }: { onSend: (files: FileEntry[]) => void }) {
  const [files, setFiles] = useState<FileEntry[]>([])

  return (
    <form
      onSubmit={(event) => {
        event.preventDefault()
        onSend(files)
      }}
    >
      <FileUpload
        multiple
        accept="image/*"
        maxFiles={3}
        files={files}
        onFilesChange={setFiles}
      />
      <Button type="submit" className="mt-4" disabled={files.length === 0}>
        Send
      </Button>
    </form>
  )
}`

const astroCode = `---
import { FileUpload } from '@refraction-ui/astro'
---

<FileUpload id="photos" multiple accept="image/*" maxFiles={3} />

<script>
  document.getElementById('photos')?.addEventListener('rfr-file-upload-change', (event) => {
    console.log((event as CustomEvent).detail.files)
  })
</script>`

const progressCode = `import { useState } from 'react'
import { FileUpload, type FileEntry } from '@refraction-ui/react'

export function Attachments() {
  const [files, setFiles] = useState<FileEntry[]>([])
  const update = (id: string, change: Partial<FileEntry>) =>
    setFiles((all) => all.map((f) => (f.id === id ? { ...f, ...change } : f)))

  // file.file is the chosen File. send() is your own request.
  const upload = (file: FileEntry) =>
    send(file.file, (progress) => update(file.id, { status: 'uploading', progress })).then(
      () => update(file.id, { status: 'complete', progress: 100 }),
      (error) => update(file.id, { status: 'error', error: error.message }),
    )

  return (
    <FileUpload
      multiple
      files={files}
      onFilesChange={setFiles}
      onFilesSelected={(all) => all.filter((f) => !files.some(({ id }) => id === f.id)).forEach(upload)}
      onRetry={upload}
    />
  )
}`

const astroProgressCode = `---
import { FileUpload } from '@refraction-ui/astro'
---

<FileUpload id="attachments" multiple retry />

<script>
  import type { FileEntry } from '@refraction-ui/astro'

  const el = document.getElementById('attachments')!
  let files: FileEntry[] = []
  const update = (id: string, change: Partial<FileEntry>) => {
    files = files.map((f) => (f.id === id ? { ...f, ...change } : f))
    el.dispatchEvent(new CustomEvent('rfr-file-upload-set', { detail: { files } }))
  }

  // file.file is the chosen File. send() is your own request.
  const upload = (file: FileEntry) =>
    send(file.file, (progress) => update(file.id, { status: 'uploading', progress })).then(
      () => update(file.id, { status: 'complete', progress: 100 }),
      (error) => update(file.id, { status: 'error', error: error.message }),
    )

  // Sent when files are added, one is removed, or one is tried again.
  el.addEventListener('rfr-file-upload-change', (event) => {
    const next: FileEntry[] = (event as CustomEvent).detail.files
    const added = next.filter((f) => !files.some(({ id }) => id === f.id))
    files = next
    added.forEach(upload)
  })
  el.addEventListener('rfr-file-upload-retry', (event) => upload((event as CustomEvent).detail.file))
</script>`

const brandCode = `:root {
  --rfr-file-upload-radius: 1.5rem;
  --rfr-file-upload-border: hsl(var(--primary) / 0.5);
  --rfr-file-upload-icon-bg: hsl(var(--primary-soft));
  --rfr-file-upload-icon-fg: hsl(var(--primary-soft-foreground));
}`

export default function FileUploadPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">File Upload</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Drop files on it, or press it to choose them. It checks their kind and size, lists them, and shows how far
          each one is.
        </p>
      </div>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Images and PDFs</h2>
        <p className="text-sm text-muted-foreground">Takes up to five files of at most 10 MB. Add one, and it is on the list below.</p>
        <FileUploadExamples section="basic" />
      </section>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Progress and retry</h2>
        <p className="text-sm text-muted-foreground">
          Keep the list yourself to show how far each file is and why one failed. Retry the failed file, or add one.
        </p>
        <FileUploadExamples section="progress" />
        <CodeBlock frameworks={{ react: progressCode, astro: astroProgressCode }} />
      </section>
      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Set these on any element around the upload; a property that is not set follows the theme.{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">fileUploadTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={fileUploadProps} />
      </section>
    </div>
  )
}
