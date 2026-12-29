import * as React from 'react'
import {
  createTerminal,
  terminalVariants,
  terminalLineVariants,
  terminalPromptClass,
  type TerminalLine,
} from '@refraction-ui/terminal'
import { cn } from '@refraction-ui/shared'

export type { TerminalLine, TerminalLineKind } from '@refraction-ui/terminal'

/** Height cap for the scrollable terminal surface. */
export type TerminalMaxHeight = 'sm' | 'md' | 'lg' | 'none'

export interface TerminalProps extends React.HTMLAttributes<HTMLDivElement> {
  /** Lines to render in order. Each line's `kind` determines its styling. */
  lines: TerminalLine[]
  /**
   * Prompt symbol prepended to `command` lines.
   * @default '$'
   */
  promptSymbol?: string
  /**
   * Maximum height of the scroll region before it becomes scrollable.
   * @default 'md'
   */
  maxHeight?: TerminalMaxHeight
  /**
   * What a screen reader calls it, such as `'Run output'`.
   * @default 'Terminal output'
   */
  'aria-label'?: string
}

/**
 * Whether the element has something to scroll to. Only then is it a tab stop.
 * Before it is measured, as on a server, it counts as one.
 */
function useScrolls(ref: React.RefObject<HTMLElement | null>): boolean {
  const [scrolls, setScrolls] = React.useState(true)
  React.useEffect(() => {
    const element = ref.current
    if (!element) return
    const read = () =>
      setScrolls(element.scrollWidth > element.clientWidth || element.scrollHeight > element.clientHeight)
    read()
    // A font that arrives late makes lines longer without resizing the element.
    document.fonts?.ready.then(read)
    if (typeof ResizeObserver === 'undefined') return
    const observer = new ResizeObserver(read)
    observer.observe(element)
    return () => observer.disconnect()
  })
  return scrolls
}

/**
 * Terminal — a read-only output console panel.
 *
 * Renders a monospaced scroll region (`role="log"`, `aria-live="polite"`) with
 * each line styled by its semantic kind:
 * - `command` — heavier, after the prompt symbol
 * - `stdout`  — plain
 * - `stderr`  — in the colour of errors
 * - `info`    — quieter
 * - `success` — in the colour of success
 *
 * This is a presentational component — it has no internal state and takes no
 * typing; the keyboard only scrolls it,
 * and it is a tab stop only while there is something to scroll. Pass new lines from the parent to stream output.
 */
export const Terminal = React.forwardRef<HTMLDivElement, TerminalProps>(
  function Terminal(
    {
      lines,
      promptSymbol = '$',
      maxHeight = 'md',
      className,
      'aria-label': ariaLabel = 'Terminal output',
      ...props
    },
    ref,
  ) {
    const api = createTerminal({ label: ariaLabel })
    const own = React.useRef<HTMLDivElement>(null)
    React.useImperativeHandle(ref, () => own.current as HTMLDivElement, [])
    const scrolls = useScrolls(own)

    return (
      <div
        ref={own}
        tabIndex={scrolls ? 0 : undefined}
        className={cn(terminalVariants({ maxHeight }), className)}
        {...api.ariaProps}
        {...api.dataAttributes}
        {...props}
      >
        {lines.map((line, index) => {
          const key = line.id ?? index
          return (
            <span key={key} className={terminalLineVariants({ kind: line.kind })}>
              {line.kind === 'command' ? (
                <>
                  <span className={terminalPromptClass}>{promptSymbol}</span>
                  {line.text}
                </>
              ) : (
                line.text
              )}
            </span>
          )
        })}
      </div>
    )
  },
)
