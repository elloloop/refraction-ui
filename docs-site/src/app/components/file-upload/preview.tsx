import { FileUpload } from '@refraction-ui/react-file-upload'

/** What the components page shows for File Upload. */
export default function Preview() {
  return (
    <div className="w-full max-w-72">
      <FileUpload accept="image/*,.pdf" maxSize={10 * 1024 * 1024} />
    </div>
  )
}
