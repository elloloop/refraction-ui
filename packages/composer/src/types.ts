/**
 * Public types for the headless chat composer core.
 *
 * The composer models a single growing message buffer (flat string + selection)
 * with inline triggers (@mention, /command, :emoji:, #tag, custom), committed
 * atomic tokens, staged attachments, and one optimistic submit. Framework
 * adapters (React/Astro/Flutter) wrap this contract without re-implementing
 * any behavior.
 */

import type { MessageAttachment } from '@refraction-ui/conversation'

// ---------------------------------------------------------------------------
// Triggers & suggestions
// ---------------------------------------------------------------------------

/** Where a trigger symbol is allowed to arm. */
export type ComposerTriggerScope = 'anywhere' | 'startOfLine' | 'startOfMessage'

/** A candidate shown in the suggestion menu for an armed trigger. */
export interface ComposerCandidate {
  id: string
  display: string
  subtitle?: string
  /**
   * What the candidate takes after it, shown as ghost text right after the
   * committed token until the person types its arguments (`<file>`).
   */
  hint?: string
  metadata?: Record<string, unknown>
}

export type ComposerTriggerResolver = (
  query: string,
) => ComposerCandidate[] | Promise<ComposerCandidate[]>

/**
 * A trigger is configuration, not code — the engine is symbol-agnostic and
 * never special-cases '@' / '/' / ':' in control flow.
 */
export interface ComposerTrigger {
  id: string
  /** Trigger symbol; any length ('@', '/', '#', '!!'). */
  symbol: string
  /** Default 'anywhere'. Slash-style commands use 'startOfMessage'. */
  scope?: ComposerTriggerScope
  /** Extra validation for the query; a violating query closes the trigger. */
  queryPattern?: RegExp
  /** Queries longer than this silently cancel the trigger. Default 40. */
  maxQueryLength?: number
  /** Default true. '#'-style triggers set false so '#weekend trip' stays armed. */
  closeOnSpace?: boolean
  /** Default false. Trades away email/URL protection — must be justified. */
  allowMidWord?: boolean
  /** Additional boundary characters allowed before the symbol (e.g. '(' or '"'). */
  extraBoundaryChars?: string[]
  /** Resolver debounce in ms. Default 0 (sync/local resolvers). */
  debounceMs?: number
  /** Visible slice size for the adapter's menu. Default 6. */
  maxVisibleResults?: number
  /** Whether ArrowUp/Down wrap around the ends. Default true. */
  wrapNavigation?: boolean
  /**
   * Builds the committed token's display text. Defaults to `symbol + display`
   * ('@Jordan Lee'); the emoji recipe returns the unicode itself.
   */
  toDisplay?: (candidate: ComposerCandidate) => string
  /**
   * The prefix modes (by id) in which this trigger also arms. Outside every
   * prefix mode a trigger always arms; inside one it arms only when listed
   * here. Default none: a shell-style mode is free of '/' and '@' menus.
   */
  prefixModes?: readonly string[]
  resolve: ComposerTriggerResolver
}

// ---------------------------------------------------------------------------
// Prefix modes, history and collapsed pastes
// ---------------------------------------------------------------------------

/**
 * A mode the message enters when its symbol is typed (or pasted) first into an
 * empty field, as a coding agent's `!` runs a shell command: the symbol is not
 * kept in the value, Backspace on the empty field leaves the mode, and the
 * submission names it.
 */
export interface ComposerPrefixMode {
  /** Names the mode in state, drafts, history and the submission ('shell'). */
  id: string
  /** Typed first into an empty message, it enters the mode ('!'). */
  symbol: string
  /** What the adapter shows while the mode is on ('Shell command'). */
  label: string
  /** The field's placeholder while the mode is on. */
  placeholder?: string
}

/** One message the person sent before, oldest first in a history list. */
export interface ComposerHistoryEntry {
  /** The message as it was sent (collapsed pastes expanded). */
  text: string
  /** The prefix mode it was sent in, if any. */
  prefixMode?: string
}

