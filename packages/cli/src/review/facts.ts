import type { Box } from '../browser/tree.js'

/** Red, green and blue from 0 to 255, then how opaque it is from 0 to 1. */
export type Color = [red: number, green: number, blue: number, alpha: number]

/** An element as a person finds it again: what it is, what it says and where it is on the page. */
export interface Seen {
  element: string
  box: Box
}

export interface Heading extends Seen {
  level: number
  /** A dialog and the frame around the content have headings of their own. */
  place: 'content' | 'frame' | 'dialog'
}

export interface TextOnPage extends Seen {
  characters: number
  size: number
  weight: number
  /** Its colour, and what is painted behind it: nearest first, the last one opaque. Missing where only a picture would tell. */
  paint?: { color: Color; behind: Color[] }
  /** Set when a line is wider than what it is in. */
  overflow?: { by: number; of: string; cut: boolean }
}

export interface Paragraph extends Seen {
  /** How many characters its longest line has room for. */
  longestLine: number
}

export interface Destination {
  name: string
  href?: string
  /** Stands under a heading, or inside another destination. */
  grouped: boolean
}

export interface Navigation extends Seen {
  destinations: Destination[]
  /** Something in it has `aria-current`. */
  marksCurrent: boolean
  /** A column at the side or a bar at the bottom, which is how an app moves between its own areas. */
  ofApp: boolean
}

export interface Table extends Seen {
  rows: number
  columns: number
  headers: number
}

/** What was read from a page. Plain data, so what is made of it can be tested without a browser. */
export interface Facts {
  url: string
  page: Seen
  /** The page is told that it is used with a finger. */
  touch: boolean
  /** Drawn on a canvas, with no elements to measure. */
  drawn: boolean
  /** The page, or the part of it that scrolls, when it also scrolls sideways. */
  sideways: (Seen & { width: number; content: number; widest?: Seen })[]
  mains: Seen[]
  headings: Heading[]
  /** Buttons filled with the main colour, and the part of the page each is in. */
  mainActions: (Seen & { region: number; regionName: string })[]
  navigations: Navigation[]
  /** Every card, and which one of them it is inside, or -1. */
  cards: (Seen & { inside: number })[]
  texts: TextOnPage[]
  paragraphs: Paragraph[]
  /** Fields and buttons that stand beside each other, one list for each row. */
  rows: Seen[][]
  /** What can be pressed, with the area that answers. */
  targets: (Seen & { area: Box; inSentence: boolean })[]
  nameless: Seen[]
  dialogs: Seen[]
  /** Layers that dim the page behind a dialog. */
  dimmed: number
  tables: Table[]
}
