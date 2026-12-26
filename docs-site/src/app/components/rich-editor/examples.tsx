'use client'

import { Fragment, useEffect, useRef, useState } from 'react'
import {
  richEditorActionClass,
  richEditorContentClass,
  richEditorCountClass,
  richEditorIconClass,
  richEditorIconPaths,
  richEditorSeparatorClass,
  richEditorToolbarClass,
  richEditorVariants,
} from '@refraction-ui/rich-editor'

interface RichEditorExamplesProps {
  section: 'basic' | 'readOnly'
}

const groups = [
  { bold: 'Bold', italic: 'Italic', strikethrough: 'Strikethrough' },
  { heading: 'Heading', blockquote: 'Blockquote', 'list-item': 'List' },
  { undo: 'Undo', redo: 'Redo' },
]

const letter =
  '<h2>Moving to the new studio</h2>' +
  '<p>We have the keys from <strong>Thursday</strong>. The van comes at nine, so please have your desk packed the evening before.</p>' +
  '<ul><li>Label every box with your name</li><li>Leave the plants until last</li></ul>' +
  '<blockquote>Coffee is on the house all week.</blockquote>'

const terms = '<p>You may cancel at any time. <strong>Nothing</strong> is charged after that, and your files stay with you.</p>'

/** What the Astro component draws and does, for a page in React, which has no component of its own yet. */
function Editor() {
  const text = useRef<HTMLDivElement>(null)
  const [pressed, setPressed] = useState<string[]>([])
  const [words, setWords] = useState<string>()

  /** The nearest element around the caret that matches, inside the text. */
  const around = (selector: string) => {
    const node = window.getSelection()?.anchorNode
    if (!node || !text.current?.contains(node)) return null
    const found = (node instanceof Element ? node : node.parentElement)?.closest(selector)
    return found && found !== text.current && text.current.contains(found) ? found : null
  }

  const read = () => setWords(text.current?.textContent ? text.current.innerText : '')

  useEffect(() => {
    read()
    const follow = () => {
      if (!text.current?.contains(window.getSelection()?.anchorNode ?? null)) return
      const formats = {
        bold: document.queryCommandState('bold'),
        italic: document.queryCommandState('italic'),
        strikethrough: document.queryCommandState('strikeThrough'),
        heading: around('h1, h2, h3') !== null,
        blockquote: around('blockquote') !== null,
        'list-item': around('ul') !== null,
      }
      setPressed(Object.entries(formats).flatMap(([name, on]) => (on ? [name] : [])))
    }
    document.addEventListener('selectionchange', follow)
    return () => document.removeEventListener('selectionchange', follow)
  }, [])

  const run = (action: string) => {
    text.current?.focus()
    if (action === 'heading') document.execCommand('formatBlock', false, around('h1, h2, h3') ? 'p' : 'h2')
    else if (action === 'blockquote' && around('blockquote')) document.execCommand('outdent')
    else if (action === 'blockquote') document.execCommand('formatBlock', false, 'blockquote')
    else document.execCommand({ 'list-item': 'insertUnorderedList', strikethrough: 'strikeThrough' }[action] ?? action)
    read()
  }

  const count = words?.trim() ? words.trim().split(/\s+/).length : 0

  return (
    <div className={richEditorVariants()}>
      {/* The selection stays in the text while a button is pressed. */}
      <div
        role="toolbar"
        aria-label="Formatting options"
        className={richEditorToolbarClass}
        onMouseDown={(event) => event.preventDefault()}
      >
        {groups.map((group, i) => (
          <Fragment key={i}>
            {i > 0 && <span aria-hidden="true" className={richEditorSeparatorClass} />}
            {Object.entries(group).map(([action, name]) => (
              <button
                key={action}
                type="button"
                aria-label={name}
                title={name}
                aria-pressed={i < 2 ? pressed.includes(action) : undefined}
                className={richEditorActionClass}
                onClick={() => run(action)}
              >
                <svg aria-hidden="true" viewBox="0 0 24 24" className={richEditorIconClass}>
                  <path d={richEditorIconPaths[action]} />
                </svg>
              </button>
            ))}
          </Fragment>
        ))}
      </div>
      <div
        ref={text}
        role="textbox"
        aria-label="Message to the team"
        aria-multiline="true"
        contentEditable
        suppressContentEditableWarning
        data-placeholder="Write to the team"
        data-empty={words?.trim() === '' ? '' : undefined}
        className={richEditorContentClass}
        onInput={read}
        dangerouslySetInnerHTML={{ __html: letter }}
      />
      <div className={richEditorCountClass}>
        <span>{words?.length ?? 0} chars</span>
        <span>{count} words</span>
      </div>
    </div>
  )
}

export function RichEditorExamples({ section }: RichEditorExamplesProps) {
  return (
    <div className="rounded-xl border border-border bg-card p-4 sm:p-8">
      <div className="mx-auto max-w-2xl">
        {section === 'basic' ? (
          <Editor />
        ) : (
          <div className={richEditorVariants({ state: 'readOnly' })}>
            <div
              role="textbox"
              aria-label="Terms"
              aria-multiline="true"
              aria-readonly="true"
              tabIndex={0}
              className={`${richEditorContentClass} [--rfr-rich-editor-height:0px]`}
              dangerouslySetInnerHTML={{ __html: terms }}
            />
          </div>
        )}
      </div>
    </div>
  )
}
