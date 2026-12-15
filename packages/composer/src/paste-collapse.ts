/**
 * Collapsed pastes: a long paste becomes one atomic token that stands for the
 * whole text. These are the pure rules — when a paste collapses, what its
 * token says, and how a value with such tokens expands back to what was meant.
 */

import type {
  ComposerPasteCollapse,
  ComposerToken,
  PastedTextInfo,
  PlacedToken,
} from './types.js'

/** A paste of at least this many lines collapses unless the config says otherwise. */
export const DEFAULT_COLLAPSE_MIN_LINES = 10
/** A paste of at least this many characters collapses unless the config says otherwise. */
export const DEFAULT_COLLAPSE_MIN_CHARS = 1000
/** The trigger id a collapsed paste's token carries. */
export const PASTE_TOKEN_TRIGGER_ID = 'paste'

export interface ResolvedPasteCollapse {
  minLines: number
  minChars: number
  label: (paste: PastedTextInfo) => string
}

/** The default label, as coding agents show a long paste. */
export function defaultPasteLabel({ index, lines }: PastedTextInfo): string {
  return `[Pasted text #${index} +${lines} lines]`
}

/** The collapse rules a config asks for; null when pastes stay as they are. */
export function resolvePasteCollapse(
  config: boolean | ComposerPasteCollapse | undefined,
): ResolvedPasteCollapse | null {
  if (config === undefined || config === false) return null
  const options = config === true ? {} : config
  return {
    minLines: options.minLines ?? DEFAULT_COLLAPSE_MIN_LINES,
    minChars: options.minChars ?? DEFAULT_COLLAPSE_MIN_CHARS,
    label: options.label ?? defaultPasteLabel,
  }
}

/** Lines in a text, counting a final line without a newline; "\r\n" counts once. */
export function countLines(text: string): number {
  return text.replace(/\r\n/g, '\n').split('\n').length
}

/** Whether a paste of `text` collapses under `rules`. */
export function shouldCollapsePaste(text: string, rules: ResolvedPasteCollapse | null): boolean {
  if (rules === null || text.trim() === '') return false
  return countLines(text) >= rules.minLines || text.length >= rules.minChars
}

/** The token a collapsed paste becomes; `index` is its place among the message's collapsed pastes. */
export function pasteToken(
  text: string,
  index: number,
  id: string,
  rules: ResolvedPasteCollapse,
): ComposerToken {
  const display = rules.label({ index, lines: countLines(text), chars: text.length })
  return {
    triggerId: PASTE_TOKEN_TRIGGER_ID,
    symbol: '',
    id,
    label: display,
    display,
    expandsTo: text,
  }
}

/** One token's place in an expanded text. */
export interface ExpandedToken extends PlacedToken {
  /** The token's text in the expanded value: its expansion, else its display. */
  text: string
}

/**
 * The value with every token that stands for other text expanded, and each
 * token's range in the result (`text.substring(start, end) === token.text`).
 */
export function expandTokens(
  value: string,
  tokens: readonly PlacedToken[],
): { text: string; tokens: ExpandedToken[] } {
  const ordered = [...tokens].sort((a, b) => a.start - b.start)
  let text = ''
  let cursor = 0
  const expanded: ExpandedToken[] = []
  for (const token of ordered) {
    text += value.slice(cursor, token.start)
    const tokenText = token.expandsTo ?? token.display
    expanded.push({ ...token, start: text.length, end: text.length + tokenText.length, text: tokenText })
    text += tokenText
    cursor = token.end
  }
  text += value.slice(cursor)
  return { text, tokens: expanded }
}

/** The text a range of the value stands for: tokens inside it expanded, the rest as it is. */
export function expandRange(
  value: string,
  tokens: readonly PlacedToken[],
  start: number,
  end: number,
): string {
  const inside = tokens
    .filter((token) => token.start >= start && token.end <= end)
    .map((token) => ({ ...token, start: token.start - start, end: token.end - start }))
  return expandTokens(value.slice(start, end), inside).text
}
