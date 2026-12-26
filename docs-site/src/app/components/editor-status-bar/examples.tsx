'use client'

import * as React from 'react'
import { EditorStatusBar } from '@refraction-ui/react-editor-status-bar'

const python = `def unique(items):
    """Each item once, in the order they came."""
    seen = set()
    for item in items:
        if item not in seen:
            seen.add(item)
            yield item`

const typescript = `export function sum(values: number[]): number {
  return values.reduce((total, value) => total + value, 0)
}`

const frame =
  'overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-background'

/** The numbers beside the lines of some code. */
export function LineNumbers({ code }: { code: string }) {
  return (
    <pre className="select-none text-right text-muted-foreground" aria-hidden="true">
      {code
        .split('\n')
        .map((_, index) => index + 1)
        .join('\n')}
    </pre>
  )
}

/** The editor the bar belongs to. */
export function EditorPane({ code, children }: { code: string; children: React.ReactNode }) {
  return (
    <div className={frame}>
      <div className="flex gap-4 overflow-hidden p-4 font-mono text-sm leading-relaxed">
        <LineNumbers code={code} />
        <pre className="text-foreground">{code}</pre>
      </div>
      {children}
    </div>
  )
}

/** An editor to type in, so that the bar has something to say. */
function LiveEditor() {
  const [code, setCode] = React.useState(python)
  const [position, setPosition] = React.useState({ line: 1, col: 1 })

  const follow = (event: React.SyntheticEvent<HTMLTextAreaElement>) => {
    const { value, selectionEnd } = event.currentTarget
    const before = value.slice(0, selectionEnd).split('\n')
    setPosition({ line: before.length, col: before[before.length - 1].length + 1 })
  }

  return (
    <div className={`${frame} focus-within:outline-2 focus-within:outline-offset-2 focus-within:outline-ring`}>
      <div className="flex gap-4 p-4 font-mono text-sm leading-relaxed">
        <LineNumbers code={code} />
        <textarea
          aria-label="unique.py"
          value={code}
          rows={code.split('\n').length}
          wrap="off"
          spellCheck={false}
          autoCapitalize="off"
          autoCorrect="off"
          onChange={(event) => {
            setCode(event.target.value)
            follow(event)
          }}
          onSelect={follow}
          className="block min-w-0 flex-1 resize-none overflow-y-hidden bg-transparent text-foreground outline-none"
        />
      </div>
      <EditorStatusBar
        aria-live="off"
        line={position.line}
        col={position.col}
        indentation="Spaces: 4"
        language="Python 3.14"
        encoding="UTF-8"
        eol="LF"
        status={code === python ? 'Saved' : 'Not saved'}
      />
    </div>
  )
}

function OwnSegments() {
  return (
    <EditorPane code={typescript}>
      <EditorStatusBar
        segments={[
          { id: 'branch', label: 'main', tone: 'accent' },
          { id: 'problems', label: '0 errors, 2 warnings' },
          { id: 'language', label: 'TypeScript', align: 'right' },
          { id: 'formatter', label: 'Prettier', align: 'right', tone: 'muted' },
        ]}
      />
    </EditorPane>
  )
}

interface EditorStatusBarExamplesProps {
  section: 'live' | 'segments'
}

export function EditorStatusBarExamples({ section }: EditorStatusBarExamplesProps) {
  return section === 'live' ? <LiveEditor /> : <OwnSegments />
}
