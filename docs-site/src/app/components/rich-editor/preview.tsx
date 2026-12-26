import {
  richEditorActionClass,
  richEditorContentClass,
  richEditorIconClass,
  richEditorIconPaths,
  richEditorSeparatorClass,
  richEditorToolbarClass,
  richEditorVariants,
} from '@refraction-ui/rich-editor'

const groups = [
  ['bold', 'italic', 'code'],
  ['heading', 'blockquote', 'list-item'],
  ['undo', 'redo'],
]
const pressed = ['bold']

/** What the components page shows for Rich Editor: its markup, as there is no React component yet. */
export default function Preview() {
  return (
    <div className={`${richEditorVariants()} w-full max-w-80 [--rfr-rich-editor-height:0px]`}>
      <div className={richEditorToolbarClass}>
        {groups.map((names, i) => (
          <div key={names[0]} className="contents">
            {i > 0 && <span className={richEditorSeparatorClass} />}
            {names.map((name) => (
              <button key={name} type="button" tabIndex={-1} aria-label={name} aria-pressed={pressed.includes(name)} className={richEditorActionClass}>
                <svg viewBox="0 0 24 24" className={richEditorIconClass}>
                  <path d={richEditorIconPaths[name]} />
                </svg>
              </button>
            ))}
          </div>
        ))}
      </div>
      <div className={richEditorContentClass}>
        <h3 className="!mt-0 !mb-1">Launch notes</h3>
        <p className="!my-0">
          We ship on <strong>Thursday</strong>. Ask in <code>#launch</code> for a preview.
        </p>
        <blockquote className="!mt-2 !mb-0">Small steps, every week.</blockquote>
      </div>
    </div>
  )
}
