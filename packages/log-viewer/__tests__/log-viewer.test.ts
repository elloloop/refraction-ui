import { describe, expect, it } from 'vitest'
import * as styles from '../src/log-viewer.styles.js'
import { formatLogData, formatLogLines, formatLogTime, logDateTime, logLine, logViewerLevels, type LogEntry } from '../src/log-viewer.js'

const at = (hour: number, minute: number, second: number) => new Date(2026, 0, 5, hour, minute, second)

describe('formatLogTime', () => {
  it('is the time of day where the reader is, with two digits each', () => {
    expect(formatLogTime(at(9, 5, 0))).toBe('[09:05:00]')
    expect(formatLogTime(at(9, 5, 0).getTime())).toBe('[09:05:00]')
    expect(formatLogTime(at(9, 5, 0).toISOString())).toBe('[09:05:00]')
  })

  it('is the time in Greenwich when asked for', () => {
    expect(formatLogTime('2026-01-05T23:59:01Z', true)).toBe('[23:59:01]')
  })

  it('takes what is no time', () => {
    expect(formatLogTime('soon')).toBe('[--:--:--]')
    expect(logDateTime('soon')).toBeUndefined()
    expect(logDateTime('2026-01-05T23:59:01Z')).toBe('2026-01-05T23:59:01.000Z')
  })
})

describe('formatLogData', () => {
  it('writes names and values on one line', () => {
    expect(formatLogData({ user: 'ada', tries: 3, tags: ['a', 'b'], at: { city: null } })).toBe('{user: ada, tries: 3, tags: [a, b], at: {city: null}}')
  })

  it('takes errors, dates and data that holds itself', () => {
    const data: Record<string, unknown> = { error: new TypeError('no network'), since: new Date(0) }
    data.self = data
    expect(formatLogData(data)).toBe('{error: TypeError: no network, since: 1970-01-01T00:00:00.000Z, self: …}')
  })
})

describe('formatLogLines', () => {
  it('puts each entry on a line of its own, and its data below', () => {
    const entries: LogEntry[] = [
      { level: 'info', message: 'Started', timestamp: at(10, 0, 0) },
      { level: 'warning', message: 'Slow', timestamp: at(10, 5, 0), data: { ms: 1204 } },
    ]
    expect(formatLogLines(entries.map((entry) => logLine(entry)))).toBe('[10:00:00] [INFO] Started\n[10:05:00] [WARNING] Slow\n  Data: {ms: 1204}\n')
  })
})

describe('logViewerTokens', () => {
  const classes = Object.values(styles)
    .flatMap((value) => {
      if (typeof value === 'string') return value
      if (value === styles.logViewerLevelVariants) return logViewerLevels.map((level) => styles.logViewerLevelVariants({ level }))
      return typeof value === 'function' ? styles.logViewerVariants() : []
    })
    .join(' ')

  it('reads every custom property it declares, with the fallback it declares', () => {
    for (const { variable, fallback } of Object.values(styles.logViewerTokens.tokens)) {
      expect(classes).toContain(`var(${variable},${fallback.replaceAll(' ', '_')})`)
    }
  })

  it('declares every custom property it reads', () => {
    const declared = Object.values(styles.logViewerTokens.tokens).map(({ variable }) => variable)
    expect([...new Set(classes.match(/--rfr-log-viewer-[\w-]+/g))].filter((name) => !declared.includes(name))).toEqual([])
  })
})