/** The reverse search over sent messages (Ctrl+R in a shell). */
export interface HistorySearchState {
  isOpen: boolean
  query: string
  /** The entries whose text holds the query, newest first, each text once. */
  matches: ComposerHistoryEntry[]
  activeIndex: number
}

/** Where a collapsed paste's label comes from. */
export interface PastedTextInfo {
  /** 1 for the message's first collapsed paste, 2 for its second, … */
  index: number
  lines: number
  /** UTF-16 length of the pasted text. */
  chars: number
}

/**
 * A long paste becomes one atomic token ("[Pasted text #1 +42 lines]") that
 * stands for the whole text: the field stays readable, and the submission,
 * the serialized output, copy and the validator get the text itself.
 */
export interface ComposerPasteCollapse {
  /** A paste of at least this many lines collapses. Default 10. */
  minLines?: number
  /** A paste of at least this many characters collapses. Default 1000. */
  minChars?: number
  /** The token's text. Default `[Pasted text #<index> +<lines> lines]`. */
  label?: (paste: PastedTextInfo) => string
}

/** A committed, atomic inline unit (identity + frozen display). */
export interface ComposerToken {
  triggerId: string
  symbol: string
  id: string
  label: string
  display: string
  /**
   * What the token stands for in the submission, the serialized output and a
   * copy, when that is not its display: a collapsed paste's whole text.
   */
  expandsTo?: string
  metadata?: Record<string, unknown>
}

/** A token placed in the value, with its live UTF-16 range. */
export interface PlacedToken extends ComposerToken {
  start: number
  end: number
}

/** Structured output token with derived UTF-16 offsets into plainText. */
export interface ResolvedToken {
  type: string
  id: string
  display: string
  start: number
  end: number
}

// ---------------------------------------------------------------------------
// Attachments
// ---------------------------------------------------------------------------

export type ComposerAttachmentKind = 'text' | 'image' | 'video' | 'audio' | 'file'
export type ComposerAttachmentStatus = 'pending' | 'uploading' | 'ready' | 'error'

export interface ComposerAttachment {
  id: string
  kind: ComposerAttachmentKind
  name: string
  mimeType?: string
  sizeBytes?: number
  previewUrl?: string
  status: ComposerAttachmentStatus
  /** 0..1 while uploading. */
  progress?: number
  errorMessage?: string
  metadata?: Record<string, unknown>
}

/** Input to `addAttachment` — id/status are core-owned defaults. */
export type ComposerAttachmentDraft = Omit<ComposerAttachment, 'id' | 'status'> & {
  id?: string
  status?: ComposerAttachmentStatus
}

// ---------------------------------------------------------------------------
// Submission & serialization
// ---------------------------------------------------------------------------

export interface ComposerSubmission {
  /** Trimmed message text with token displays inlined (collapsed pastes expanded). */
  plainText: string
  tokens: ResolvedToken[]
  attachments: ComposerAttachment[]
  replyToMessageId?: string
  /** Present when submitting from edit mode. */
  editingMessageId?: string
  /** The prefix mode the message was written in, by id; absent outside one. */
  prefixMode?: string
}

export interface ComposerOutput {
  plainText: string
  tokens: ResolvedToken[]
}

// ---------------------------------------------------------------------------
// State
// ---------------------------------------------------------------------------

export interface ComposerSelection {
  start: number
  end: number
}

export interface ActiveTriggerState {
  triggerId: string
  symbol: string
  symbolStart: number
  caret: number
  query: string
}

export interface SuggestionState {
  isOpen: boolean
  /** Full result list (overflow intact). */
  items: ComposerCandidate[]
  /** `items` sliced to the trigger's maxVisibleResults for the adapter. */
  visibleItems: ComposerCandidate[]
  activeIndex: number
  loading: boolean
  error: string | null
  /** Monotonic id of the latest resolve request (staleness guard). */
  requestToken: number
}

export interface CounterState {
  /** Visible once remaining budget is within 20% of maxLength. */
  visible: boolean
  /** Remaining grapheme budget; null without a maxLength. */
  remaining: number | null
  overLimit: boolean
}

