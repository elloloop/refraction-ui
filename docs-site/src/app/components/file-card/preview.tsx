import { FileCard } from '@refraction-ui/react-file-card'

const MB = 1024 * 1024

/** What the components page shows for File Card. */
export default function Preview() {
  return (
    <div className="flex w-full max-w-72 flex-col gap-2">
      <FileCard name="Q3-report.pdf" sizeBytes={2.4 * MB} onOpen={() => {}} onDownload={() => {}} />
      <FileCard name="walkthrough.mp4" sizeBytes={96 * MB} status="uploading" progress={64} onCancel={() => {}} />
    </div>
  )
}
