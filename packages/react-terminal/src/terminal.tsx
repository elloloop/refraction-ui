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
 * typing; the keyboard only scrolls it. Pass new lines from the parent to stream output.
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

    return (
      <div
        ref={ref}
        tabIndex={0}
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
