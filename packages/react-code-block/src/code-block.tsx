import * as React from 'react'
import {
  codeBlockCopiedDuration,
  codeBlockCopyButtonClass,
  codeBlockCopyIconClass,
  codeBlockCopyIconPaths,
  codeBlockCopyLabels,
  codeBlockLabel,
  codeBlockLanguageClass,
  createCodeBlock,
  createCodeBlockHeader,
  createCodeBlockContent,
  codeBlockVariants,
  codeBlockHeaderVariants,
  codeBlockContentVariants,
} from '@refraction-ui/code-block'
import { cn, codeTokenClass, copyText, highlightCode } from '@refraction-ui/shared'

export interface CodeBlockProps extends React.HTMLAttributes<HTMLDivElement> {
  /**
   * The code. The block draws it with its header and its syntax colours. Leave
   * it out to put the parts together yourself.
   */
  code?: string
  /** Colours the `code`, and stands at the start of the header. */
  language?: string
  /** Stands in the header in place of the language, such as the name of a file. */
  header?: React.ReactNode
  /** Whether a button in the header copies the `code`. */
  showCopyButton?: boolean
  /**
   * What a screen reader calls the `code` when it takes the focus, to be
   * scrolled with the arrow keys. The language by default, else "Code".
   * Without `code` it names the block itself.
   */
  'aria-label'?: string
}

export const CodeBlock = React.forwardRef<HTMLDivElement, CodeBlockProps>(function CodeBlock(
  { className, code, language, header, showCopyButton = true, 'aria-label': label, children, ...props },
  ref,
) {
  const api = createCodeBlock()
  const start = header ?? (language && <span className={codeBlockLanguageClass}>{language}</span>)
  return (
    <div
      ref={ref}
      className={cn(codeBlockVariants(), className)}
      aria-label={code === undefined ? label : undefined}
      {...api.dataAttributes}
      {...props}
    >
      {code !== undefined && (
        <>
          {(start || showCopyButton) && (
            <CodeBlockHeader>
              {start}
              {showCopyButton && <CopyButton code={code} />}
            </CodeBlockHeader>
          )}
          <CodeBlockContent role="group" aria-label={codeBlockLabel(label, language)}>
            <HighlightedCode code={code} language={language} />
          </CodeBlockContent>
        </>
      )}
      {children}
    </div>
  )
})

function HighlightedCode({ code, language }: { code: string; language?: string }) {
  return React.useMemo(
    () =>
      highlightCode(code, language).map(({ text, kind }, index) =>
        kind ? (
          <span key={index} className={codeTokenClass(kind)}>
            {text}
          </span>
        ) : (
          text
        ),
      ),
    [code, language],
  )
}

function CopyButton({ code }: { code: string }) {
  const [copied, setCopied] = React.useState(false)
  const timer = React.useRef<ReturnType<typeof setTimeout>>(undefined)
  React.useEffect(() => () => clearTimeout(timer.current), [])

  const copy = async () => {
    if (!(await copyText(code))) return
    clearTimeout(timer.current)
    setCopied(true)
    timer.current = setTimeout(() => setCopied(false), codeBlockCopiedDuration)
  }
  const state = copied ? 'copied' : 'copy'
  return (
    <button type="button" className={codeBlockCopyButtonClass} data-copied={copied || undefined} onClick={copy}>
      <svg
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        strokeWidth="2"
        strokeLinecap="round"
        strokeLinejoin="round"
        aria-hidden="true"
        className={codeBlockCopyIconClass}
      >
        <path d={codeBlockCopyIconPaths[state]} />
      </svg>
      <span aria-live="polite">{codeBlockCopyLabels[state]}</span>
    </button>
  )
}

export const CodeBlockHeader = React.forwardRef<HTMLDivElement, React.HTMLAttributes<HTMLDivElement>>(
  function CodeBlockHeader({ className, ...props }, ref) {
    const api = createCodeBlockHeader()
    return (
      <div
        ref={ref}
        className={cn(codeBlockHeaderVariants(), className)}
        {...api.dataAttributes}
        {...props}
      />
    )
  },
)

/**
 * The code. It is a tab stop, so that the arrow keys can scroll long lines;
 * `tabIndex={undefined}` takes that away. It runs from left to right on every
 * page.
 */
export const CodeBlockContent = React.forwardRef<HTMLPreElement, React.HTMLAttributes<HTMLPreElement>>(
  function CodeBlockContent({ className, ...props }, ref) {
    const api = createCodeBlockContent()
    return (
      <pre
        ref={ref}
        tabIndex={0}
        dir="ltr"
        className={cn(codeBlockContentVariants(), className)}
        {...api.dataAttributes}
        {...props}
      />
    )
  },
)
