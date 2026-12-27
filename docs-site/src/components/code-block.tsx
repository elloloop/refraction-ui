'use client'

import { useEffect, useState, type CSSProperties, type ReactNode } from 'react'
import { CopyButton } from './copy-button'
import { useFramework, type Framework } from './framework-context'
import { FrameworkTabs, frameworkNames } from './framework-tabs'
import { highlight } from './highlight'
import { Icon } from './icons'

interface CodeBlockProps {
  code?: string
  frameworks?: Partial<Record<Framework, string>>
  language?: string
  showLineNumbers?: boolean
  /** Stands at the head in place of the name of the language. */
  head?: ReactNode
  /** Shows this many lines first, and the rest when asked. Copying takes all of them. */
  fold?: number
}

/** The theme's own text colours, so that code changes with the page around it. */
const colours = {
  '--code-foreground': 'hsl(var(--foreground))',
  '--code-background': 'transparent',
  '--code-token-comment': 'hsl(var(--muted-foreground))',
  '--code-token-punctuation': 'hsl(var(--muted-foreground))',
  '--code-token-keyword': 'hsl(var(--primary-text))',
  '--code-token-string': 'hsl(var(--success-text))',
  '--code-token-string-expression': 'hsl(var(--success-text))',
  '--code-token-constant': 'hsl(var(--warning-text))',
  '--code-token-function': 'hsl(var(--info-text))',
  '--code-token-parameter': 'hsl(var(--foreground))',
  '--code-token-link': 'hsl(var(--primary-text))',
} as CSSProperties

const languageNames: Record<string, string> = {
  bash: 'Shell',
  css: 'CSS',
  dart: 'Dart',
  html: 'HTML',
  javascript: 'JavaScript',
  json: 'JSON',
  text: 'Text',
  ts: 'TypeScript',
  tsx: 'TSX',
  yaml: 'YAML',
}

/** A page writes a comment where there is no example to show yet. */
const isWritten = (code?: string) => Boolean(code && !/^\s*<!--[^>]*(pending|available via)[^>]*-->\s*$/.test(code))

export function CodeBlock({ code, frameworks, language = 'tsx', showLineNumbers = false, head, fold = Infinity }: CodeBlockProps) {
  const { framework } = useFramework()
  const options = (Object.keys(frameworks ?? {}) as Framework[]).filter((name) => isWritten(frameworks?.[name]))
  const shown = options.includes(framework) ? framework : options[0]
  const written = ((shown && frameworks?.[shown]) || code || '').trim()
  const lines = written.split('\n')
  const folds = lines.length > fold
  const [unfolded, setUnfolded] = useState(false)
  const source = folds && !unfolded ? lines.slice(0, fold).join('\n') : written
  const lang = shown === 'astro' ? 'astro' : language
  const [drawn, setDrawn] = useState({ source: '', html: '' })

  useEffect(() => {
    let wanted = true
    if (!source) return
    highlight(source, lang).then((html) => {
      if (wanted) setDrawn({ source, html })
    })
    return () => {
      wanted = false
    }
  }, [source, lang])

  if (!source) {
    return (
      <p className="rounded-[var(--card-radius,var(--radius))] border border-dashed border-border px-5 py-8 text-center text-sm text-muted-foreground">
        No example for {frameworkNames[framework]} yet.
      </p>
    )
  }

  const html = drawn.source === source ? drawn.html : ''

  return (
    <div
      data-highlighted={html ? 'true' : 'pending'}
      style={colours}
      className="overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-card"
    >
      <div className="flex h-11 items-center justify-between gap-3 border-b border-border pl-4 pr-1.5">
        {head ? (
          <div className="-ml-2">{head}</div>
        ) : shown && options.length > 1 ? (
          <div className="-ml-2">
            <FrameworkTabs value={shown} options={options} />
          </div>
        ) : (
          <span className="text-xs font-medium text-muted-foreground">
            {shown ? frameworkNames[shown] : (languageNames[language] ?? language)}
          </span>
        )}
        <CopyButton text={written} label="Copy the code" />
      </div>
      <div
        tabIndex={0}
        role="region"
        aria-label="Code"
        className={`overflow-x-auto p-4 text-[0.8125rem] leading-[1.65] [scrollbar-color:hsl(var(--border))_transparent] [scrollbar-width:thin] focus-visible:[outline-offset:-2px] [&_code]:block [&_code]:w-max [&_code]:min-w-full ${
          showLineNumbers
            ? '[counter-reset:line] [&_.line]:before:mr-5 [&_.line]:before:inline-block [&_.line]:before:w-5 [&_.line]:before:text-right [&_.line]:before:text-muted-foreground [&_.line]:before:content-[counter(line)] [&_.line]:before:[counter-increment:line]'
            : ''
        }`}
      >
        {html ? (
          <div dangerouslySetInnerHTML={{ __html: html.replace(' tabindex="0"', '') }} />
        ) : (
          <pre>
            <code>{source}</code>
          </pre>
        )}
      </div>
      {folds && (
        <button
          type="button"
          aria-expanded={unfolded}
          onClick={({ currentTarget }) => {
            setUnfolded(!unfolded)
            // What was read is gone from above the button, and the page would stay far below it.
            if (unfolded) requestAnimationFrame(() => currentTarget.scrollIntoView({ block: 'center' }))
          }}
          className="flex h-11 w-full items-center justify-center gap-1.5 border-t border-border text-sm font-medium text-foreground transition-colors hover:bg-muted focus-visible:[outline-offset:-2px]"
        >
          {unfolded ? 'Show less' : `Show all ${lines.length} lines`}
          <Icon
            name="chevron"
            width={14}
            height={14}
            className={`text-muted-foreground transition-transform duration-200 motion-reduce:transition-none ${unfolded ? 'rotate-180' : ''}`}
          />
        </button>
      )}
    </div>
  )
}
