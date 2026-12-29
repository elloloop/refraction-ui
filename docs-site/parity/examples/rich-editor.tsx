import { RichEditor } from '@refraction-ui/react-rich-editor'
import type { Examples } from '../main'

const html =
  '<h2>Meeting notes</h2><p>A plain first line.</p><p>Some <strong>bold</strong>, <em>italic</em>, <s>struck</s> and <code>code</code> words, and <a href="#x">a link</a>.</p><ul><li>Apples</li><li>Pears</li></ul><ol><li>First</li><li>Second</li></ol><blockquote><p>A quote worth keeping.</p></blockquote>'

const examples: Examples = {
  empty: () => <RichEditor />,
  filled: () => <RichEditor defaultValue={html} />,
  counted: () => <RichEditor defaultValue="<p>Ada Lovelace wrote the first program.</p>" showCount maxLength={200} />,
  readonly: () => <RichEditor defaultValue={html} readOnly />,
  bare: () => (
    <div className="flex flex-col gap-4">
      <RichEditor showToolbar={false} placeholder="Write a reply" />
      <RichEditor showToolbar={false} defaultValue={`<p>${'A line that goes on and on. '.repeat(12).trim()}</p>`} />
    </div>
  ),
  rtl: () => (
    <div dir="rtl">
      <RichEditor defaultValue="<p>A plain first line.</p><ul><li>Apples</li><li>Pears</li></ul>" showCount />
    </div>
  ),
}
export default examples
