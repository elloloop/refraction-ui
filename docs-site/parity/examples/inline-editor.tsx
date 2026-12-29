import { InlineEditor } from '@refraction-ui/react-inline-editor'
import type { Examples } from '../main'

const column = 'flex w-96 max-w-full flex-col gap-4'

const examples: Examples = {
  viewing: () => (
    <div className={column}>
      <InlineEditor value="Notes about the launch." />
      <InlineEditor value="" />
      <InlineEditor value="" placeholder="Add a description" />
      <InlineEditor value="A description that is much longer than one line of this editor, so that it wraps onto the lines below it and the frame grows to hold all of it." />
      <InlineEditor value={'First line\n\nThird line after an empty one'} />
    </div>
  ),
  one: () => (
    <div className={column}>
      <InlineEditor value="Notes about the launch." />
    </div>
  ),
  markdown: () => (
    <div className={column}>
      <InlineEditor value={'# Launch\n- **Ada** writes the notes\n- [Grace](https://example.com) checks them'} />
    </div>
  ),
  rtl: () => (
    <div className={column} dir="rtl">
      <InlineEditor value="Notes about the launch." />
    </div>
  ),
}
export default examples
