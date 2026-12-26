import { RichEditor } from '@refraction-ui/react-rich-editor'

const notes =
  '<h3 class="!mt-0 !mb-1">Launch notes</h3>' +
  '<p class="!my-0">We ship on <strong>Thursday</strong>. Ask in <code>#launch</code> for a preview.</p>' +
  '<blockquote class="!mt-2 !mb-0">Small steps, every week.</blockquote>'

/** What the components page shows for Rich Editor: a short note with a few formats. */
export default function Preview() {
  return <RichEditor aria-label="Launch notes" defaultValue={notes} className="w-full max-w-80 [--rfr-rich-editor-height:0px]" />
}
