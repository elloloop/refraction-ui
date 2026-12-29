import * as React from 'react'
import { FileUpload, type FileUploadProps } from '@refraction-ui/react-file-upload'
import type { Examples } from '../main'

type Entry = NonNullable<FileUploadProps['files']>[number]

const listed: Entry[] = [
  { id: 'a', name: 'notes.pdf', size: 245760, type: 'application/pdf', progress: 100, status: 'complete' },
  { id: 'b', name: 'engine.png', size: 2621440, type: 'image/png', progress: 45, status: 'uploading' },
  { id: 'c', name: 'tables.zip', size: 15728640, type: 'application/zip', progress: 30, status: 'error', error: 'The file is too large' },
  { id: 'd', name: 'draft.txt', size: 512, type: 'text/plain', progress: 0, status: 'error' },
  { id: 'e', name: 'waiting.csv', size: 0, type: 'text/csv', progress: 0, status: 'pending' },
]

const long: Entry[] = [
  { id: 'l', name: 'Notes by Ada Lovelace on the sketch of the analytical engine, final revision.pdf', size: 1288490189, type: 'application/pdf', progress: 70, status: 'uploading' },
  { id: 'm', name: 'averyveryveryveryveryveryveryveryveryveryverylongfilenamewithoutanyspaces.png', size: 2048, type: 'image/png', progress: 0, status: 'error', error: 'The connection was lost while the file was on its way, so it did not arrive' },
]

function Listed({ start, ...props }: { start: Entry[] } & FileUploadProps) {
  const [files, setFiles] = React.useState(start)
  return <FileUpload multiple {...props} files={files} onFilesChange={setFiles} onRetry={() => {}} />
}

const examples: Examples = {
  empty: () => <FileUpload />,
  hints: () => <FileUpload accept="image/*,.pdf,.docx" maxSize={10485760} multiple />,
  files: () => <Listed start={listed} />,
  long: () => <Listed start={long} accept="application/vnd.ms-excel,text/plain,application/json" maxSize={500} />,
  disabled: () => <Listed start={listed.slice(0, 1)} disabled maxSize={1048576} />,
  rtl: () => (
    <div dir="rtl">
      <Listed start={listed.slice(0, 3)} accept=".pdf" maxSize={10485760} />
    </div>
  ),
}

export default examples
