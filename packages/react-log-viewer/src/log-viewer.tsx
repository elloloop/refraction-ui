import * as React from 'react'
import {
  formatLogLines,
  logDateTime,
  logLine,
  logViewerCopiedDuration,
  logViewerCopyButtonClass,
  logViewerCopyIconClass,
  logViewerCopyIconPaths,
  logViewerDataClass,
  logViewerDotClass,
  logViewerEmptyClass,
  logViewerEntryClass,
  logViewerFilterClass,
  logViewerFilterLabels,
  logViewerFiltersClass,
  logViewerLabels,
  logViewerLevelClass,
  logViewerLevels,
  logViewerLevelVariants,
  logViewerListClass,
  logViewerMessageClass,
  logViewerTimeClass,
  logViewerToolbarClass,
  logViewerVariants,
  type LogEntry,
  type LogViewerLevel,
} from '@refraction-ui/log-viewer'
import { cn, copyText } from '@refraction-ui/shared'

export interface LogViewerProps extends Omit<React.HTMLAttributes<HTMLDivElement>, 'children'> {
  /** The entries, in the order they are shown. */
  logs: LogEntry[]
  /**
   * Whether the reader can choose which levels are shown.
   * @default true
   */
  showFilters?: boolean
  /**
   * Whether a button copies the entries that are shown.
   * @default true
   */
  showCopy?: boolean
  /** The height, in px or as a CSS length. Without it, 20rem or what a class says. */
  height?: number | string
  /** Draws an entry yourself. The filters and the copy button work as before. */
  renderItem?: (entry: LogEntry) => React.ReactNode
  /**
   * What a screen reader calls the entries when they take the focus, to be
   * scrolled with the arrow keys.
   * @default 'Log'
   */
  'aria-label'?: string
}

/** Whether the element has something to scroll to. Only then is it a tab stop. Before it is measured, as on a server, it counts as one. */
function useScrolls(ref: React.RefObject<HTMLElement | null>): boolean {
  const [scrolls, setScrolls] = React.useState(true)
  React.useEffect(() => {
    const element = ref.current
    if (!element) return
    const read = () =>
      setScrolls(element.scrollWidth > element.clientWidth || element.scrollHeight > element.clientHeight)
    read()
    if (typeof ResizeObserver === 'undefined') return
    const observer = new ResizeObserver(read)
    observer.observe(element)
    return () => observer.disconnect()
  })
  return scrolls
}

const never = () => () => {}

/** Whether the time zone is the reader's. A server does not know it, and the first render in the browser has to say what the server said. */
const useIsInBrowser = () =>
  React.useSyncExternalStore(
    never,
    () => true,
    () => false,
  )

/**
 * LogViewer — the entries of a log, for the people who look after an app.
 *
 * Each has its time, its level, its message and whatever else is known about
 * it. The buttons above show or hide a level, and copy what is shown.
 */
export const LogViewer = React.forwardRef<HTMLDivElement, LogViewerProps>(function LogViewer(
  {
    logs,
    showFilters = true,
    showCopy = true,
    height,
    renderItem,
    'aria-label': label = logViewerLabels.log,
    className,
    style,
    ...props
  },
  ref,
) {
  const isInBrowser = useIsInBrowser()
  const list = React.useRef<HTMLDivElement>(null)
  const scrolls = useScrolls(list)
  const [hidden, setHidden] = React.useState<readonly LogViewerLevel[]>([])
  const shown = hidden.length ? logs.filter(({ level }) => !hidden.includes(level)) : logs
  const toggle = (level: LogViewerLevel) =>
    setHidden((levels) => (levels.includes(level) ? levels.filter((other) => other !== level) : [...levels, level]))

  return (
    <div
      ref={ref}
      data-rfr-log-viewer=""
      className={cn(logViewerVariants(), className)}
      style={height === undefined ? style : { height, ...style }}
      {...props}
    >
      {(showFilters || showCopy) && (
        <div className={logViewerToolbarClass}>
          <div className={logViewerFiltersClass}>
            {showFilters &&
              logViewerLevels.map((level) => (
                <button
                  key={level}
                  type="button"
                  className={logViewerFilterClass}
                  aria-pressed={!hidden.includes(level)}
                  onClick={() => toggle(level)}
                >
                  <span aria-hidden="true" className={cn(logViewerDotClass, logViewerLevelVariants({ level }))} />
                  {logViewerFilterLabels[level]}
                </button>
              ))}
          </div>
          {showCopy && <CopyButton logs={shown} />}
        </div>
      )}
      {shown.length ? (
        <div
          ref={list}
          role="log"
          aria-live="off"
          aria-label={label}
          tabIndex={scrolls ? 0 : undefined}
          className={logViewerListClass}
        >
          {shown.map((entry, index) =>
            renderItem ? (
              <React.Fragment key={entry.id ?? index}>{renderItem(entry)}</React.Fragment>
            ) : (
              <Entry key={entry.id ?? index} entry={entry} utc={!isInBrowser} />
            ),
          )}
        </div>
      ) : (
        <div className={logViewerEmptyClass}>{logViewerLabels.empty}</div>
      )}
    </div>
  )
})

const Entry = React.memo(function Entry({ entry, utc }: { entry: LogEntry; utc: boolean }) {
  const { time, level, message, data } = logLine(entry, utc)
  return (
    <div className={logViewerEntryClass}>
      <time dateTime={logDateTime(entry.timestamp)} className={logViewerTimeClass}>
        {time}
      </time>
      <span className={cn(logViewerLevelClass, logViewerLevelVariants({ level: entry.level }))}>{level}</span>
      <span className={logViewerMessageClass}>
        {message}
        {data !== undefined && <span className={logViewerDataClass}>{data}</span>}
      </span>
    </div>
  )
})

function CopyButton({ logs }: { logs: LogEntry[] }) {
  const [copied, setCopied] = React.useState(false)
  const timer = React.useRef<ReturnType<typeof setTimeout>>(undefined)
  React.useEffect(() => () => clearTimeout(timer.current), [])

  const copy = async () => {
    if (!(await copyText(formatLogLines(logs.map((entry) => logLine(entry)))))) return
    clearTimeout(timer.current)
    setCopied(true)
    timer.current = setTimeout(() => setCopied(false), logViewerCopiedDuration)
  }
  return (
    <>
      <button
        type="button"
        className={logViewerCopyButtonClass}
        aria-label={logViewerLabels.copy}
        title={logViewerLabels.copy}
        data-copied={copied || undefined}
        disabled={logs.length === 0}
        onClick={copy}
      >
        <svg
          viewBox="0 0 24 24"
          fill="none"
          stroke="currentColor"
          strokeWidth="2"
          strokeLinecap="round"
          strokeLinejoin="round"
          aria-hidden="true"
          className={logViewerCopyIconClass}
        >
          <path d={logViewerCopyIconPaths[copied ? 'copied' : 'copy']} />
        </svg>
      </button>
      <span role="status" className="sr-only">
        {copied && logViewerLabels.copied}
      </span>
    </>
  )
}
