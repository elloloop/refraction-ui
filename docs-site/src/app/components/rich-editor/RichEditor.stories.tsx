import * as React from 'react'
// The site does not depend on the headless core, which is where the looks are.
import {
  richEditorActionClass,
  richEditorContentClass,
  richEditorCountClass,
  richEditorIconClass,
  richEditorIconPaths,
  richEditorSeparatorClass,
  richEditorToolbarClass,
  richEditorVariants,
} from '../../../../../packages/rich-editor/src/rich-editor.styles'

const meta = { title: 'Chat & AI/RichEditor' }
export default meta

const groups = [
  { bold: 'Bold', italic: 'Italic', strikethrough: 'Strikethrough', code: 'Code' },
  { heading: 'Heading', blockquote: 'Blockquote', 'list-item': 'List' },
  { undo: 'Undo', redo: 'Redo' },
]

/** What the Astro component draws: React has no component of its own yet. */
function Drawing({ label, content = '', placeholder = 'Start typing...', readOnly, pressed = [], count }: {
  label: string
  content?: string
  placeholder?: string
  readOnly?: boolean
  pressed?: string[]
  count?: [string, string]
}) {
  return (
    <div className={richEditorVariants({ state: readOnly ? 'readOnly' : 'editable' })}>
      {!readOnly && (
        <div role="toolbar" aria-label={`Formatting of ${label}`} className={richEditorToolbarClass}>
          {groups.map((group, i) => (
            <React.Fragment key={i}>
              {i > 0 && <span aria-hidden="true" className={richEditorSeparatorClass} />}
              {Object.entries(group).map(([action, name]) => (
                <button
                  key={action}
                  type="button"
                  aria-label={name}
                  title={name}
                  aria-pressed={i < 2 ? pressed.includes(action) : undefined}
                  className={richEditorActionClass}
                >
                  <svg aria-hidden="true" viewBox="0 0 24 24" className={richEditorIconClass}>
                    <path d={richEditorIconPaths[action]} />
                  </svg>
                </button>
              ))}
            </React.Fragment>
          ))}
        </div>
      )}
      <div
        role="textbox"
        aria-label={label}
        aria-multiline="true"
        aria-readonly={readOnly}
        contentEditable={!readOnly}
        suppressContentEditableWarning
        tabIndex={0}
        data-placeholder={placeholder}
        data-empty={content === '' ? '' : undefined}
        className={richEditorContentClass}
        dangerouslySetInnerHTML={{ __html: content }}
      />
      {count && (
        <div className={richEditorCountClass}>
          <span>{count[0]}</span>
          <span>{count[1]}</span>
        </div>
      )}
    </div>
  )
}

const notes =
  '<h2>Release notes</h2>' +
  '<p>The <strong>export</strong> button now sits next to <em>Share</em>, and <s>four</s> two steps are enough. Run <code>pnpm build</code> or read <a href="#guide">the guide</a>.</p>' +
  '<ul><li>Faster search</li><li>Filters keep their state</li></ul>' +
  '<ol><li>Open the report</li><li>Press Export</li></ol>' +
  '<blockquote>Ship small, ship often.</blockquote>' +
  '<pre>git push</pre>'
const unbroken = '<p>https://example.com/reports/a-very-long-address-that-has-no-place-to-break-0123456789012345678901234567890123456789</p>'

/** Every kind of text, an empty editor, one that can only be read, and little room. */
export const Everything = {
  render: () => (
    <div className="grid grid-cols-[3fr_2fr] items-start gap-4">
      <Drawing label="Notes" content={notes} pressed={['bold', 'heading']} count={['196 chars', '36 words']} />
      <div className="space-y-4">
        <Drawing label="Comment" placeholder="Write a comment" count={['0 chars', '0 words']} />
        <Drawing label="Address" content={unbroken} />
        <Drawing label="Agreement" readOnly content="<p>You may cancel at any time. <strong>Nothing</strong> is charged after that.</p>" />
      </div>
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
      <Drawing
        label="Notes"
        pressed={['bold']}
        content='<p>Tell us about <strong>your project</strong>, or read <a href="#guide">the guide</a>.</p>'
        count={['41 chars', '8 words']}
      />
    </div>
  ),
}

export const ComingSoon = {
  render: () => (
    <div className="max-w-md space-y-3 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6">
      <span className="inline-flex items-center rounded-md bg-muted px-2 py-0.5 text-xs font-medium text-muted-foreground">
        Coming soon
      </span>
      <h3 className="text-lg font-semibold tracking-tight text-foreground">Rich Editor for React</h3>
      <p className="text-sm text-muted-foreground leading-relaxed">
        A rich text editor with a formatting toolbar. The Astro component and the headless core are there; the React component is
        not yet.
      </p>
    </div>
  ),
}
