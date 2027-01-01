/**
 * `createComposer(config)` — the headless composer core.
 *
 * Owns the flat value + selection, committed tokens, staged attachments,
 * trigger/suggestion lifecycle, drafts, and the optimistic submit. Pure of
 * DOM/browser globals: `now`/`generateId` are injected (defaults live only at
 * this boundary, matching the other cores in the repo), so the same instance
 * is hydration-deterministic and portable to any framework adapter.
 */

import { generateId as sharedGenerateId } from '@refraction-ui/shared'
import { clampGraphemes, graphemeLength } from './graphemes.js'
import { canSend as computeCanSend, computeCounter, shouldSubmitOnEnter, payloadFor } from './rules.js'
import {
  detectActiveTrigger,
  resolveTriggerConfig,
  type DismissedOccurrence,
  type ResolvedTrigger,
  type TriggerMatch,
} from './trigger-engine.js'
import { createSuggestionController, CLOSED_SUGGESTION_STATE } from './suggestion.js'
import {
  applyValueEdit,
  commitTokenAt,
  detectTypedEmoji,
  expandRangeOverTokens,
  snapSelectionToTokens,
} from './tokens.js'
import {
  DEFAULT_MAX_HISTORY,
  appendHistory,
  capHistory,
  caretOnFirstLine,
  caretOnLastLine,
  searchHistory,
} from './history.js'
import {
  expandRange,
  expandTokens,
  pasteToken,
  resolvePasteCollapse,
  shouldCollapsePaste,
  PASTE_TOKEN_TRIGGER_ID,
  type ResolvedPasteCollapse,
} from './paste-collapse.js'
import type {
  ActiveTriggerState,
  ComposerAPI,
  ComposerAttachment,
  ComposerConfig,
  ComposerDraft,
  ComposerHistoryEntry,
  ComposerOutput,
  ComposerSelection,
  ComposerState,
  ComposerSubmission,
  ComposerToken,
  EnterResult,
  HistorySearchState,
  PlacedToken,
  ResolvedToken,
} from './types.js'

export const DEFAULT_DRAFT_DEBOUNCE_MS = 400
export const DEFAULT_TYPING_SIGNAL_INTERVAL_MS = 3000
export const DEFAULT_MIN_LINES = 1
export const DEFAULT_MAX_LINES = 6

interface ClipShadow {
  text: string
  /** Tokens rebased to the start of the cut range. */
  tokens: PlacedToken[]
}

interface EditModeSnapshot {
  value: string
  tokens: PlacedToken[]
  selection: ComposerSelection
  attachments: ComposerAttachment[]
  prefixMode: string | null
}

/** The draft kept while ArrowUp/ArrowDown walk the sent messages. */
interface HistoryStash {
  value: string
  tokens: PlacedToken[]
  prefixMode: string | null
}

/** The reverse search, closed. */
export const CLOSED_HISTORY_SEARCH: HistorySearchState = {
  isOpen: false,
  query: '',
  matches: [],
  activeIndex: 0,
}

function validateDraft(raw: unknown): ComposerDraft | null {
  if (typeof raw !== 'object' || raw === null) return null
  const draft = raw as Partial<ComposerDraft>
  if (typeof draft.value !== 'string') return null
  if (!Array.isArray(draft.tokens)) return null
  if (!Array.isArray(draft.attachmentIds)) return null
  for (const token of draft.tokens) {
    if (
      typeof token !== 'object' ||
      token === null ||
      typeof token.start !== 'number' ||
      typeof token.end !== 'number' ||
      typeof token.display !== 'string' ||
      // The one invariant that matters: ranges must project the display.
      draft.value.substring(token.start, token.end) !== token.display
    ) {
      return null
    }
  }
  return {
    value: draft.value,
    tokens: draft.tokens as PlacedToken[],
    attachmentIds: draft.attachmentIds as string[],
    updatedAt: typeof draft.updatedAt === 'number' ? draft.updatedAt : 0,
    ...(typeof draft.prefixMode === 'string' ? { prefixMode: draft.prefixMode } : {}),
  }
}

