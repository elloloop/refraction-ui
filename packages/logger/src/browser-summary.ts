/**
 * What a report says of the browser it happened in: the browser's family, its
 * major version, the system and whether it is a phone or tablet. Coarse on
 * purpose. It is enough to tell "only Safari 17 on iOS" from "everywhere", and
 * it is not the full user-agent string, which would say far more about the
 * device than a failure needs.
 */
export interface BrowserSummary {
  readonly name: string
  readonly version: string
  readonly os: string
  readonly mobile: boolean
}

/** The families told apart, the most specific first: Edge and Electron also say "Chrome". */
const BROWSERS: readonly (readonly [string, RegExp])[] = [
  ['Electron', /Electron\/(\d+)/],
  ['Edge', /Edg(?:e|A|iOS)?\/(\d+)/],
  ['Opera', /OPR\/(\d+)/],
  ['Samsung Internet', /SamsungBrowser\/(\d+)/],
  ['Firefox', /(?:Firefox|FxiOS)\/(\d+)/],
  ['Chrome', /(?:Chrome|CriOS)\/(\d+)/],
  // Safari names its version apart from its engine; the browsers above that
  // also say "Version/" are found first.
  ['Safari', /Version\/(\d+)/],
]

/** The systems told apart, the most specific first: iOS and Android also say other things. */
const SYSTEMS: readonly (readonly [string, RegExp])[] = [
  ['iOS', /iPhone|iPad|iPod/],
  ['Android', /Android/],
  ['ChromeOS', /CrOS/],
  ['Windows', /Windows/],
  ['macOS', /Macintosh|Mac OS X/],
  ['Linux', /Linux/],
]

const UNKNOWN = 'other'

/** The summary of the browser whose user-agent string is `userAgent`. */
export function browserSummary(userAgent: string): BrowserSummary {
  let name = UNKNOWN
  let version = ''
  for (const [family, pattern] of BROWSERS) {
    const match = pattern.exec(userAgent)
    if (match !== null) {
      name = family
      version = match[1] ?? ''
      break
    }
  }
  const os = SYSTEMS.find(([, pattern]) => pattern.test(userAgent))?.[0] ?? UNKNOWN
  return { name, version, os, mobile: /Mobi|iPhone|iPad|Android/.test(userAgent) }
}