export type ComposerMode = 'compose' | 'edit'

export interface ComposerState {
  value: string
  selection: ComposerSelection
  isComposing: boolean
  isBusy: boolean
  disabled: boolean
  readOnly: boolean
  isEmpty: boolean
  canSend: boolean
  error: string | null
  attachments: ComposerAttachment[]
  tokens: PlacedToken[]
  activeTrigger: ActiveTriggerState | null
  suggestion: SuggestionState
  counter: CounterState
  mode: ComposerMode
  editingMessageId?: string
  /** The prefix mode on now, by id; null outside every prefix mode. */
  prefixMode: string | null
  /** The argument hint to show after the caret now; null when there is none. */
  hint: string | null
  /** Set while ArrowUp/ArrowDown walk the sent messages. */
  browsingHistory: boolean
  historySearch: HistorySearchState
}

// ---------------------------------------------------------------------------
// Validation, drafts, events, config
// ---------------------------------------------------------------------------

export interface ComposerValidationResult {
  isValid: boolean
  reason?: string
}

export type ComposerValidator = (
  plainText: string,
  tokens: ResolvedToken[],
) => ComposerValidationResult

/** Persisted draft snapshot (attachments by id only — blobs are host-owned). */
export interface ComposerDraft {
  value: string
  tokens: PlacedToken[]
  attachmentIds: string[]
  updatedAt: number
  /** The prefix mode the draft was being written in. */
  prefixMode?: string
}

/** Injected persistence seam; the core ships only an in-memory default. */
export interface ComposerDraftStore {
  read(key: string): ComposerDraft | null
  write(key: string, draft: ComposerDraft): void
  clear(key: string): void
}

export type ComposerEvent =
  | { type: 'paste-trimmed' }
  | { type: 'insert-rejected'; reason: 'max-length' | 'composing' | 'disabled' | 'read-only' }
  | { type: 'edit-rejected'; reason: 'inside-token' }
  | { type: 'attachment-rejected'; reason: 'max-attachments' | 'max-size' | 'not-accepted'; name: string; detail?: string }
  | { type: 'typing' }

export interface ComposerConfig {
  initialValue?: string
  /** Tokens present in initialValue (e.g. when re-opening a draft the host owns). */
  initialTokens?: PlacedToken[]
  /** Grapheme-cluster budget (not UTF-16 units). */
  maxLength?: number
  maxAttachments?: number
  /** Per-attachment size gate; larger drafts are rejected with an event. */
  maxAttachmentSizeBytes?: number
  /** Predicate gate; return false or a reason string to reject a draft. */
  acceptAttachment?: (draft: ComposerAttachmentDraft) => boolean | string
  minLines?: number
  maxLines?: number
  triggers?: ComposerTrigger[]
  validator?: ComposerValidator
  draftStore?: ComposerDraftStore
  draftKey?: string
  /** Draft autosave debounce. Default 400ms. */
  draftDebounceMs?: number
  /** Leading-edge throttle for the 'typing' event. Default 3000ms. */
  typingSignalIntervalMs?: number
  replyToMessageId?: string
  /** Injected clock — the core never calls Date.now() in logic paths. */
  now?: () => number
  /** Injected id factory — the core never calls Math.random(). */
  generateId?: (prefix?: string) => string
  /** Notice channel ('paste-trimmed', 'attachment-rejected', 'typing', …). */
  onEvent?: (event: ComposerEvent) => void
  /** Modes a leading symbol switches the message into ('!' for a shell command). */
  prefixModes?: ComposerPrefixMode[]
  /** Messages sent before, oldest first, for ArrowUp/ArrowDown and the reverse search. */
  history?: readonly ComposerHistoryEntry[]
  /** The most history entries kept; the oldest go first. Default 500. */
  maxHistory?: number
  /** Collapse long pastes into one token; true takes the defaults. Default off. */
  collapsePastes?: boolean | ComposerPasteCollapse
}

