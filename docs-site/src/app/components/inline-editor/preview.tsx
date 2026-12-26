import { InlineEditor } from '@refraction-ui/react-inline-editor'

/** What the components page shows for Inline Editor. */
export default function Preview() {
  return (
    <div className="w-60">
      <InlineEditor value={'Team lunch on Friday.\nPick a place by Wednesday.'} />
    </div>
  )
}
