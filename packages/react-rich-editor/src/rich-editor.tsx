import * as React from 'react'
import {
  countRichText,
  createRichText,
  richEditorActionClass,
  richEditorContentClass,
  richEditorCountClass,
  richEditorIconClass,
  richEditorIconPaths,
  richEditorLabels,
  richEditorLinkAddress,
  richEditorLinkButtonVariants,
  richEditorLinkInputClass,
  richEditorLinkRowClass,
  richEditorSeparatorClass,
  richEditorToolbarClass,
  richEditorTools,
  richEditorVariants,
  type RichEditorAction,
  type RichText,
} from '@refraction-ui/rich-editor'
import { cn } from '@refraction-ui/shared'

export interface RichEditorProps extends Omit<React.HTMLAttributes<HTMLDivElement>, 'children' | 'dangerouslySetInnerHTML' | 'defaultValue' | 'onChange'> {
  /**
   * The text as HTML, when you keep it yourself. It is put in as it is, so clean what other people wrote.
   */
  value?: string
  /** The text as HTML it starts with, when the editor keeps it. The same holds for it. */
  defaultValue?: string
  /** Called with the HTML each time the text or its formats change. */
  onValueChange?: (html: string) => void
  /** Shown while there is no text. */
  placeholder?: string
  /** The text can be read and copied, not changed. There is no toolbar. */
  readOnly?: boolean
  /** The most characters it takes. */
  maxLength?: number
  /** The row of formatting buttons. */
  showToolbar?: boolean
  /** Characters and words, below the text. */
  showCount?: boolean
  /** Sends the HTML with a form, under this name. */
  name?: string
}

/** The address of a link while it is typed. */
interface LinkDraft {
  address: string
  /** There is a link already, which can be taken away. */
  exists: boolean
  invalid: boolean
}

/**
 * Text with formats: headings, lists, quotes, links and more, from a toolbar or the keys. What it
 * takes and gives is HTML.
 */
