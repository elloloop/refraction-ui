import * as React from 'react'
import {
  createInlineEditor,
  editorButtonVariants,
  editorFooterClass,
  editorPanesClass,
  editorPreviewPaneClass,
  editorTextareaClass,
  editorVariants,
  previewVariants,
  toolbarButtonClass,
  toolbarIconClass,
  toolbarIconPaths,
  toolbarVariants,
} from '@refraction-ui/inline-editor'
import { cn } from '@refraction-ui/shared'

// ---------------------------------------------------------------------------
// InlineEditor
// ---------------------------------------------------------------------------

export interface InlineEditorProps {
  value: string
  onSave?: (value: string) => void
  onCancel?: () => void
  className?: string
}

const { toolbarActions } = createInlineEditor({ value: '' })

export const InlineEditor = React.forwardRef<HTMLDivElement, InlineEditorProps>(
  function InlineEditor({ value, onSave, onCancel, className }, ref) {
    const [isEditing, setIsEditing] = React.useState(false)
    // What is shown: the last text that was given or saved.
    const [shown, setShown] = React.useState(value)
    const [draft, setDraft] = React.useState(value)
    const [given, setGiven] = React.useState(value)
    if (given !== value) {
      setGiven(value)
      setShown(value)
    }

    const rootRef = React.useRef<HTMLDivElement | null>(null)
    React.useImperativeHandle(ref, () => rootRef.current!, [])
    const textareaRef = React.useRef<HTMLTextAreaElement>(null)
    const caret = React.useRef<number | null>(null)
    const textId = React.useId()

    const wasEditing = React.useRef(false)
    React.useEffect(() => {
      if (isEditing) {
        const textarea = textareaRef.current
        textarea?.focus()
        textarea?.setSelectionRange(textarea.value.length, textarea.value.length)
      } else if (wasEditing.current) {
        // The button that was pressed is gone; the keyboard goes on from here.
        rootRef.current?.focus()
      }
      wasEditing.current = isEditing
    }, [isEditing])

    React.useEffect(() => {
      if (caret.current === null) return
      textareaRef.current?.focus()
      textareaRef.current?.setSelectionRange(caret.current, caret.current)
      caret.current = null
    })

    const startEditing = () => {
      setDraft(shown)
      setIsEditing(true)
    }

    const cancel = () => {
      setIsEditing(false)
      onCancel?.()
    }

    const save = () => {
      setShown(draft)
      setIsEditing(false)
      onSave?.(draft)
    }

    const insert = (syntax: string) => {
      // At the caret, before what is selected: nothing that was typed is lost.
      const at = textareaRef.current?.selectionStart ?? draft.length
      caret.current = at + syntax.length
      setDraft(draft.slice(0, at) + syntax + draft.slice(at))
    }

    if (!isEditing) {
      return (
        <div
          ref={rootRef}
          className={cn(editorVariants({ state: 'viewing' }), className)}
          onClick={startEditing}
          role="button"
          tabIndex={0}
          aria-label="Click to edit"
          aria-describedby={textId}
          onKeyDown={(event) => {
            if (event.key === 'Enter' || event.key === ' ') {
              event.preventDefault()
              startEditing()
            }
          }}
        >
          <div id={textId} className={previewVariants()}>
            {shown}
          </div>
        </div>
      )
    }

    return (
      <div ref={rootRef} className={cn(editorVariants({ state: 'editing' }), className)}>
        <div className={toolbarVariants()} role="toolbar" aria-label="Formatting toolbar">
          {toolbarActions.map((action) => (
            <button
              key={action.name}
              type="button"
              className={toolbarButtonClass}
              onClick={() => insert(action.syntax)}
              aria-label={action.name}
              title={action.name[0]!.toUpperCase() + action.name.slice(1)}
              data-action={action.name}
            >
              <svg className={toolbarIconClass} viewBox="0 0 24 24" aria-hidden="true">
                <path d={toolbarIconPaths[action.name]} />
              </svg>
            </button>
          ))}
        </div>
        <div className={editorPanesClass}>
          <textarea
            ref={textareaRef}
            value={draft}
            onChange={(event) => setDraft(event.target.value)}
            className={editorTextareaClass}
            aria-label="Editor content"
          />
          <div className={cn(editorPreviewPaneClass, previewVariants())} role="region" aria-label="Preview">
            {draft}
          </div>
        </div>
        <div className={editorFooterClass}>
          <button type="button" className={editorButtonVariants({ variant: 'ghost' })} onClick={cancel}>
            Cancel
          </button>
          <button type="button" className={editorButtonVariants({ variant: 'primary' })} onClick={save}>
            Save
          </button>
        </div>
      </div>
    )
  },
)
