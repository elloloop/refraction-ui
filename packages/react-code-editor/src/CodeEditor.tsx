import * as React from 'react'
import {
  createCodeEditor,
  codeEditorVariants,
  codeEditorHeaderStyles,
  codeEditorActionsStyles,
  codeEditorActionStyles,
  codeEditorInputStyles,
  type CodeEditorSize,
  type CodeEditorTheme,
} from '@refraction-ui/code-editor'
import { cn } from '@refraction-ui/shared'

export interface CodeEditorProps {
  /** The code. Without it the editor keeps its own, which starts as `defaultValue`. */
  value?: string
  /** The code at the start, for an editor that keeps its own. */
  defaultValue?: string
  onChange?: (value: string) => void
  language?: string
  readOnly?: boolean
  theme?: CodeEditorTheme
  /** The size of the code. */
  size?: CodeEditorSize
  /** What a screen reader calls the code. By default it says the language. */
  'aria-label'?: string
  className?: string
  placeholder?: string
  /** Optional action buttons rendered in the header bar */
  actions?: Array<{ label: string; onClick: () => void }>
}

/**
 * CodeEditor component — a styled textarea-based code editor.
 *
 * Uses the headless @refraction-ui/code-editor core for state and ARIA.
 * Renders a monospace textarea with a header bar showing the language label and
 * optional action buttons. The code is plain text, without syntax colours.
 *
 * Tab indents. Escape before it, or Shift with it, moves the focus on:
 * otherwise the keyboard could never leave the code.
 *
 * `theme="dark"` draws the theme's dark palette on any page; `light` draws the
 * palette of the page.
 */
export const CodeEditor = React.forwardRef<HTMLDivElement, CodeEditorProps>(
  function CodeEditor(
    {
      value: valueProp,
      defaultValue = '',
      onChange,
      language = 'plaintext',
      readOnly = false,
      theme = 'light',
      size = 'default',
      'aria-label': ariaLabel,
      className,
      placeholder,
      actions,
    },
    ref,
  ) {
    const [ownValue, setOwnValue] = React.useState(defaultValue)
    const value = valueProp ?? ownValue
    const api = createCodeEditor({
      value,
      onChange: (next) => {
        if (valueProp === undefined) setOwnValue(next)
        onChange?.(next)
      },
      language,
      readOnly,
      theme,
    })
    const containerClasses = cn(codeEditorVariants({ theme, size }), className)

    function handleChange(e: React.ChangeEvent<HTMLTextAreaElement>) {
      api.setValue(e.target.value)
    }

    const leaving = React.useRef(false)

    function handleKeyDown(e: React.KeyboardEvent<HTMLTextAreaElement>) {
      if (e.key === 'Tab' && !e.shiftKey && !leaving.current && !readOnly) {
        e.preventDefault()
        const field = e.currentTarget
        field.setRangeText('  ', field.selectionStart, field.selectionEnd, 'end')
        field.dispatchEvent(new Event('input', { bubbles: true }))
      }
      leaving.current = e.key === 'Escape'
    }

    return (
      <div ref={ref} className={containerClasses} {...api.dataAttributes}>
        <div className={codeEditorHeaderStyles}>
          <span className="min-w-0 truncate">{api.getLanguageLabel()}</span>
          {actions && actions.length > 0 && (
            <div className={codeEditorActionsStyles}>
              {actions.map((action) => (
                <button
                  key={action.label}
                  type="button"
                  onClick={action.onClick}
                  className={codeEditorActionStyles}
                >
                  {action.label}
                </button>
              ))}
            </div>
          )}
        </div>
        <textarea
          value={value}
          onChange={handleChange}
          onKeyDown={handleKeyDown}
          onBlur={() => {
            leaving.current = false
          }}
          readOnly={readOnly}
          placeholder={placeholder}
          className={codeEditorInputStyles}
          spellCheck={false}
          autoCapitalize="off"
          autoComplete="off"
          autoCorrect="off"
          {...api.ariaProps}
          aria-label={ariaLabel ?? api.ariaProps['aria-label']}
        />
      </div>
    )
  },
)