export const RichEditor = React.forwardRef<HTMLDivElement, RichEditorProps>(function RichEditor(
  {
    value,
    defaultValue = '',
    onValueChange,
    placeholder = richEditorLabels.placeholder,
    readOnly = false,
    maxLength,
    showToolbar = true,
    showCount = false,
    name,
    className,
    'aria-label': label,
    'aria-labelledby': labelledBy,
    ...props
  },
  ref,
) {
  // The browser changes the text itself. React puts the same object in once, and never again.
  const [start] = React.useState(() => ({ __html: value ?? defaultValue }))
  const [content, setContent] = React.useState({ html: start.__html, text: '' })
  const [active, setActive] = React.useState<readonly RichEditorAction[]>([])
  const [link, setLink] = React.useState<LinkDraft | null>(null)
  const element = React.useRef<HTMLDivElement>(null)
  const richText = React.useRef<RichText | null>(null)
  /** The value that is in the element: the last one given, or told. */
  const shown = React.useRef(start.__html)

  const latest = React.useRef({ readOnly, maxLength, onValueChange })
  React.useEffect(() => {
    latest.current = { readOnly, maxLength, onValueChange }
  })

  React.useEffect(() => {
    const created = createRichText(element.current!, () => ({
      readOnly: latest.current.readOnly,
      maxLength: latest.current.maxLength,
      onActive: setActive,
      onChange: (change) => {
        shown.current = change.html
        setContent(change)
        latest.current.onValueChange?.(change.html)
      },
    }))
    richText.current = created
    setContent((before) => ({ ...before, text: created.getText() }))
    return created.destroy
  }, [])

  // After every change too: a value that did not follow it stands.
  React.useEffect(() => {
    if (value === undefined || value === shown.current || !richText.current) return
    shown.current = value
    richText.current.setContent(value)
    setContent({ html: value, text: richText.current.getText() })
  })

  const press = (action: RichEditorAction) => {
    if (action !== 'link') {
      richText.current?.run(action)
    } else if (link) {
      closeLink()
    } else {
      const address = richText.current?.startLink() ?? ''
      setLink({ address, exists: active.includes('link'), invalid: false })
    }
  }

  const closeLink = (address?: string) => {
    setLink(null)
    richText.current?.endLink(address)
  }

  const applyLink = (draft: LinkDraft) => {
    const address = richEditorLinkAddress(draft.address)
    if (address === null) setLink({ ...draft, invalid: true })
    else closeLink(address)
  }

  const count = countRichText(content.text)

  return (
    <div ref={ref} {...props} className={cn('rfr-rich-editor', richEditorVariants({ state: readOnly ? 'readOnly' : 'editable' }), className)}>
      {showToolbar && !readOnly && (
        // The selection stays in the text while a button is pressed.
        <div role="toolbar" aria-label={richEditorLabels.toolbar} className={richEditorToolbarClass} onMouseDown={(event) => event.preventDefault()}>
          {richEditorTools.map((tools, group) => (
            <React.Fragment key={group}>
              {group > 0 && <span aria-hidden="true" className={richEditorSeparatorClass} />}
              {tools.map((tool) => (
                <button
                  key={tool.action}
                  type="button"
                  aria-label={tool.label}
                  aria-pressed={tool.toggles ? active.includes(tool.action) : undefined}
                  aria-expanded={tool.action === 'link' ? link !== null : undefined}
                  title={tool.title}
                  className={richEditorActionClass}
                  onClick={() => press(tool.action)}
                >
                  <svg viewBox="0 0 24 24" aria-hidden="true" className={cn(richEditorIconClass, (tool.action === 'undo' || tool.action === 'redo') && 'rtl:-scale-x-100')}>
                    <path d={richEditorIconPaths[tool.action]} />
                  </svg>
                </button>
              ))}
            </React.Fragment>
          ))}
        </div>
      )}
      {link && !readOnly && (
        <div className={richEditorLinkRowClass}>
          <LinkInput
            draft={link}
            onChange={(address) => setLink({ ...link, address, invalid: false })}
            onApply={() => applyLink(link)}
            onCancel={() => closeLink()}
          />
          <button type="button" className={richEditorLinkButtonVariants({ action: 'apply' })} onClick={() => applyLink(link)}>
            {richEditorLabels.applyLink}
          </button>
          {link.exists && (
            <button type="button" className={richEditorLinkButtonVariants({ action: 'remove' })} onClick={() => closeLink('')}>
              {richEditorLabels.removeLink}
            </button>
          )}
        </div>
      )}
      <div
        ref={element}
        contentEditable={!readOnly}
        tabIndex={readOnly ? 0 : undefined}
        role="textbox"
        aria-label={label ?? (labelledBy ? undefined : richEditorLabels.text)}
        aria-labelledby={labelledBy}
        aria-multiline="true"
        aria-placeholder={placeholder}
        aria-readonly={readOnly || undefined}
        data-placeholder={placeholder}
        data-empty={start.__html.trim() === '' ? '' : undefined}
        className={richEditorContentClass}
        onFocus={() => setLink(null)}
        dangerouslySetInnerHTML={start}
      />
      {showCount && (
        <div className={richEditorCountClass}>
          <span>{count.chars}</span>
          <span>{count.words}</span>
        </div>
      )}
      {name && <input type="hidden" name={name} value={content.html} />}
    </div>
  )
})

/** The field for the address, which has the focus from the start. */
function LinkInput({ draft, onChange, onApply, onCancel }: {
  draft: LinkDraft
  onChange: (address: string) => void
  onApply: () => void
  onCancel: () => void
}) {
  const input = React.useRef<HTMLInputElement>(null)
  React.useEffect(() => {
    input.current?.focus()
    input.current?.select()
  }, [])
  React.useEffect(() => {
    if (draft.invalid) input.current?.focus()
  }, [draft.invalid])

  return (
    <input
      ref={input}
      type="text"
      inputMode="url"
      autoComplete="off"
      spellCheck={false}
      aria-label={richEditorLabels.linkAddress}
      aria-invalid={draft.invalid || undefined}
      placeholder={richEditorLabels.linkPlaceholder}
      className={richEditorLinkInputClass}
      value={draft.address}
      onChange={(event) => onChange(event.target.value)}
      onKeyDown={(event) => {
        // Neither the form nor the dialog around the editor hears of these.
        if (event.key === 'Enter') onApply()
        else if (event.key === 'Escape') onCancel()
        else return
        event.preventDefault()
        event.stopPropagation()
      }}
    />
  )
}
