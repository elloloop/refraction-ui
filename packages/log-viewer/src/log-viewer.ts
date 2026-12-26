export {
  /** How long, in milliseconds, the copy button says that it did its work. */
  codeBlockCopiedDuration as logViewerCopiedDuration,
  /** The icons of the copy button, drawn as lines in a box of 24. */
  codeBlockCopyIconPaths as logViewerCopyIconPaths,
} from '@refraction-ui/code-block'

/** How grave an entry is. */
export type LogViewerLevel = 'debug' | 'info' | 'warning' | 'error'

/** One entry of a log. */
export interface LogEntry {
  /** Tells entries apart. Give each one if entries are ever taken away at the start. */
  id?: string
  level: LogViewerLevel
  message: string
  /** When it was written: a `Date`, its milliseconds, or an ISO date. */
  timestamp: Date | number | string
  /** What else is known about it. It stands below the message. */
  data?: Record<string, unknown>
}

/** An entry in the words that are shown and copied. */
export interface LogLine {
  time: string
  level: string
  message: string
  data?: string
}

/** Every level, the least grave first. The filters stand in this order. */
export const logViewerLevels: readonly LogViewerLevel[] = ['debug', 'info', 'warning', 'error']

/** What the filters say. */
export const logViewerFilterLabels: Record<LogViewerLevel, string> = {
  debug: 'Debug',
  info: 'Info',
  warning: 'Warn',
  error: 'Error',
}

/** What else the viewer says. */
export const logViewerLabels = {
  log: 'Log',
  copy: 'Copy logs',
  copied: 'Logs copied to clipboard',
  empty: 'No logs to display',
}

const two = (part: number) => String(part).padStart(2, '0')

/**
 * The time of day of an entry, as `[09:05:00]`: the reader's own, or that of
 * Greenwich with `utc`, for a server that does not know where the reader is.
 */
export function formatLogTime(timestamp: LogEntry['timestamp'], utc = false): string {
  const time = new Date(timestamp)
  if (Number.isNaN(time.getTime())) return '[--:--:--]'
  const parts = utc
    ? [time.getUTCHours(), time.getUTCMinutes(), time.getUTCSeconds()]
    : [time.getHours(), time.getMinutes(), time.getSeconds()]
  return `[${parts.map(two).join(':')}]`
}

/** For the `datetime` of a `<time>`. A time that is none has none. */
export function logDateTime(timestamp: LogEntry['timestamp']): string | undefined {
  const time = new Date(timestamp)
  return Number.isNaN(time.getTime()) ? undefined : time.toISOString()
}

/** Data on one line, as `{user: 12, tags: [a, b]}`. */
export function formatLogData(data: Record<string, unknown>): string {
  const write = (value: unknown, around: object[]): string => {
    if (typeof value !== 'object' || value === null) return String(value)
    if (around.includes(value)) return '…'
    const inside = [...around, value]
    if (Array.isArray(value)) return `[${value.map((item) => write(item, inside)).join(', ')}]`
    if (value instanceof Date) return logDateTime(value) ?? 'Invalid Date'
    const prototype = Object.getPrototypeOf(value)
    // An error, an address and the like say best themselves what they are.
    if (prototype !== Object.prototype && prototype !== null) return String(value)
    return `{${Object.entries(value).map(([name, item]) => `${name}: ${write(item, inside)}`).join(', ')}}`
  }
  return write(data, [])
}

/** The words of an entry. */
export function logLine({ level, message, timestamp, data }: LogEntry, utc = false): LogLine {
  return {
    time: formatLogTime(timestamp, utc),
    level: level.toUpperCase(),
    message,
    ...(data && { data: formatLogData(data) }),
  }
}

/** Entries as the copy button writes them, each on a line of its own and its data below. */
export function formatLogLines(lines: LogLine[]): string {
  return lines
    .map(({ time, level, message, data }) => `${time} [${level}] ${message}\n${data === undefined ? '' : `  Data: ${data}\n`}`)
    .join('')
}