export function createComposer(config: ComposerConfig = {}): ComposerAPI {
  // Injection boundary: defaults using ambient time/counters live ONLY here.
  const now = config.now ?? (() => Date.now())
  const generateId = config.generateId ?? sharedGenerateId
  const onEvent = config.onEvent ?? (() => undefined)
  const triggers: ResolvedTrigger[] = (config.triggers ?? []).map(resolveTriggerConfig)
  const draftDebounceMs = config.draftDebounceMs ?? DEFAULT_DRAFT_DEBOUNCE_MS
  const typingSignalIntervalMs = config.typingSignalIntervalMs ?? DEFAULT_TYPING_SIGNAL_INTERVAL_MS
  const emojiTrigger = triggers.find((t) => t.symbol === ':') ?? null
  const prefixModes = (config.prefixModes ?? []).filter((m) => m.symbol !== '')
  const maxHistory = config.maxHistory ?? DEFAULT_MAX_HISTORY
  const pasteCollapse = resolvePasteCollapse(config.collapsePastes)

  /** `id` when it names a configured prefix mode, else null. */
  function knownPrefixMode(id: unknown): string | null {
    return typeof id === 'string' && prefixModes.some((m) => m.id === id) ? id : null
  }

  // --- mutable internal state -------------------------------------------------
  let value = config.initialValue ?? ''
  let tokens: PlacedToken[] = [...(config.initialTokens ?? [])]
  let selection: ComposerSelection = { start: value.length, end: value.length }
  let isComposing = false
  let isBusy = false
  let disabled = false
  let readOnly = false
  let error: string | null = null
  let attachments: ComposerAttachment[] = []
  let mode: 'compose' | 'edit' = 'compose'
  let editingMessageId: string | undefined
  let preEditSnapshot: EditModeSnapshot | null = null
  let activeMatch: TriggerMatch | null = null
  let dismissed: DismissedOccurrence[] = []
  let clipShadow: ClipShadow | null = null
  let lastTypingAt = Number.NEGATIVE_INFINITY
  let draftTimer: ReturnType<typeof setTimeout> | null = null
  let destroyed = false
  let prefixMode: string | null = null
  let history: ComposerHistoryEntry[] = capHistory(config.history ?? [], maxHistory)
  /** The entry shown while walking the history, and the draft it put aside; null when not walking. */
  let historyWalk: { index: number; stash: HistoryStash } | null = null
  let historySearch: HistorySearchState = CLOSED_HISTORY_SEARCH
  /** The committed candidate's argument hint and the offset it shows at. */
  let hintText: string | null = null
  let hintAt = 0
  /** Collapsed pastes in this message so far, for their labels' numbers. */
  let pasteCount = 0

  const listeners = new Set<(state: ComposerState) => void>()

  // Draft restore on create (fail closed: a corrupt draft yields a clean state).
  if (config.draftStore && config.draftKey) {
    try {
      const draft = validateDraft(config.draftStore.read(config.draftKey))
      if (draft) {
        value = draft.value
        tokens = draft.tokens
        selection = { start: value.length, end: value.length }
        prefixMode = knownPrefixMode(draft.prefixMode)
        pasteCount = tokens.filter((t) => t.triggerId === PASTE_TOKEN_TRIGGER_ID).length
      }
    } catch {
      // fail closed — start empty
    }
  }

  const suggestions = createSuggestionController({ emit: () => emit() })

  // --- state assembly ----------------------------------------------------------

  function toActiveTriggerState(match: TriggerMatch | null): ActiveTriggerState | null {
    if (!match) return null
    return {
      triggerId: match.trigger.id,
      symbol: match.trigger.symbol,
      symbolStart: match.symbolStart,
      caret: match.caret,
      query: match.query,
    }
  }

  /** The argument hint while the caret rests after its committed token with nothing typed after. */
  function visibleHint(): string | null {
    if (hintText === null || selection.start !== selection.end || selection.start < hintAt) return null
    if (!tokens.some((t) => t.end === hintAt)) return null
    return value.slice(hintAt).trim() === '' ? hintText : null
  }

  function buildState(): ComposerState {
    const counter = computeCounter(value, config.maxLength)
    const overBudget = counter.remaining !== null && counter.remaining < 0
    return {
      value,
      selection,
      isComposing,
      isBusy,
      disabled,
      readOnly,
      isEmpty: payloadFor(value).length === 0 && attachments.length === 0,
      canSend:
        computeCanSend({ text: value, attachments, disabled, readOnly, busy: isBusy }) &&
        !overBudget,
      error,
      attachments: [...attachments],
      tokens: [...tokens],
      activeTrigger: toActiveTriggerState(activeMatch),
      suggestion: destroyed ? CLOSED_SUGGESTION_STATE : suggestions.state,
      counter,
      mode,
      editingMessageId,
      prefixMode,
      hint: visibleHint(),
      browsingHistory: historyWalk !== null,
      historySearch: { ...historySearch, matches: historySearch.matches.map((m) => ({ ...m })) },
    }
  }

  function emit(): void {
    if (destroyed) return
    const snapshot = buildState()
    for (const listener of listeners) listener(snapshot)
  }

  // --- cross-cutting helpers ----------------------------------------------------

  function shiftDismissedForEdit(editStart: number, editOldEnd: number, delta: number): void {
    dismissed = dismissed
      .map((d) => (d.symbolStart >= editOldEnd ? { ...d, symbolStart: d.symbolStart + delta } : d))
      // An occurrence only stays dismissed while its symbol still sits at that
      // offset — deleting and retyping the symbol re-arms (C9).
      .filter((d) => {
        if (d.symbolStart >= editStart && d.symbolStart < editOldEnd) return false
        const trigger = triggers.find((t) => t.id === d.triggerId)
        return trigger !== undefined && value.startsWith(trigger.symbol, d.symbolStart)
      })
  }

  /** The triggers that arm now: all of them outside a prefix mode, the listed ones inside it. */
  function armedTriggers(): ResolvedTrigger[] {
    const current = prefixMode
    return current === null ? triggers : triggers.filter((t) => t.prefixModes.includes(current))
  }

  function recomputeTriggers(): void {
    const collapsed = selection.start === selection.end
    activeMatch =
      collapsed && !isComposing && !disabled && !readOnly
        ? detectActiveTrigger({
            text: value,
            caret: selection.start,
            triggers: armedTriggers(),
            isComposing,
            dismissed,
            tokenRanges: tokens,
          })
        : null
    suggestions.sync(activeMatch)
  }

  function fireTypingSignal(): void {
    // Leading edge + max one per interval; trailing edge deliberately dropped.
    const at = now()
    if (at - lastTypingAt >= typingSignalIntervalMs) {
      lastTypingAt = at
      onEvent({ type: 'typing' })
    }
  }

  function scheduleDraftWrite(): void {
    if (!config.draftStore || !config.draftKey) return
    if (draftTimer !== null) clearTimeout(draftTimer)
    draftTimer = setTimeout(() => {
      draftTimer = null
      // Never persist mid-IME text (F7); the post-composition mutation reschedules.
      if (isComposing || destroyed) return
      config.draftStore?.write(config.draftKey as string, {
        value,
        tokens: [...tokens],
        attachmentIds: attachments.map((a) => a.id),
        updatedAt: now(),
        ...(prefixMode !== null ? { prefixMode } : {}),
      })
    }, draftDebounceMs)
  }

  function cancelDraftWrite(): void {
    if (draftTimer !== null) {
      clearTimeout(draftTimer)
      draftTimer = null
    }
  }

  function clearPersistedDraft(): void {
    cancelDraftWrite()
    if (config.draftStore && config.draftKey) config.draftStore.clear(config.draftKey)
  }

  function maybeCommitTypedEmoji(): void {
    if (!emojiTrigger || selection.start !== selection.end) return
    const caretBefore = selection.start
    const hit = detectTypedEmoji(value, caretBefore)
    if (!hit) return
    // Never re-tokenize inside an existing token's range.
    if (tokens.some((t) => t.start < caretBefore && hit.start < t.end)) return
    const token: ComposerToken = {
      triggerId: emojiTrigger.id,
      symbol: emojiTrigger.symbol,
      id: hit.shortcode,
      label: hit.shortcode.slice(1, -1),
      display: hit.unicode,
    }
    const committed = commitTokenAt({
      value,
      tokens,
      start: hit.start,
      end: caretBefore,
      token,
    })
    const delta = committed.value.length - value.length
    value = committed.value
    tokens = committed.tokens
    selection = committed.selection
    shiftDismissedForEdit(hit.start, caretBefore, delta)
  }

  interface MutateOptions {
    programmatic?: boolean
    /** Emit 'paste-trimmed' (vs silent clamp) when the budget trims the insert. */
    trimEventOnClamp?: boolean
  }

  /**
   * The one write path for text: diff → token atomicity → clamp → snap →
   * emoji commit → trigger detection → typing signal → draft write → emit.
   * Returns the applied edit start (for clip-shadow restores) or null.
   */
  function mutateValue(
    newText: string,
    newSelection: ComposerSelection,
    opts: MutateOptions = {},
  ): { applied: boolean; editStart: number } {
    const previousSelection = selection

    if (isComposing) {
      // IME owns mid-composition text: track it verbatim (token ranges still
      // shift via the diff) but suspend clamping, triggers, drafts, signals.
      const result = applyValueEdit({ oldValue: value, newValue: newText, tokens, newSelection })
      value = result.value
      tokens = result.tokens
      selection = result.selection
      emit()
      return { applied: true, editStart: result.edit?.start ?? newSelection.start }
    }

    let nextText = newText
    let nextSelection = newSelection
    if (!opts.programmatic) {
      // A person's edit ends any walk through the history: what they typed is the draft now.
      historyWalk = null
      if (prefixMode === null && value === '' && tokens.length === 0) {
        // A mode's symbol typed (or pasted) first into an empty field enters the mode and is not kept.
        const entered = prefixModes.find((m) => nextText.startsWith(m.symbol))
        if (entered !== undefined) {
          prefixMode = entered.id
          const shift = entered.symbol.length
          nextText = nextText.slice(shift)
          nextSelection = {
            start: Math.max(0, nextSelection.start - shift),
            end: Math.max(0, nextSelection.end - shift),
          }
        }
      }
    }

    const result = applyValueEdit({
      oldValue: value,
      newValue: nextText,
      tokens,
      newSelection: nextSelection,
      maxLength: config.maxLength,
    })

    if (result.rejected) {
      onEvent({ type: 'edit-rejected', reason: 'inside-token' })
      selection = result.selection
      recomputeTriggers()
      emit()
      return { applied: false, editStart: 0 }
    }

    if (result.trimmed && opts.trimEventOnClamp !== false) {
      onEvent({ type: 'paste-trimmed' })
    }

    const editStart = result.edit?.start ?? nextSelection.start
    value = result.value
    tokens = result.tokens
    selection = snapSelectionToTokens(tokens, result.selection, previousSelection)

    if (result.edit) {
      shiftDismissedForEdit(
        result.edit.start,
        result.edit.oldEnd,
        result.edit.newEnd - result.edit.oldEnd,
      )
    }

    maybeCommitTypedEmoji()
    recomputeTriggers()
    if (!opts.programmatic) fireTypingSignal()
    scheduleDraftWrite()
    emit()
    return { applied: true, editStart }
  }

  /** The value with collapsed pastes expanded, and its tokens' ranges in it. */
  function expandedOutput(): ComposerOutput {
    const expanded = expandTokens(value, tokens)
    return {
      plainText: expanded.text,
      tokens: expanded.tokens.map((t) => ({
        type: t.triggerId,
        id: t.id,
        display: t.text,
        start: t.start,
        end: t.end,
      })),
    }
  }

  function buildSubmissionTokens(): { plainText: string; tokens: ResolvedToken[] } {
    const output = expandedOutput()
    const plainText = payloadFor(output.plainText)
    const leading = output.plainText.length - output.plainText.trimStart().length
    return {
      plainText,
      tokens: output.tokens.map((t) => ({ ...t, start: t.start - leading, end: t.end - leading })),
    }
  }

  /** Ends any walk through the history and closes the reverse search. */
  function leaveHistory(): void {
    historyWalk = null
    historySearch = CLOSED_HISTORY_SEARCH
  }

  /** Shows a sent message in the field, caret at its end, menus closed. */
  function showHistoryEntry(entry: ComposerHistoryEntry): void {
    value = entry.text
    tokens = []
    prefixMode = knownPrefixMode(entry.prefixMode)
    selection = { start: value.length, end: value.length }
    activeMatch = null
    dismissed = []
    clipShadow = null
    hintText = null
    pasteCount = 0
    suggestions.sync(null)
    scheduleDraftWrite()
  }

  /** Whether ArrowUp/ArrowDown may walk the history now. */
  function canWalkHistory(): boolean {
    return (
      !destroyed &&
      !disabled &&
      !readOnly &&
      !isComposing &&
      !suggestions.state.isOpen &&
      !historySearch.isOpen &&
      selection.start === selection.end
    )
  }

  /** A long paste, collapsed into one token at the selection. */
  function insertCollapsedPaste(text: string, rules: ResolvedPasteCollapse): void {
    const range = expandRangeOverTokens(tokens, selection)
    const token = pasteToken(text, pasteCount + 1, generateId('rfr-paste'), rules)
    if (config.maxLength !== undefined) {
      const replacedSpan = value.slice(range.start, range.end)
      const nextLength =
        graphemeLength(value) - graphemeLength(replacedSpan) + graphemeLength(token.display)
      // Whole or not at all, as a committed suggestion.
      if (nextLength > config.maxLength) {
        onEvent({ type: 'insert-rejected', reason: 'max-length' })
        emit()
        return
      }
    }
    pasteCount += 1
    historyWalk = null
    const kept = tokens.filter((t) => t.end <= range.start || t.start >= range.end)
    const committed = commitTokenAt({ value, tokens: kept, start: range.start, end: range.end, token })
    const delta = committed.value.length - value.length
    value = committed.value
    tokens = committed.tokens
    selection = committed.selection
    clipShadow = null
    shiftDismissedForEdit(range.start, range.end, delta)
    recomputeTriggers()
    fireTypingSignal()
    scheduleDraftWrite()
    emit()
  }

  function commitSuggestion(index?: number): boolean {
    const match = activeMatch
    const menu = suggestions.state
    if (!match || !menu.isOpen) return false
    const item = menu.items[index ?? menu.activeIndex]
    if (!item) return false

    const display = match.trigger.toDisplay(item)
    if (config.maxLength !== undefined) {
      const replacedSpan = value.slice(match.symbolStart, match.caret)
      const nextLength =
        graphemeLength(value) - graphemeLength(replacedSpan) + graphemeLength(display)
      // A token commits whole or not at all — never a clamped half-token (E16).
      if (nextLength > config.maxLength) {
        onEvent({ type: 'insert-rejected', reason: 'max-length' })
        emit()
        return false
      }
    }

    const token: ComposerToken = {
      triggerId: match.trigger.id,
      symbol: match.trigger.symbol,
      id: item.id,
      label: item.display,
      display,
      metadata: item.metadata,
    }
    const committed = commitTokenAt({
      value,
      tokens,
      start: match.symbolStart,
      end: match.caret,
      token,
    })
    const delta = committed.value.length - value.length
    value = committed.value
    tokens = committed.tokens
    selection = committed.selection
    hintText = item.hint !== undefined && item.hint.trim() !== '' ? item.hint : null
    hintAt = selection.start
    shiftDismissedForEdit(match.symbolStart, match.caret, delta)
    suggestions.cancelDeferredDismiss()
    activeMatch = null
    suggestions.sync(null)
    scheduleDraftWrite()
    emit()
    return true
  }

  function performSubmit(): ComposerSubmission | null {
    const counter = computeCounter(value, config.maxLength)
    const overBudget = counter.remaining !== null && counter.remaining < 0
    if (!computeCanSend({ text: value, attachments, disabled, readOnly, busy: isBusy }) || overBudget) {
      return null
    }

    const { plainText, tokens: submissionTokens } = buildSubmissionTokens()
    if (config.validator) {
      const verdict = config.validator(plainText, submissionTokens)
      if (!verdict.isValid) {
        // Draft-preserving: surface the reason, leave the value untouched.
        error = verdict.reason ?? 'Message failed validation'
        emit()
        return null
      }
    }

    const submission: ComposerSubmission = {
      plainText,
      tokens: submissionTokens,
      attachments: [...attachments],
      replyToMessageId: config.replyToMessageId,
      ...(mode === 'edit' ? { editingMessageId } : {}),
      ...(prefixMode !== null ? { prefixMode } : {}),
    }
    history = appendHistory(
      history,
      { text: plainText, ...(prefixMode !== null ? { prefixMode } : {}) },
      maxHistory,
    )
    leaveHistory()
    prefixMode = null
    hintText = null
    pasteCount = 0

    // Optimistic: snapshot then clear synchronously; transport is host-owned.
    value = ''
    tokens = []
    attachments = []
    selection = { start: 0, end: 0 }
    error = null
    activeMatch = null
    dismissed = []
    clipShadow = null
    mode = 'compose'
    editingMessageId = undefined
    preEditSnapshot = null
    suggestions.close()
    clearPersistedDraft()
    emit()
    return submission
  }

  // --- public API ----------------------------------------------------------------

  const api: ComposerAPI = {
    getState(): ComposerState {
      return buildState()
    },

    subscribe(listener: (state: ComposerState) => void): () => void {
      listeners.add(listener)
      return () => listeners.delete(listener)
    },

    setValue(text, sel, opts): void {
      if (destroyed || disabled) return
      if (readOnly) {
        // Value is immutable via the user path; selection moves are allowed.
        if (text === value && sel) api.setSelection(sel)
        return
      }
      const nextSelection = sel ?? { start: text.length, end: text.length }
      mutateValue(text, nextSelection, { programmatic: opts?.programmatic })
    },

    setSelection(sel): void {
      if (destroyed || disabled) return
      const previous = selection
      selection = snapSelectionToTokens(tokens, {
        start: Math.max(0, Math.min(sel.start, value.length)),
        end: Math.max(0, Math.min(sel.end, value.length)),
      }, previous)
      // Any caret move re-evaluates the trigger (closes when leaving its range).
      recomputeTriggers()
      emit()
    },

    insertTextAtCursor(text): void {
      if (destroyed) return
      if (disabled) {
        onEvent({ type: 'insert-rejected', reason: 'disabled' })
        return
      }
      if (readOnly) {
        onEvent({ type: 'insert-rejected', reason: 'read-only' })
        return
      }
      if (isComposing) {
        // Splicing into an active composition corrupts the candidate — no-op.
        onEvent({ type: 'insert-rejected', reason: 'composing' })
        return
      }
      if (config.maxLength !== undefined) {
        const range = expandRangeOverTokens(tokens, selection)
        const base =
          graphemeLength(value.slice(0, range.start)) + graphemeLength(value.slice(range.end))
        // All-or-nothing: a programmatic insert is rejected, never truncated.
        if (base + graphemeLength(text) > config.maxLength) {
          onEvent({ type: 'insert-rejected', reason: 'max-length' })
          return
        }
      }
      const nextText = value.slice(0, selection.start) + text + value.slice(selection.end)
      const caret = selection.start + text.length
      mutateValue(nextText, { start: caret, end: caret })
    },

    setComposing(composing): void {
      if (destroyed || isComposing === composing) return
      isComposing = composing
      if (!composing) {
        // Re-run everything suspended during composition (R5/C12): clamp the
        // now-committed text, re-detect triggers, resume drafts.
        if (config.maxLength !== undefined && graphemeLength(value) > config.maxLength) {
          value = clampGraphemes(value, config.maxLength)
          tokens = tokens.filter((t) => t.end <= value.length)
          selection = {
            start: Math.min(selection.start, value.length),
            end: Math.min(selection.end, value.length),
          }
        }
        maybeCommitTypedEmoji()
        recomputeTriggers()
        scheduleDraftWrite()
      } else {
        activeMatch = null
        suggestions.sync(null)
      }
      emit()
    },

    applyEnter({ shiftPressed }): EnterResult {
      if (destroyed || disabled || readOnly) return 'noop'
      if (historySearch.isOpen) {
        // Enter takes the chosen match into the field; it never sends from the search.
        return api.acceptHistorySearch() ? 'committed-suggestion' : 'noop'
      }
      const menu = suggestions.state
      if (menu.isOpen && !isComposing) {
        // While the menu is open Enter always commits, never submits (D11).
        if (menu.items.length > 0) {
          return commitSuggestion() ? 'committed-suggestion' : 'noop'
        }
        return 'noop'
      }
      if (!shouldSubmitOnEnter({ shiftPressed, isComposing })) {
        // 'newline' asks the adapter to let the native key insert; while
        // composing the IME owns Enter entirely, so report 'noop'.
        return isComposing ? 'noop' : 'newline'
      }
      return performSubmit() ? 'submitted' : 'noop'
    },

    moveSuggestionNext(): void {
      suggestions.moveNext()
      emit()
    },

    moveSuggestionPrevious(): void {
      suggestions.movePrevious()
      emit()
    },

    setSuggestionActiveIndex(index): void {
      suggestions.setActiveIndex(index)
      emit()
    },

    applySuggestion(index): void {
      commitSuggestion(index)
    },

    dismissSuggestion(): void {
      if (activeMatch) {
        // Escape marks this occurrence dismissed — it will not re-arm until
        // the symbol is deleted and retyped (C9).
        dismissed.push({ triggerId: activeMatch.trigger.id, symbolStart: activeMatch.symbolStart })
        activeMatch = null
      }
      suggestions.close()
      emit()
    },

    dismissSuggestionDeferred(): void {
      suggestions.dismissDeferred(() => {
        // Blur-close: no dismissal marking — the next mutation may re-arm.
        activeMatch = null
        emit()
      })
    },

    retrySuggestions(): void {
      suggestions.retry()
      emit()
    },

    addAttachment(draft): string | null {
      if (destroyed) return null
      if (config.maxAttachments !== undefined && attachments.length >= config.maxAttachments) {
        onEvent({ type: 'attachment-rejected', reason: 'max-attachments', name: draft.name })
        return null
      }
      if (
        config.maxAttachmentSizeBytes !== undefined &&
        draft.sizeBytes !== undefined &&
        draft.sizeBytes > config.maxAttachmentSizeBytes
      ) {
        onEvent({ type: 'attachment-rejected', reason: 'max-size', name: draft.name })
        return null
      }
      if (config.acceptAttachment) {
        const verdict = config.acceptAttachment(draft)
        if (verdict !== true) {
          onEvent({
            type: 'attachment-rejected',
            reason: 'not-accepted',
            name: draft.name,
            ...(typeof verdict === 'string' ? { detail: verdict } : {}),
          })
          return null
        }
      }
      const id = draft.id ?? generateId('rfr-attachment')
      attachments = [...attachments, { ...draft, id, status: draft.status ?? 'pending' }]
      scheduleDraftWrite()
      emit()
      return id
    },

    updateAttachment(id, patch): void {
      if (destroyed) return
      attachments = attachments.map((a) => (a.id === id ? { ...a, ...patch, id } : a))
      emit()
    },

    removeAttachment(id): void {
      if (destroyed) return
      attachments = attachments.filter((a) => a.id !== id)
      scheduleDraftWrite()
      emit()
    },

    setBusy(busy): void {
      if (destroyed || isBusy === busy) return
      isBusy = busy
      emit()
    },

    setError(nextError): void {
      if (destroyed) return
      error = nextError
      emit()
    },

    setDisabled(nextDisabled): void {
      if (destroyed || disabled === nextDisabled) return
      disabled = nextDisabled
      if (disabled) {
        activeMatch = null
        suggestions.close()
      }
      emit()
    },

    setReadOnly(nextReadOnly): void {
      if (destroyed || readOnly === nextReadOnly) return
      readOnly = nextReadOnly
      if (readOnly) {
        activeMatch = null
        suggestions.close()
      }
      emit()
    },

    beginEdit({ value: editValue, tokens: editTokens, messageId }): void {
      if (destroyed || disabled) return
      // Going from one edit to another keeps the draft from before the first.
      if (mode !== 'edit') {
        preEditSnapshot = { value, tokens: [...tokens], selection, attachments: [...attachments], prefixMode }
      }
      leaveHistory()
      prefixMode = null
      hintText = null
      mode = 'edit'
      editingMessageId = messageId
      value = editValue
      tokens = [...(editTokens ?? [])]
      selection = { start: value.length, end: value.length }
      activeMatch = null
      dismissed = []
      suggestions.close()
      emit()
    },

    cancelEdit(): void {
      if (destroyed || mode !== 'edit') return
      const snapshot = preEditSnapshot
      mode = 'compose'
      editingMessageId = undefined
      preEditSnapshot = null
      if (snapshot) {
        value = snapshot.value
        tokens = snapshot.tokens
        selection = snapshot.selection
        attachments = snapshot.attachments
        prefixMode = snapshot.prefixMode
      }
      activeMatch = null
      suggestions.close()
      emit()
    },

    copySelection(): string {
      // Tokens copy as what they stand for: a display, or a collapsed paste's whole text.
      return expandRange(value, tokens, selection.start, selection.end)
    },

    cutSelection(): string {
      if (destroyed || disabled || readOnly) return ''
      if (selection.start === selection.end) return ''
      const range = expandRangeOverTokens(tokens, selection)
      const text = value.slice(range.start, range.end)
      const inside = tokens.filter((t) => t.start >= range.start && t.end <= range.end)
      // Clip shadow: same-instance paste can restore live tokens (E12). A cut
      // holding a collapsed paste puts the whole text on the clipboard instead,
      // and a paste of it collapses again by the paste rules.
      const stands = inside.some((t) => t.expandsTo !== undefined)
      clipShadow = stands
        ? null
        : {
            text,
            tokens: inside.map((t) => ({ ...t, start: t.start - range.start, end: t.end - range.start })),
          }
      const clipboard = stands ? expandRange(value, tokens, range.start, range.end) : text
      const nextText = value.slice(0, range.start) + value.slice(range.end)
      mutateValue(nextText, { start: range.start, end: range.start })
      return clipboard
    },

    pasteText(text): void {
      if (destroyed || disabled || readOnly) return
      const shadow = clipShadow // token-check: allow what the clipboard left behind, not a class
      const restoresCut = shadow !== null && text === shadow.text
      if (!restoresCut && !isComposing && pasteCollapse !== null && shouldCollapsePaste(text, pasteCollapse)) {
        insertCollapsedPaste(text, pasteCollapse)
        return
      }
      const range = expandRangeOverTokens(tokens, selection)
      const nextText = value.slice(0, range.start) + text + value.slice(range.end)
      const caret = range.start + text.length
      const before = value
      mutateValue(nextText, { start: caret, end: caret }, { trimEventOnClamp: true })
      // Restore cut tokens only for an exact, untrimmed same-instance paste;
      // pasted look-alike text is never auto-tokenized (E11).
      if (
        shadow && // token-check: allow the same
        text === shadow.text &&
        value === before.slice(0, range.start) + text + before.slice(range.end)
      ) {
        const restored = shadow.tokens.map((t) => ({
          ...t,
          start: t.start + range.start,
          end: t.end + range.start,
        }))
        tokens = [...tokens, ...restored].sort((a, b) => a.start - b.start)
        emit()
      }
    },

    setPrefixMode(id): void {
      if (destroyed || disabled || readOnly) return
      const next = id === null ? null : knownPrefixMode(id)
      if (id !== null && next === null) return
      if (next === prefixMode) return
      prefixMode = next
      recomputeTriggers()
      scheduleDraftWrite()
      emit()
    },

    exitPrefixMode(): boolean {
      if (destroyed || disabled || readOnly || prefixMode === null) return false
      if (value !== '' || selection.start !== 0 || selection.end !== 0) return false
      prefixMode = null
      recomputeTriggers()
      scheduleDraftWrite()
      emit()
      return true
    },

    setHistory(entries): void {
      if (destroyed) return
      history = capHistory(entries, maxHistory)
      const searching = historySearch.isOpen
      historyWalk = null
      historySearch = searching
        ? { ...historySearch, matches: searchHistory(history, historySearch.query), activeIndex: 0 }
        : CLOSED_HISTORY_SEARCH
      emit()
    },

    historyPrevious(): boolean {
      if (!canWalkHistory() || history.length === 0) return false
      if (!caretOnFirstLine(value, selection.start)) return false
      if (historyWalk === null) {
        historyWalk = { index: history.length - 1, stash: { value, tokens: [...tokens], prefixMode } }
      } else if (historyWalk.index === 0) {
        return false
      } else {
        historyWalk = { ...historyWalk, index: historyWalk.index - 1 }
      }
      showHistoryEntry(history[historyWalk.index] as ComposerHistoryEntry)
      emit()
      return true
    },

    historyNext(): boolean {
      const walk = historyWalk
      if (!canWalkHistory() || walk === null) return false
      if (!caretOnLastLine(value, selection.start)) return false
      if (walk.index < history.length - 1) {
        historyWalk = { ...walk, index: walk.index + 1 }
        showHistoryEntry(history[walk.index + 1] as ComposerHistoryEntry)
        emit()
        return true
      }
      // Past the newest message: the draft that was in the field comes back.
      historyWalk = null
      value = walk.stash.value
      tokens = [...walk.stash.tokens]
      prefixMode = walk.stash.prefixMode
      selection = { start: value.length, end: value.length }
      pasteCount = tokens.filter((t) => t.triggerId === PASTE_TOKEN_TRIGGER_ID).length
      hintText = null
      activeMatch = null
      suggestions.sync(null)
      scheduleDraftWrite()
      emit()
      return true
    },

    openHistorySearch(): boolean {
      if (destroyed || disabled || readOnly || isComposing) return false
      activeMatch = null
      suggestions.close()
      historyWalk = null
      historySearch = { isOpen: true, query: '', matches: searchHistory(history, ''), activeIndex: 0 }
      emit()
      return true
    },

    setHistorySearchQuery(query): void {
      if (destroyed || !historySearch.isOpen) return
      historySearch = { isOpen: true, query, matches: searchHistory(history, query), activeIndex: 0 }
      emit()
    },

    moveHistorySearchNext(): void {
      if (destroyed || !historySearch.isOpen || historySearch.matches.length === 0) return
      const count = historySearch.matches.length
      historySearch = { ...historySearch, activeIndex: (historySearch.activeIndex + 1) % count }
      emit()
    },

    moveHistorySearchPrevious(): void {
      if (destroyed || !historySearch.isOpen || historySearch.matches.length === 0) return
      const count = historySearch.matches.length
      historySearch = { ...historySearch, activeIndex: (historySearch.activeIndex - 1 + count) % count }
      emit()
    },

    acceptHistorySearch(): boolean {
      if (destroyed || !historySearch.isOpen) return false
      const chosen = historySearch.matches[historySearch.activeIndex]
      historySearch = CLOSED_HISTORY_SEARCH
      if (chosen === undefined) {
        emit()
        return false
      }
      showHistoryEntry(chosen)
      emit()
      return true
    },

    closeHistorySearch(): void {
      if (destroyed || !historySearch.isOpen) return
      historySearch = CLOSED_HISTORY_SEARCH
      emit()
    },

    submit(): ComposerSubmission | null {
      if (destroyed) return null
      return performSubmit()
    },

    reset(): void {
      if (destroyed) return
      cancelDraftWrite()
      suggestions.close()
      value = config.initialValue ?? ''
      tokens = [...(config.initialTokens ?? [])]
      selection = { start: value.length, end: value.length }
      isComposing = false
      isBusy = false
      error = null
      attachments = []
      mode = 'compose'
      editingMessageId = undefined
      preEditSnapshot = null
      activeMatch = null
      dismissed = []
      clipShadow = null
      lastTypingAt = Number.NEGATIVE_INFINITY
      prefixMode = null
      hintText = null
      pasteCount = 0
      leaveHistory()
      recomputeTriggers()
      emit()
    },

    serialize(): ComposerOutput {
      return expandedOutput()
    },

    destroy(): void {
      if (destroyed) return
      cancelDraftWrite()
      suggestions.destroy()
      listeners.clear()
      destroyed = true
    },
  }

  // Hydration determinism (§6.7): suggestion.isOpen starts false — the menu
  // only opens on the first user interaction, never at create time.
  return api
}
