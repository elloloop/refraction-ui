/**
 * Sent-message history: the pure rules behind ArrowUp/ArrowDown recall and
 * the reverse search. The composer owns the list and the walk through it.
 */

import type { ComposerHistoryEntry } from './types.js'

/** The most entries a composer keeps unless its config says otherwise. */
export const DEFAULT_MAX_HISTORY = 500

/** Whether the caret sits on the value's first line (ArrowUp leaves the field's text there). */
export function caretOnFirstLine(value: string, caret: number): boolean {
  return caret === 0 || value.lastIndexOf('\n', caret - 1) === -1
}

/** Whether the caret sits on the value's last line. */
export function caretOnLastLine(value: string, caret: number): boolean {
  return value.indexOf('\n', caret) === -1
}

function sameEntry(a: ComposerHistoryEntry, b: ComposerHistoryEntry): boolean {
  return a.text === b.text && (a.prefixMode ?? null) === (b.prefixMode ?? null)
}

/** Keeps at most `max` entries, dropping the oldest; a non-positive max keeps none. */
export function capHistory(
  entries: readonly ComposerHistoryEntry[],
  max: number,
): ComposerHistoryEntry[] {
  if (max <= 0) return []
  return entries.slice(Math.max(0, entries.length - max)).map((entry) => ({ ...entry }))
}

/**
 * Adds a sent message as the newest entry. A blank message adds nothing, and
 * neither does one equal to the newest entry (sending the same thing twice is
 * one step back, as in a shell).
 */
export function appendHistory(
  entries: readonly ComposerHistoryEntry[],
  entry: ComposerHistoryEntry,
  max: number,
): ComposerHistoryEntry[] {
  if (entry.text.trim() === '') return capHistory(entries, max)
  const newest = entries[entries.length - 1]
  if (newest !== undefined && sameEntry(newest, entry)) return capHistory(entries, max)
  return capHistory([...entries, entry], max)
}

/**
 * The entries whose text holds the query, ignoring case, newest first; each
 * text and mode once, at its newest place. An empty query matches every entry.
 */
export function searchHistory(
  entries: readonly ComposerHistoryEntry[],
  query: string,
): ComposerHistoryEntry[] {
  const needle = query.toLocaleLowerCase()
  const matches: ComposerHistoryEntry[] = []
  for (let i = entries.length - 1; i >= 0; i -= 1) {
    const entry = entries[i] as ComposerHistoryEntry
    if (!entry.text.toLocaleLowerCase().includes(needle)) continue
    if (matches.some((kept) => sameEntry(kept, entry))) continue
    matches.push({ ...entry })
  }
  return matches
}
