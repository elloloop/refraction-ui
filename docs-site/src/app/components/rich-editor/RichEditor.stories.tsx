import * as React from 'react'
import { RichEditor } from '@refraction-ui/react-rich-editor'

const meta = { title: 'Chat & AI/RichEditor' }
export default meta

const notes =
  '<h2>Release notes</h2>' +
  '<p>The <strong>export</strong> button now sits next to <em>Share</em>, and <s>four</s> two steps are enough. Run <code>pnpm build</code> or read <a href="#guide">the guide</a>.</p>' +
  '<ul><li>Faster search</li><li>Filters keep their state</li></ul>' +
  '<ol><li>Open the report</li><li>Press Export</li></ol>' +
  '<blockquote>Ship small, ship often.</blockquote>' +
  '<pre>git push</pre>'
const unbroken = '<p>https://example.com/reports/a-very-long-address-that-has-no-place-to-break-0123456789012345678901234567890123456789</p>'

/** Puts the caret in the element that matches, so the toolbar shows its formats, and presses a button. */
function Caret({ at, press, children }: { at: string; press?: string; children: React.ReactNode }) {
  const around = React.useRef<HTMLDivElement>(null)
  React.useEffect(() => {
    const words = around.current?.querySelector(`[role=textbox] ${at}`)
    if (words) document.getSelection()?.setBaseAndExtent(words, 0, words, words.childNodes.length)
    const timer = setTimeout(() => around.current?.querySelector<HTMLElement>(`[aria-label="${press}"]`)?.click(), 100)
    return () => clearTimeout(timer)
  }, [at, press])
  return <div ref={around}>{children}</div>
}

/** Every kind of text, an empty editor, one that can only be read, one from right to left, and little room. */
export const Everything = {
  render: () => (
    <div className="grid grid-cols-[3fr_2fr] items-start gap-4">
      <Caret at="strong">
        <RichEditor aria-label="Notes" defaultValue={notes} showCount />
      </Caret>
      <div className="space-y-4">
        <RichEditor aria-label="Comment" placeholder="Write a comment" showCount />
        <RichEditor aria-label="Address" defaultValue={unbroken} />
        <RichEditor aria-label="Agreement" readOnly defaultValue="<p>You may cancel at any time. <strong>Nothing</strong> is charged after that.</p>" />
        <div dir="rtl">
          <RichEditor aria-label="From right to left" defaultValue="<ul><li>خبز طازج</li><li>قهوة</li></ul>" showCount />
        </div>
      </div>
    </div>
  ),
}

/** The row for a link's address, wide and narrow. */
export const LinkAddress = {
  render: () => (
    <div className="grid max-w-3xl grid-cols-[3fr_12rem] items-start gap-4">
      <Caret at="a" press="Link">
        <RichEditor aria-label="Notes" defaultValue='<p>Read <a href="https://example.com/guide">the guide</a> first.</p>' />
      </Caret>
      <Caret at="p" press="Link">
        <RichEditor aria-label="Narrow notes" defaultValue="<p>Read the guide first.</p>" />
      </Caret>
    </div>
  ),
}

/** A brand's own editor, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="w-[36rem]"
      style={{
        '--rfr-rich-editor-bg': 'hsl(var(--muted))',
        '--rfr-rich-editor-toolbar-bg': 'hsl(var(--background))',
        '--rfr-rich-editor-border': 'hsl(var(--foreground))',
        '--rfr-rich-editor-border-width': '2px',
        '--rfr-rich-editor-divider-bg': 'hsl(var(--foreground))',
        '--rfr-rich-editor-radius': '1.25rem',
        '--rfr-rich-editor-padding-x': '1.25rem',
        '--rfr-rich-editor-padding-y': '1rem',
        '--rfr-rich-editor-font-size': '1rem',
        '--rfr-rich-editor-link': 'hsl(var(--foreground))',
        '--rfr-rich-editor-action-radius': '9999px',
        '--rfr-rich-editor-action-bg-active': 'hsl(var(--foreground))',
        '--rfr-rich-editor-action-fg-active': 'hsl(var(--background))',
        '--rfr-rich-editor-shadow': 'none',
      } as React.CSSProperties}
    >
      <Caret at="strong">
        <RichEditor
          aria-label="Notes"
          defaultValue='<p>Tell us about <strong>your project</strong>, or read <a href="#guide">the guide</a>.</p>'
          showCount
        />
      </Caret>
    </div>
  ),
}
