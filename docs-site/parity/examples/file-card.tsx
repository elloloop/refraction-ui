import { FileCard } from '@refraction-ui/react-file-card'
import type { Examples } from '../main'

const act = () => {}

const column = { display: 'flex', flexDirection: 'column', gap: 12 } as const

const examples: Examples = {
  kinds: () => (
    <div style={column}>
      <FileCard name="notes.pdf" mimeType="application/pdf" sizeBytes={245760} />
      <FileCard name="engine.png" mimeType="image/png" sizeBytes={2621440} dimensions={{ width: 1920, height: 1080 }} />
      <FileCard name="lecture.mp4" mimeType="video/mp4" sizeBytes={1288490189} duration={3725} />
      <FileCard name="interview.mp3" sizeBytes={5242880} duration={65} />
      <FileCard name="tables.zip" sizeBytes={0} />
      <FileCard name="engine.dart" sizeBytes={1023} />
      <FileCard name="accounts.xlsx" />
      <FileCard name="mystery" />
    </div>
  ),
  kindsMore: () => (
    <div style={column}>
      <FileCard name="letter.docx" sizeBytes={1048575} />
      <FileCard name="talk.pptx" sizeBytes={1536} />
      <FileCard name="readme.txt" sizeBytes={12} />
    </div>
  ),
  states: () => (
    <div style={column}>
      <FileCard name="engine.png" sizeBytes={2621440} status="uploading" progress={45} onCancel={act} />
      <FileCard name="notes.pdf" sizeBytes={245760} status="uploading" onCancel={act} />
      <FileCard name="tables.zip" sizeBytes={15728640} status="failed" error="The file is too large" onRetry={act} />
      <FileCard name="draft.txt" sizeBytes={512} status="failed" onRetry={act} />
      <FileCard name="accounts.xlsx" sizeBytes={40960} onDownload={act} />
    </div>
  ),
  open: () => <FileCard name="notes.pdf" sizeBytes={245760} onOpen={act} onDownload={act} />,
  long: () => (
    <div style={column}>
      <FileCard name="Notes by Ada Lovelace on the sketch of the analytical engine, final revision.pdf" sizeBytes={245760} onDownload={act} />
      <FileCard name="averyveryveryveryveryveryverylongfilename.backup-2026-01-01" maxNameLength={200} />
      <FileCard name="short-limit-name.png" maxNameLength={12} status="failed" error="The connection was lost while the file was on its way, so it did not arrive" onRetry={act} />
    </div>
  ),
  rtl: () => (
    <div dir="rtl" style={column}>
      <FileCard name="notes.pdf" sizeBytes={245760} onOpen={act} onDownload={act} />
      <FileCard name="engine.png" sizeBytes={2621440} status="uploading" progress={45} onCancel={act} />
    </div>
  ),
}

export default examples