// ---------------------------------------------------------------------------
// API
// ---------------------------------------------------------------------------

/** Outcome of a physical Enter press routed through the core. */
export type EnterResult = 'submitted' | 'newline' | 'committed-suggestion' | 'noop'

export interface ComposerAPI {
  getState(): ComposerState
  subscribe(listener: (state: ComposerState) => void): () => void

  /**
   * The adapter's input path: full new text + selection after a user edit.
   * Pass `{ programmatic: true }` for host-driven writes (suppresses the
   * typing signal).
   */
  setValue(text: string, selection?: ComposerSelection, opts?: { programmatic?: boolean }): void
  /** Caret/selection move without a text change (allowed while readOnly). */
  setSelection(selection: ComposerSelection): void
  insertTextAtCursor(text: string): void
  setComposing(isComposing: boolean): void

  /** Routes a physical Enter; the return value tells the adapter whether to preventDefault. */
  applyEnter(opts: { shiftPressed: boolean }): EnterResult

  moveSuggestionNext(): void
  moveSuggestionPrevious(): void
  /** Pointer hover — last-input-wins with the keyboard. */
  setSuggestionActiveIndex(index: number): void
  applySuggestion(index?: number): void
  /** Escape-style dismissal: closes now and marks the occurrence dismissed. */
  dismissSuggestion(): void
  /** Blur-style dismissal: closes after a short grace so a click can land. */
  dismissSuggestionDeferred(): void
  retrySuggestions(): void

  addAttachment(draft: ComposerAttachmentDraft): string | null
  updateAttachment(id: string, patch: Partial<Omit<ComposerAttachment, 'id'>>): void
  removeAttachment(id: string): void

  setBusy(busy: boolean): void
  setError(error: string | null): void
  setDisabled(disabled: boolean): void
  setReadOnly(readOnly: boolean): void

  beginEdit(args: { value: string; tokens?: PlacedToken[]; messageId: string }): void
  cancelEdit(): void

  /** Clipboard seam: returns the selected display text. */
  copySelection(): string
  /** Clipboard seam: removes the selection, retaining token identity for same-instance paste. */
  cutSelection(): string
  /** Clipboard seam: plain-text insert at caret (clamped); restores tokens only for a same-instance cut. */
  pasteText(text: string): void

  /** Enters a prefix mode by id, or leaves it with null; an unknown id is ignored. */
  setPrefixMode(id: string | null): void
  /**
   * Backspace on an empty field in a prefix mode: leaves the mode and returns
   * true (the adapter then swallows the key); false when there was nothing to leave.
   */
  exitPrefixMode(): boolean

  /** Replaces the sent messages, oldest first; ends any walk through them. */
  setHistory(entries: readonly ComposerHistoryEntry[]): void
  /**
   * ArrowUp on the first line: shows the message sent before the one shown
   * (the draft is kept), and returns true; false when there is none, the caret
   * is below the first line, a menu is open or text is selected.
   */
  historyPrevious(): boolean
  /** ArrowDown on the last line while walking the history: the next message, then the kept draft. */
  historyNext(): boolean
  /** Opens the reverse search over sent messages; false when the field takes no input. */
  openHistorySearch(): boolean
  setHistorySearchQuery(query: string): void
  moveHistorySearchNext(): void
  moveHistorySearchPrevious(): void
  /** Puts the chosen match in the field and closes the search; false with no match. */
  acceptHistorySearch(): boolean
  closeHistorySearch(): void

  submit(): ComposerSubmission | null
  reset(): void
  serialize(): ComposerOutput
  destroy(): void
}

/**
 * Bridge to the conversation layer: a ready composer attachment mapped onto
 * `@refraction-ui/conversation`'s wire shape.
 */
export function toMessageAttachment(attachment: ComposerAttachment): MessageAttachment {
  return {
    id: attachment.id,
    name: attachment.name,
    url: attachment.previewUrl ?? '',
    type: attachment.mimeType ?? attachment.kind,
    size: attachment.sizeBytes,
  }
}

export type { MessageAttachment }
