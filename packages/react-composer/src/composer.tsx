import * as React from 'react'
import { EmojiText } from '@refraction-ui/react-emoji-picker'
import { unicodeEmojiRuns } from '@refraction-ui/emoji-picker'
import {
  composerClipboardImages,
  pasteComposerField,
  composerAccessoryPanelClass,
  composerAccessoryToggleVariants,
  composerActionsClass,
  composerAttachmentChipVariants,
  composerBannerVariants,
  composerChipIconVariants,
  composerChipNameClass,
  composerChipRemoveClass,
  composerHintClass,
  composerHistoryFieldClass,
  composerCounterVariants,
  composerFieldBoxClass,
  composerFieldClass,
  composerMenuClass,
  composerMenuHintVariants,
  composerMenuItemVariants,
  composerMenuLabelClass,
  composerMenuMessageVariants,
  composerNoticeVariants,
  composerPrimaryActionVariants,
  composerStopActionClass,
  composerSurfaceVariants,
  composerTextButtonClass,
  composerTokenMarkClass,
  composerTrayClass,
} from '@refraction-ui/composer'
import type {
  ComposerAPI,
  ComposerAttachment,
  ComposerAttachmentDraft,
  ComposerAttachmentKind,
  ComposerCandidate,
  ComposerConfig,
  ComposerDraftStore,
  ComposerEvent,
  ComposerHistoryEntry,
  ComposerPasteCollapse,
  ComposerPrefixMode,
  ComposerSubmission,
  ComposerTrigger,
  ComposerValidator,
  PlacedToken,
} from '@refraction-ui/composer'
import { cn, prefersReducedMotion } from '@refraction-ui/shared'
import { useComposer } from './use-composer.js'

// ---------------------------------------------------------------------------
// Layout constants (single source for the measure-free auto-grow math)
// ---------------------------------------------------------------------------

/** Unitless line-height applied to both the textarea and its mirror. */
const FIELD_LINE_HEIGHT = 1.5
/** Total vertical padding of `composerFieldClass` (`py-3` = 0.75rem × 2). */
const FIELD_VERTICAL_PADDING_REM = 1.5
/** How long the "paste was trimmed" notice stays visible. */
const TRIMMED_NOTICE_HIDE_MS = 4000
/** Chip exit animation window before the attachment is actually removed. */
const CHIP_EXIT_MS = 150

function fieldHeightFor(lines: number): string {
  return `calc(${lines * FIELD_LINE_HEIGHT}em + ${FIELD_VERTICAL_PADDING_REM}rem)`
}

// ---------------------------------------------------------------------------
// Strings
// ---------------------------------------------------------------------------

/** All user-facing text; every entry is overridable via the `strings` prop. */
export interface RefractionComposerStrings {
  /** Accessible name of the whole composer landmark. */
  composerLabel: string
  /** Accessible name of the message textarea (independent of the placeholder). */
  messageLabel: string
  sendLabel: string
  stopLabel: string
  attachLabel: string
  removeAttachmentLabel: (name: string) => string
  /** Accessible name of the suggestion listbox. */
  suggestionsLabel: string
  noMatchesLabel: (query: string) => string
  loadingLabel: string
  /** Said in the menu when the suggestions could not be had. */
  errorLabel: string
  retryLabel: string
  pasteFailedNotice: string
  trimmedNotice: string
  counterLabel: (remaining: number) => string
  editingLabel: string
  cancelEditLabel: string
  /** Accessible name of the expression-panel toggle button. */
  accessoryPanelLabel: string
  /** Live-region announcement while the suggestion menu shows results. */
  resultsAnnouncement: (count: number) => string
  /** Accessible name of the reverse search over sent messages. */
  historySearchLabel: string
  /** Placeholder of the reverse search's field. */
  historySearchPlaceholder: string
  /** Shown when no sent message holds the query. */
  historyNoMatchesLabel: (query: string) => string
  /** Accessible name of the button that leaves a prefix mode. */
  leavePrefixModeLabel: (mode: string) => string
}

const DEFAULT_PLACEHOLDER = 'Message'

export const DEFAULT_COMPOSER_STRINGS: RefractionComposerStrings = {
  composerLabel: 'Message composer',
  messageLabel: 'Message',
  sendLabel: 'Send',
  stopLabel: 'Stop',
  attachLabel: 'Attach a file',
  removeAttachmentLabel: (name) => `Remove attachment ${name}`,
  suggestionsLabel: 'Suggestions',
  noMatchesLabel: (query) => `No matches for "${query}"`,
  loadingLabel: 'Loading suggestions…',
  errorLabel: "Couldn't load suggestions",
  retryLabel: 'Retry',
  pasteFailedNotice: 'Could not paste the clipboard. Try again or attach a file.',
  trimmedNotice: 'Pasted text was trimmed to fit the length limit',
  counterLabel: (remaining) => `${remaining} characters remaining`,
  editingLabel: 'Editing message',
  cancelEditLabel: 'Cancel edit',
  accessoryPanelLabel: 'Emoji and stickers',
  resultsAnnouncement: (count) => (count === 1 ? '1 suggestion available' : `${count} suggestions available`),
  historySearchLabel: 'Search sent messages',
  historySearchPlaceholder: 'Search sent messages',
  historyNoMatchesLabel: (query) => (query === '' ? 'Nothing sent yet' : `No sent message holds "${query}"`),
  leavePrefixModeLabel: (mode) => `Leave ${mode}`,
}

// ---------------------------------------------------------------------------
// Props
// ---------------------------------------------------------------------------

export interface PrimaryActionContext {
  hasText: boolean
  canSend: boolean
  busy: boolean
}

export interface SuggestionRenderContext {
  active: boolean
  index: number
}

export interface RefractionComposerProps
  extends Omit<
    React.HTMLAttributes<HTMLDivElement>,
    'onChange' | 'defaultValue' | 'onSubmit' | 'onError' | 'content' | 'placeholder' | 'dir'
  > {
  /** Controlled value. When set, the prop wins over internal edits. */
  value?: string
  /** Initial value for uncontrolled usage. */
  defaultValue?: string
  /** Fired with the new text after every user-driven change (incl. submit clearing). */
  onChange?: (value: string) => void
  placeholder?: string
  /** Distinct placeholder shown while disabled. Falls back to `placeholder`. */
  disabledPlaceholder?: string
  /** Rows shown when empty. Default 1. */
  minLines?: number
  /** Auto-grow ceiling; the field scrolls internally beyond it. Default 6. */
  maxLines?: number
  /** Grapheme-cluster budget (not UTF-16 units). */
  maxLength?: number
  maxAttachmentSizeBytes?: number
  acceptAttachment?: ComposerConfig['acceptAttachment']
  maxAttachments?: number
  disabled?: boolean
  readOnly?: boolean
  /** Busy/streaming: swaps the default send button for a stop button. */
  busy?: boolean
  onStop?: () => void
  /** Called by the Retry button of the error banner. Without it the banner has no button. */
  onRetry?: () => void
  /**
   * Resting fill of the composer surface. `outlined` (default) is a
   * transparent-on-page card; `filled` uses a calm muted fill distinct from the
   * page. Both keep a tasteful focus-visible ring.
   */
  surface?: 'outlined' | 'filled'
  /** Paint supported keyboard Unicode artwork over the original textarea metrics. */
  emojiArtwork?: boolean
  twemojiBaseUrl?: string
  /**
   * Content for the inline expression panel (e.g. an emoji picker). When set, a
   * toggle button appears in the action row and the panel docks BELOW the field
   * inside the composer's own stack — it never floats over or covers the text
   * being typed. Toggle open/close is animated and reduced-motion aware.
   */
  accessoryPanel?: React.ReactNode
  /** Controlled open state for the accessory panel. */
  accessoryPanelOpen?: boolean
  /** Initial open state for the accessory panel (uncontrolled). Default false. */
  defaultAccessoryPanelOpen?: boolean
  /** Fired when the accessory-panel toggle changes the open state. */
  onAccessoryPanelToggle?: (open: boolean) => void
  autoFocus?: boolean
  dir?: 'ltr' | 'rtl' | 'auto'
  /** Trigger configs (mention '@', slash '/', emoji ':', …). Fixed at mount. */
  triggers?: ComposerTrigger[]
  /** Words above the rows of the list that a trigger opened; nothing for none. They name the group of rows. */
  suggestionsHeading?: (trigger: ComposerTrigger) => string | null | undefined
  /**
   * Modes a leading symbol switches the message into, as a coding agent's `!`
   * runs a shell command. Fixed at mount. While one is on, its label shows in
   * the action row, the surface carries `data-prefix-mode`, and Backspace on
   * the empty field leaves it.
   */
  prefixModes?: ComposerPrefixMode[]
  /**
   * Messages sent before, oldest first. ArrowUp on the first line and
   * ArrowDown on the last walk them; Ctrl+R searches them. A new array
   * replaces the list; the composer also adds each message it sends.
   */
  history?: readonly ComposerHistoryEntry[]
  /** The most history entries kept. Default 500. Fixed at mount. */
  maxHistory?: number
  /** Collapse long pastes into one token; true takes the defaults. Fixed at mount. */
  collapsePastes?: boolean | ComposerPasteCollapse
  /**
   * Whether a plain Enter submits. Defaults to true (SSR-deterministic);
   * after mount a coarse pointer (`(pointer: coarse)`) flips the default to
   * false. An explicit prop always wins.
   */
  submitOnEnter?: boolean
  strings?: Partial<RefractionComposerStrings>
  /** Rendered at the start of the action row (e.g. an attach button). */
  leading?: React.ReactNode
  /** Rendered at the end of the action row, before the primary action. */
  trailing?: React.ReactNode
  /** Replaces the built-in send/stop primary action. */
  primaryAction?: (context: PrimaryActionContext) => React.ReactNode
  /** Custom row content for suggestion menu items. */
  renderSuggestion?: (candidate: ComposerCandidate, context: SuggestionRenderContext) => React.ReactNode
  /** Attachments staged at creation (SSR-deterministic, e.g. restored drafts). */
  initialAttachments?: ComposerAttachmentDraft[]
  /**
   * Draw the composer's own row of attachment chips (default true); false when
   * the host draws them (its own thumbnails, upload progress, retry), while the
   * composer still stages, validates and submits the attachments.
   */
  attachmentTray?: boolean
  draftStore?: ComposerDraftStore
  draftKey?: string
  validator?: ComposerValidator
  replyToMessageId?: string
  onSubmit?: (submission: ComposerSubmission) => void
  /** ArrowUp on an empty field (desktop edit-last affordance). */
  onEditLastRequested?: () => void
  /** Escape pressed while in edit mode (after the core restores the draft). */
  onEditCancel?: () => void
  /** Throttled typing signal (core-owned leading-edge throttle). */
  onTypingActivity?: () => void
  /** Original File is retained for the host's uploader (picker/drop/paste). */
  onAttachmentAdd?: (attachment: ComposerAttachment, file: File) => void
  /** Opt-in PNG/JPEG clipboard handoff. The host stages/uploads; never sends. */
  onImagesPasted?: (images: File[]) => void
  /** Clipboard read/size errors; the draft and image batch stay unchanged. */
  onPasteError?: (error: unknown) => void
  onAttachmentRejected?: (event: Extract<ComposerEvent, { type: 'attachment-rejected' }>) => void
  /** Raw core notice channel ('paste-trimmed', 'insert-rejected', …). */
  onEvent?: (event: ComposerEvent) => void
  /** Receives the composer core for imperative use (beginEdit, addAttachment, …). */
  apiRef?: React.Ref<ComposerAPI>
  id?: string
}

// ---------------------------------------------------------------------------
// Internal helpers
// ---------------------------------------------------------------------------

function useLatestRef<T>(value: T): React.RefObject<T> {
  const ref = React.useRef(value)
  ref.current = value
  return ref
}

function kindFromMime(mimeType: string): ComposerAttachmentKind {
  if (mimeType.startsWith('image/')) return 'image'
  if (mimeType.startsWith('video/')) return 'video'
  if (mimeType.startsWith('audio/')) return 'audio'
  return 'file'
}

interface ValueSegment {
  key: string
  text: string
  isToken: boolean
}

/** Split the flat value at committed token ranges for the highlight mirror. */
function segmentValue(value: string, tokens: readonly PlacedToken[]): ValueSegment[] {
  const segments: ValueSegment[] = []
  let cursor = 0
  for (const token of tokens) {
    if (token.start > cursor) {
      segments.push({ key: `p${cursor}`, text: value.slice(cursor, token.start), isToken: false })
    }
    segments.push({ key: `t${token.start}`, text: value.slice(token.start, token.end), isToken: true })
    cursor = token.end
  }
  if (cursor < value.length) {
    segments.push({ key: `p${cursor}`, text: value.slice(cursor), isToken: false })
  }
  return segments
}

const iconSvgProps = {
  xmlns: 'http://www.w3.org/2000/svg',
  viewBox: '0 0 24 24',
  width: 16,
  height: 16,
  fill: 'none',
  stroke: 'currentColor',
  strokeWidth: 2,
  strokeLinecap: 'round',
  strokeLinejoin: 'round',
  'aria-hidden': true,
} as const

function IconArrowUp() {
  return (
    <svg {...iconSvgProps}>
      <path d="M12 19V5" />
      <path d="m5 12 7-7 7 7" />
    </svg>
  )
}

/** What the list of suggestions has above and below its rows. */
const MENU_PADDING = '0.5rem'
/** How tall the words above the rows are: their line and the room above and below it. */
const MENU_HEADING_HEIGHT = '1.75rem'

function IconStop() {
  return (
    <svg {...iconSvgProps}>
      <rect x={6} y={6} width={12} height={12} rx={2} fill="currentColor" stroke="none" />
    </svg>
  )
}

function IconRemove() {
  return (
    <svg {...iconSvgProps} width={14} height={14}>
      <path d="M18 6 6 18" />
      <path d="m6 6 12 12" />
    </svg>
  )
}

const attachmentKindPaths: Record<ComposerAttachmentKind, React.ReactNode> = {
  text: (
    <>
      <path d="M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7Z" />
      <path d="M14 2v4a2 2 0 0 0 2 2h4" />
      <path d="M8 13h8" />
      <path d="M8 17h5" />
    </>
  ),
  image: (
    <>
      <rect x={3} y={3} width={18} height={18} rx={2} />
      <circle cx={9} cy={9} r={2} />
      <path d="m21 15-3.1-3.1a2 2 0 0 0-2.8 0L6 21" />
    </>
  ),
  video: (
    <>
      <rect x={2} y={6} width={14} height={12} rx={2} />
      <path d="m16 13 5.2 3.5a.5.5 0 0 0 .8-.4V7.9a.5.5 0 0 0-.8-.4L16 10.5" />
    </>
  ),
  audio: (
    <>
      <path d="M9 18V5l12-2v13" />
      <circle cx={6} cy={18} r={3} />
      <circle cx={18} cy={16} r={3} />
    </>
  ),
  file: (
    <>
      <path d="M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7Z" />
      <path d="M14 2v4a2 2 0 0 0 2 2h4" />
    </>
  ),
}

/** What a chip starts with: how far an upload is, that it failed, or its kind. */
function AttachmentIcon({ attachment }: { attachment: ComposerAttachment }) {
  const className = composerChipIconVariants({ status: attachment.status })
  if (attachment.status === 'uploading') {
    const known = attachment.progress !== undefined
    const done = known ? Math.min(1, Math.max(0, attachment.progress ?? 0)) : 0.25
    return (
      <svg
        {...iconSvgProps}
        width={14}
        height={14}
        strokeWidth={3}
        className={cn(className, '-rotate-90', !known && 'motion-safe:animate-spin')}
      >
        <circle cx={12} cy={12} r={9} opacity={0.25} />
        {done > 0 && <circle cx={12} cy={12} r={9} pathLength={1} strokeDasharray={`${done} 1`} strokeLinecap="butt" />}
      </svg>
    )
  }
  return (
    <svg {...iconSvgProps} width={14} height={14} className={className}>
      {attachment.status === 'error' ? (
        <>
          <circle cx={12} cy={12} r={9} />
          <path d="M12 7.5v5" />
          <path d="M12 16.5h.01" />
        </>
      ) : (
        attachmentKindPaths[attachment.kind]
      )}
    </svg>
  )
}

function IconSmiley() {
  return (
    <svg {...iconSvgProps}>
      <circle cx={12} cy={12} r={9} />
      <path d="M8 14s1.5 2 4 2 4-2 4-2" />
      <path d="M9 9h.01M15 9h.01" />
    </svg>
  )
}

// ---------------------------------------------------------------------------
// Component
// ---------------------------------------------------------------------------

/**
 * RefractionComposer — the chat message composer.
 *
 * Wraps the headless `@refraction-ui/composer` core: flat value + selection,
 * atomic inline tokens (mention/slash/emoji triggers), attachments, drafts,
 * busy/stop, edit-in-place, and one optimistic submit. `ref` targets the
 * textarea; the core is reachable through `apiRef`.
 */
export const RefractionComposer = React.forwardRef<HTMLTextAreaElement, RefractionComposerProps>(
  function RefractionComposer(
    {
      value: valueProp,
      defaultValue,
      onChange,
      placeholder = DEFAULT_PLACEHOLDER,
      disabledPlaceholder,
      minLines = 1,
      maxLines = 6,
      maxLength,
      maxAttachments,
      maxAttachmentSizeBytes,
      acceptAttachment,
      disabled = false,
      readOnly = false,
      busy = false,
      onStop,
      onRetry,
      surface = 'outlined',
      emojiArtwork = false,
      twemojiBaseUrl,
      accessoryPanel,
      accessoryPanelOpen,
      defaultAccessoryPanelOpen = false,
      onAccessoryPanelToggle,
      autoFocus,
      dir,
      triggers,
      suggestionsHeading,
      prefixModes,
      history,
      maxHistory,
      collapsePastes,
      submitOnEnter,
      strings: stringsProp,
      leading,
      trailing,
      primaryAction,
      renderSuggestion,
      initialAttachments,
      draftStore,
      draftKey,
      validator,
      replyToMessageId,
      onSubmit,
      onEditLastRequested,
      onEditCancel,
      onTypingActivity,
      onAttachmentAdd,
      onImagesPasted,
      onPasteError,
      onAttachmentRejected,
      onEvent,
      apiRef,
      attachmentTray = true,
      id,
      className,
      ...rest
    },
    forwardedRef,
  ) {
    const strings = React.useMemo(
      () => ({ ...DEFAULT_COMPOSER_STRINGS, ...stringsProp }),
      [stringsProp],
    )

    // Latest-prop refs so the once-captured core config/events see fresh handlers.
    const onSubmitRef = useLatestRef(onSubmit)
    const onChangeRef = useLatestRef(onChange)
    const onStopRef = useLatestRef(onStop)
    const onEventRef = useLatestRef(onEvent)
    const onTypingActivityRef = useLatestRef(onTypingActivity)
    const onImagesPastedRef = useLatestRef(onImagesPasted)
    const onPasteErrorRef = useLatestRef(onPasteError)
    const [pasteFailed, setPasteFailed] = React.useState(false)
    const onAttachmentAddRef = useLatestRef(onAttachmentAdd)
    const onAttachmentRejectedRef = useLatestRef(onAttachmentRejected)
    const onEditLastRequestedRef = useLatestRef(onEditLastRequested)
    const onEditCancelRef = useLatestRef(onEditCancel)
    const onAccessoryPanelToggleRef = useLatestRef(onAccessoryPanelToggle)

    const [trimmedNoticeVisible, setTrimmedNoticeVisible] = React.useState(false)
    const trimmedTimerRef = React.useRef<ReturnType<typeof setTimeout> | null>(null)

    // Inline expression panel open state (controlled or uncontrolled).
    const [panelOpenInternal, setPanelOpenInternal] = React.useState(defaultAccessoryPanelOpen)
    const panelControlled = accessoryPanelOpen !== undefined
    const panelOpen = panelControlled ? accessoryPanelOpen : panelOpenInternal
    const togglePanel = React.useCallback(() => {
      const next = !(panelControlled ? accessoryPanelOpen : panelOpenInternal)
      if (!panelControlled) setPanelOpenInternal(next)
      onAccessoryPanelToggleRef.current?.(next)
    }, [panelControlled, accessoryPanelOpen, panelOpenInternal, onAccessoryPanelToggleRef])

    // Attachment chips animate out before they leave the DOM; track which ids
    // are mid-exit and the timers so we can clean up on unmount.
    const [exitingAttachments, setExitingAttachments] = React.useState<Set<string>>(
      () => new Set(),
    )
    const exitTimersRef = React.useRef<Map<string, ReturnType<typeof setTimeout>>>(new Map())
    // The preview links addFiles made for pasted, dropped or picked files. Each is released when
    // its attachment is removed or reset away, however that happens, or when the composer unmounts
    // with it still staged; a submitted one goes to the host with the submission and is kept.
    const createdPreviewsRef = React.useRef<Set<string>>(new Set())
    // Releases a preview link this composer made, once; a host's own links (initialAttachments,
    // addAttachment through apiRef) are the host's to release.
    const releasePreview = (previewUrl: string | undefined) => {
      if (previewUrl === undefined || !createdPreviewsRef.current.delete(previewUrl)) return
      if (typeof URL !== 'undefined' && typeof URL.revokeObjectURL === 'function') {
        URL.revokeObjectURL(previewUrl)
      }
    }

    // One stable config object. The core reads maxLength/maxAttachments/
    // validator/replyToMessageId/draft fields lazily on each operation, so
    // updating the same object keeps them live; triggers and initialValue are
    // fixed at mount by design (the core resolves them once).
    const configRef = React.useRef<ComposerConfig | null>(null)
    if (configRef.current === null) {
      configRef.current = {
        initialValue: valueProp ?? defaultValue ?? '',
        minLines,
        maxLines,
        triggers,
        prefixModes,
        history,
        maxHistory,
        collapsePastes,
        onEvent: (event) => {
          if (event.type === 'typing') onTypingActivityRef.current?.()
          if (event.type === 'attachment-rejected') onAttachmentRejectedRef.current?.(event)
          if (event.type === 'paste-trimmed') {
            setTrimmedNoticeVisible(true)
            if (trimmedTimerRef.current !== null) clearTimeout(trimmedTimerRef.current)
            trimmedTimerRef.current = setTimeout(() => {
              trimmedTimerRef.current = null
              setTrimmedNoticeVisible(false)
            }, TRIMMED_NOTICE_HIDE_MS)
          }
          onEventRef.current?.(event)
        },
      }
    }
    configRef.current.maxLength = maxLength
    configRef.current.maxAttachments = maxAttachments
    configRef.current.maxAttachmentSizeBytes = maxAttachmentSizeBytes
    configRef.current.acceptAttachment = acceptAttachment
    configRef.current.validator = validator
    configRef.current.replyToMessageId = replyToMessageId
    configRef.current.draftStore = draftStore
    configRef.current.draftKey = draftKey

    // Seed creation-time state (runs before the first snapshot, so SSR markup
    // already reflects attachments and the disabled/readOnly/busy props).
    const { state, api } = useComposer(configRef.current, (core) => {
      for (const draft of initialAttachments ?? []) core.addAttachment(draft)
      if (disabled) core.setDisabled(true)
      if (readOnly) core.setReadOnly(true)
      if (busy) core.setBusy(true)
    })

    React.useEffect(() => {
      const exitTimers = exitTimersRef.current
      return () => {
        if (trimmedTimerRef.current !== null) clearTimeout(trimmedTimerRef.current)
        for (const timer of exitTimers.values()) clearTimeout(timer)
        exitTimers.clear()
      }
    }, [])

    // ---- refs / ids -------------------------------------------------------

    const pastingRef = React.useRef(false)
    const textareaRef = React.useRef<HTMLTextAreaElement | null>(null)
    const highlightRef = React.useRef<HTMLDivElement | null>(null)
    const rootRef = React.useRef<HTMLDivElement | null>(null)
    const mergedTextareaRef = React.useCallback(
      (node: HTMLTextAreaElement | null) => {
        textareaRef.current = node
        if (typeof forwardedRef === 'function') forwardedRef(node)
        else if (forwardedRef) forwardedRef.current = node
      },
      [forwardedRef],
    )

    const reactId = React.useId()
    const idBase = React.useRef(id ?? `composer-${reactId}`).current
    const listId = `${idBase}-listbox`
    const optionId = (index: number) => `${idBase}-option-${index}`

    // The handle a host gets: the core itself, except that removing or resetting through it also
    // releases the preview links this composer made for what it removes. A host that draws its own
    // chips (attachmentTray={false}) removes through here, so nothing it removes keeps its link.
    const hostApi = React.useMemo<ComposerAPI>(() => {
      const previewsOf = (keep: (id: string) => boolean): (string | undefined)[] =>
        api
          .getState()
          .attachments.filter((attachment) => !keep(attachment.id))
          .map((attachment) => attachment.previewUrl)
      return new Proxy(api, {
        get(target, property, receiver) {
          if (property === 'removeAttachment') {
            return (id: string) => {
              const released = previewsOf((other) => other !== id)
              target.removeAttachment(id)
              released.forEach(releasePreview)
            }
          }
          if (property === 'reset') {
            return () => {
              const released = previewsOf(() => false)
              target.reset()
              released.forEach(releasePreview)
            }
          }
          return Reflect.get(target, property, receiver)
        },
      })
      // releasePreview reads only refs, so `api` is the only dependency.
    }, [api])

    React.useEffect(
      () => () => {
        // Unmounting with files still staged: their links would outlive the composer.
        for (const attachment of api.getState().attachments) releasePreview(attachment.previewUrl)
      },
      // releasePreview reads only refs, so `api` is the only dependency.
      [api],
    )

    React.useEffect(() => {
      if (!apiRef) return
      if (typeof apiRef === 'function') {
        apiRef(hostApi)
        return () => {
          apiRef(null)
        }
      }
      const mutableRef = apiRef as React.MutableRefObject<ComposerAPI | null>
      mutableRef.current = hostApi
      return () => {
        mutableRef.current = null
      }
    }, [apiRef, hostApi])

    // ---- prop → core sync -------------------------------------------------

    React.useEffect(() => {
      api.setDisabled(disabled)
    }, [api, disabled])
    React.useEffect(() => {
      api.setReadOnly(readOnly)
    }, [api, readOnly])
    React.useEffect(() => {
      api.setBusy(busy)
    }, [api, busy])
    // A new history list replaces the core's; the mount-time list is already in it.
    const mountedHistoryRef = React.useRef(history)
    React.useEffect(() => {
      if (history === undefined || history === mountedHistoryRef.current) return
      mountedHistoryRef.current = history
      api.setHistory(history)
    }, [api, history])

    // Controlled value: the prop wins. Re-runs on internal state changes too,
    // so an edit the parent ignored snaps back to the prop (like a native
    // controlled input, the snap-back itself does not re-fire onChange).
    React.useEffect(() => {
      if (valueProp === undefined) return
      const current = api.getState()
      if (current.disabled || current.readOnly || current.value === valueProp) return
      api.setValue(
        valueProp,
        { start: valueProp.length, end: valueProp.length },
        { programmatic: true },
      )
    }, [api, valueProp, state.value])

    // onChange fires synchronously inside the user-event paths (not from an
    // effect) so an echoing controlled parent updates in the same React batch
    // as the edit — an effect-based echo arrives after the controlled
    // snap-back and ping-pongs forever.
    const withValueChange = React.useCallback(
      <T,>(mutate: () => T): T => {
        const before = api.getState().value
        const result = mutate()
        const after = api.getState().value
        if (after !== before) onChangeRef.current?.(after)
        return result
      },
      [api, onChangeRef],
    )

    // submitOnEnter default: SSR-deterministic true; coarse pointers flip the
    // default after mount. An explicit prop always wins.
    const [coarsePointer, setCoarsePointer] = React.useState(false)
    React.useEffect(() => {
      if (typeof window === 'undefined' || typeof window.matchMedia !== 'function') return
      const query = window.matchMedia('(pointer: coarse)')
      const update = () => setCoarsePointer(query.matches)
      update()
      query.addEventListener?.('change', update)
      return () => query.removeEventListener?.('change', update)
    }, [])
    const submitEnabled = submitOnEnter ?? !coarsePointer

    // The core may correct value/selection after any notify (atomic token
    // delete, clamp, snap): write the corrected selection back to the DOM.
    React.useEffect(() => {
      const el = textareaRef.current
      if (!el) return
      if (el.value !== state.value) el.value = state.value
      if (
        document.activeElement === el &&
        (el.selectionStart !== state.selection.start || el.selectionEnd !== state.selection.end)
      ) {
        el.setSelectionRange(state.selection.start, state.selection.end)
      }
    }, [state.value, state.selection.start, state.selection.end])

    // ---- event handlers ----------------------------------------------------

    const readSelection = (el: HTMLTextAreaElement) => ({
      start: el.selectionStart ?? el.value.length,
      end: el.selectionEnd ?? el.value.length,
    })

    const handleChange = (event: React.ChangeEvent<HTMLTextAreaElement>) => {
      if (pastingRef.current) return
      const el = event.currentTarget
      withValueChange(() => api.setValue(el.value, readSelection(el)))
    }

    const handleSelect = (event: React.SyntheticEvent<HTMLTextAreaElement>) => {
      if (pastingRef.current) return
      const el = event.currentTarget
      const next = readSelection(el)
      const current = api.getState().selection
      if (next.start !== current.start || next.end !== current.end) {
        api.setSelection(next)
      }
    }

    const submitNow = React.useCallback(() => {
      const submission = withValueChange(() => api.submit())
      if (submission) onSubmitRef.current?.(submission)
      return submission !== null
    }, [api, onSubmitRef, withValueChange])

    const historySearchRef = React.useRef<HTMLInputElement | null>(null)
    const focusField = () => textareaRef.current?.focus()

    const handleKeyDown = (event: React.KeyboardEvent<HTMLTextAreaElement>) => {
      const snapshot = api.getState()
      const menuOpen = snapshot.suggestion.isOpen && !snapshot.isComposing
      const hasMenuItems = snapshot.suggestion.items.length > 0
      const plain = !event.shiftKey && !event.altKey && !event.metaKey && !event.ctrlKey

      // Ctrl+R searches the sent messages, as in a shell (Cmd+R stays the browser's reload).
      if (event.ctrlKey && !event.metaKey && !event.altKey && (event.key === 'r' || event.key === 'R')) {
        if (api.openHistorySearch()) {
          event.preventDefault()
          return
        }
      }

      if (event.key === 'Backspace' && plain && !snapshot.isComposing && api.exitPrefixMode()) {
        event.preventDefault()
        return
      }

      if (menuOpen) {
        if (event.key === 'ArrowDown' && hasMenuItems) {
          event.preventDefault()
          api.moveSuggestionNext()
          return
        }
        if (event.key === 'ArrowUp' && hasMenuItems) {
          event.preventDefault()
          api.moveSuggestionPrevious()
          return
        }
        if (event.key === 'Tab' && hasMenuItems) {
          event.preventDefault()
          withValueChange(() => api.applySuggestion())
          return
        }
        if (event.key === 'Escape') {
          event.preventDefault()
          api.dismissSuggestion()
          return
        }
      }

      if (event.key === 'Escape' && !menuOpen && snapshot.mode === 'edit') {
        event.preventDefault()
        withValueChange(() => api.cancelEdit())
        onEditCancelRef.current?.()
        return
      }

      if (
        event.key === 'ArrowUp' &&
        !menuOpen &&
        !snapshot.isComposing &&
        snapshot.value === '' &&
        onEditLastRequestedRef.current
      ) {
        event.preventDefault()
        onEditLastRequestedRef.current()
        return
      }

      // History walk: the core moves only when the caret is on the first (or
      // last) line, so ArrowUp/ArrowDown keep moving between lines natively.
      if (event.key === 'ArrowUp' && plain && !menuOpen && withValueChange(() => api.historyPrevious())) {
        event.preventDefault()
        return
      }
      if (event.key === 'ArrowDown' && plain && !menuOpen && withValueChange(() => api.historyNext())) {
        event.preventDefault()
        return
      }

      if (event.key === 'Enter') {
        if (menuOpen) {
          // While the menu is open Enter always commits, never submits —
          // and never inserts a native newline.
          event.preventDefault()
          withValueChange(() => api.applyEnter({ shiftPressed: event.shiftKey }))
          return
        }
        // While composing the IME owns Enter entirely (core reports 'noop').
        if (snapshot.isComposing) return
        // Enter with Control or Command is kept free: it neither sends nor
        // starts a line.
        if (event.ctrlKey || event.metaKey) {
          event.preventDefault()
          return
        }
        // Shift+Enter — and any Enter on touch modality — is a native newline.
        if (event.shiftKey || !submitEnabled) return
        // Guarded submit: whitespace-only/busy/disabled Enter is swallowed
        // (never a newline), matching the core's applyEnter contract.
        event.preventDefault()
        if (snapshot.disabled || snapshot.readOnly) return
        submitNow()
      }
    }

    // The reverse search's own field: typing filters, arrows and Ctrl+R move,
    // Enter takes the match into the composer, Escape goes back unchanged.
    const handleHistorySearchKeyDown = (event: React.KeyboardEvent<HTMLInputElement>) => {
      if (event.key === 'ArrowDown' || (event.ctrlKey && (event.key === 'r' || event.key === 'R'))) {
        event.preventDefault()
        api.moveHistorySearchNext()
        return
      }
      if (event.key === 'ArrowUp') {
        event.preventDefault()
        api.moveHistorySearchPrevious()
        return
      }
      if (event.key === 'Enter') {
        event.preventDefault()
        withValueChange(() => api.acceptHistorySearch())
        focusField()
        return
      }
      if (event.key === 'Escape') {
        event.preventDefault()
        api.closeHistorySearch()
        focusField()
      }
    }

    const handleCompositionStart = () => api.setComposing(true)
    const handleCompositionEnd = () => withValueChange(() => api.setComposing(false))

    const handleCopy = (event: React.ClipboardEvent<HTMLTextAreaElement>) => {
      const text = api.copySelection()
      if (text === '') return
      event.preventDefault()
      event.clipboardData.setData('text/plain', text)
    }

    const handleCut = (event: React.ClipboardEvent<HTMLTextAreaElement>) => {
      event.preventDefault()
      const text = withValueChange(() => api.cutSelection())
      if (text !== '') event.clipboardData.setData('text/plain', text)
    }

    const addFiles = React.useCallback(
      (files: ArrayLike<File>) => {
        for (const file of Array.from(files)) {
          const previewUrl =
            typeof URL !== 'undefined' && typeof URL.createObjectURL === 'function'
              ? URL.createObjectURL(file)
              : undefined
          const attachmentId = api.addAttachment({
            kind: kindFromMime(file.type),
            name: file.name,
            mimeType: file.type || undefined,
            sizeBytes: file.size,
            previewUrl,
          })
          if (attachmentId === null) {
            // Rejected by the core (limits/accept) — release the preview URL.
            if (previewUrl !== undefined) URL.revokeObjectURL(previewUrl)
            continue
          }
          if (previewUrl !== undefined) createdPreviewsRef.current.add(previewUrl)
          const added = api.getState().attachments.find((a) => a.id === attachmentId)
          if (added) onAttachmentAddRef.current?.(added, file)
        }
      },
      [api, onAttachmentAddRef],
    )

    // Remove with an exit animation, then drop from core state. Reduced motion
    // (or SSR) removes immediately — no interpolation, still full feedback.
    const removeAttachment = React.useCallback(
      (id: string, previewUrl: string | undefined) => {
        const finish = () => {
          api.removeAttachment(id)
          releasePreview(previewUrl)
          exitTimersRef.current.delete(id)
          setExitingAttachments((prev) => {
            if (!prev.has(id)) return prev
            const next = new Set(prev)
            next.delete(id)
            return next
          })
        }
        if (prefersReducedMotion() || exitTimersRef.current.has(id)) {
          if (!exitTimersRef.current.has(id)) finish()
          return
        }
        setExitingAttachments((prev) => new Set(prev).add(id))
        exitTimersRef.current.set(id, setTimeout(finish, CHIP_EXIT_MS))
      },
      [api],
    )

    const handlePaste = (event: React.ClipboardEvent<HTMLTextAreaElement>) => {
      event.preventDefault()
      const current = api.getState()
      if (current.disabled || current.readOnly || current.isComposing) return
      setPasteFailed(false)
      // Read/validate before changing the draft or delivering any images.
      let files: File[]
      let images: File[] | undefined
      let text: string
      try {
        files = Array.from(event.clipboardData?.files ?? [])
        text = event.clipboardData?.getData('text/plain') ?? ''
        if (onImagesPastedRef.current) images = composerClipboardImages(files, maxAttachmentSizeBytes)
      } catch (error) {
        setPasteFailed(true)
        onPasteErrorRef.current?.(error)
        return
      }
      // Legacy file paste keeps R23: files win over clipboard text unless
      // the host explicitly opts into mixed text and image handoff.
      if (images === undefined && files.length > 0) {
        addFiles(files)
        return
      }
      pastingRef.current = true
      try {
        withValueChange(() => pasteComposerField(api, event.currentTarget, text,
          inserted => typeof document.execCommand === 'function' && document.execCommand('insertText', false, inserted)))
      } finally {
        pastingRef.current = false
      }
      if (images !== undefined) {
        if (images.length > 0) onImagesPastedRef.current?.(images)
      }
    }

    const [dragActive, setDragActive] = React.useState(false)

    const dragHasPayload = (event: React.DragEvent) => {
      const types = event.dataTransfer ? Array.from(event.dataTransfer.types ?? []) : []
      return types.includes('Files') || types.includes('text/plain')
    }

    const handleDragOver = (event: React.DragEvent<HTMLDivElement>) => {
      if (!dragHasPayload(event)) return
      event.preventDefault()
      setDragActive(true)
    }

    const handleDragLeave = () => setDragActive(false)

    const handleDrop = (event: React.DragEvent<HTMLDivElement>) => {
      event.preventDefault()
      setDragActive(false)
      const transfer = event.dataTransfer
      if (!transfer) return
      if (transfer.files && transfer.files.length > 0) {
        addFiles(transfer.files)
        return
      }
      const text = transfer.getData('text/plain')
      if (text) withValueChange(() => api.pasteText(text))
    }

    const handleBlur = () => api.dismissSuggestionDeferred()

    const handleScroll = (event: React.UIEvent<HTMLTextAreaElement>) => {
      if (highlightRef.current) {
        highlightRef.current.scrollTop = event.currentTarget.scrollTop
      }
    }

    // ---- derived render data ----------------------------------------------

    const hasTriggers = (triggers?.length ?? 0) > 0
    const menuOpen = state.suggestion.isOpen
    const items = state.suggestion.items
    const activeIndex = state.suggestion.activeIndex

    // Space-aware suggestion menu: 'above' is the SSR-stable default; once
    // mounted (and on scroll/resize while open) the menu flips to whichever
    // side of the pill has more viewport room and caps its height to fit.
    const [menuSide, setMenuSide] = React.useState<'above' | 'below'>('above')
    const [menuMaxHeight, setMenuMaxHeight] = React.useState<number | undefined>(undefined)
    const historyOpen = state.historySearch.isOpen
    React.useLayoutEffect(() => {
      if (!menuOpen && !historyOpen) return
      const measure = () => {
        const el = rootRef.current
        if (el === null) return
        const rect = el.getBoundingClientRect()
        const spaceAbove = rect.top
        const spaceBelow = window.innerHeight - rect.bottom
        const side = spaceAbove >= spaceBelow ? 'above' : 'below'
        setMenuSide(side)
        setMenuMaxHeight(Math.max(96, (side === 'above' ? spaceAbove : spaceBelow) - 16))
      }
      measure()
      window.addEventListener('resize', measure)
      window.addEventListener('scroll', measure, true)
      return () => {
        window.removeEventListener('resize', measure)
        window.removeEventListener('scroll', measure, true)
      }
    }, [menuOpen, historyOpen])
    // A menu that had to be capped keeps the row of the arrow keys in sight.
    React.useEffect(() => {
      if (!menuOpen) return
      document.getElementById(`${idBase}-option-${activeIndex}`)?.scrollIntoView?.({ block: 'nearest' })
    }, [menuOpen, activeIndex, idBase])
    const historyIndex = state.historySearch.activeIndex
    React.useEffect(() => {
      if (!historyOpen) return
      document.getElementById(`${idBase}-history-${historyIndex}`)?.scrollIntoView?.({ block: 'nearest' })
    }, [historyOpen, historyIndex, idBase])
    // Every match is in the list; as many rows as the trigger names show at
    // once, and the rest scroll.
    const shownRows = state.suggestion.visibleItems.length
    const openTrigger = triggers?.find((trigger) => trigger.id === state.activeTrigger?.triggerId)
    const heading = openTrigger && items.length > 0 ? suggestionsHeading?.(openTrigger) : undefined
    const headingId = `${idBase}-suggestions-heading`
    const rowsMaxHeight =
      items.length > shownRows
        ? `calc(var(--rfr-menu-item-height,2rem) * ${shownRows} + ${MENU_PADDING}${heading ? ` + ${MENU_HEADING_HEIGHT}` : ''})`
        : undefined
    const listMaxHeight =
      rowsMaxHeight !== undefined && menuMaxHeight !== undefined
        ? `min(${menuMaxHeight}px, ${rowsMaxHeight})`
        : (rowsMaxHeight ?? menuMaxHeight)
    const hasText = state.value.trim().length > 0
    const activePrefixMode =
      state.prefixMode === null ? undefined : prefixModes?.find((mode) => mode.id === state.prefixMode)
    const effectivePlaceholder =
      state.disabled && disabledPlaceholder !== undefined
        ? disabledPlaceholder
        : (activePrefixMode?.placeholder ?? placeholder)
    const historySearch = state.historySearch
    React.useEffect(() => {
      if (historyOpen) historySearchRef.current?.focus()
    }, [historyOpen])
    const segments = React.useMemo(
      () => segmentValue(state.value, state.tokens),
      [state.value, state.tokens],
    )

    const paintEmojiArtwork = emojiArtwork && !state.isComposing && segments.some(
      segment => !segment.isToken && unicodeEmojiRuns(segment.text).length > 0,
    )

    const primaryContext: PrimaryActionContext = {
      hasText,
      canSend: state.canSend,
      busy: state.isBusy,
    }

    const defaultPrimaryAction = state.isBusy ? (
      <button
        key="stop"
        type="button"
        aria-label={strings.stopLabel}
        className={composerStopActionClass}
        onMouseDown={(event) => event.preventDefault()}
        onClick={() => onStopRef.current?.()}
      >
        <IconStop />
      </button>
    ) : (
      <button
        key="send"
        type="button"
        aria-label={strings.sendLabel}
        disabled={!state.canSend}
        className={composerPrimaryActionVariants({ enabled: state.canSend ? 'true' : 'false' })}
        onMouseDown={(event) => event.preventDefault()}
        onClick={submitNow}
      >
        <IconArrowUp />
      </button>
    )

    const menuBody = () => {
      // Rows already there stay while the next ones are on their way.
      if (state.suggestion.loading && items.length === 0) {
        return (
          <div className={composerMenuMessageVariants({ tone: 'neutral' })}>{strings.loadingLabel}</div>
        )
      }
      if (state.suggestion.error !== null) {
        return (
          <div className={composerMenuMessageVariants({ tone: 'error' })}>
            <span className="max-w-full">{strings.errorLabel}</span>
            <button
              type="button"
              className={composerTextButtonClass}
              onMouseDown={(event) => event.preventDefault()}
              onClick={() => api.retrySuggestions()}
            >
              {strings.retryLabel}
            </button>
          </div>
        )
      }
      if (items.length === 0) {
        return (
          <div className={composerMenuMessageVariants({ tone: 'neutral' })}>
            {strings.noMatchesLabel(state.activeTrigger?.query ?? '')}
          </div>
        )
      }
      return items.map((candidate, index) => {
        const active = index === activeIndex
        return (
          <button
            key={candidate.id}
            type="button"
            role="option"
            id={optionId(index)}
            aria-selected={active}
            className={composerMenuItemVariants({ active: active ? 'true' : 'false' })}
            onMouseEnter={() => api.setSuggestionActiveIndex(index)}
            onMouseDown={(event) => event.preventDefault()}
            onClick={() => withValueChange(() => api.applySuggestion(index))}
          >
            {renderSuggestion ? (
              renderSuggestion(candidate, { active, index })
            ) : (
              <>
                <span className="min-w-0 flex-1 truncate">{candidate.display}</span>
                {candidate.subtitle !== undefined && (
                  <span className={composerMenuHintVariants({ active: active ? 'true' : 'false' })}>
                    {candidate.subtitle}
                  </span>
                )}
              </>
            )}
          </button>
        )
      })
    }

    return (
      <div
        {...rest}
        ref={rootRef}
        id={idBase}
        dir={dir}
        role="form"
        aria-label={strings.composerLabel}
        className={cn('relative', className)}
        onDragOver={handleDragOver}
        onDragLeave={handleDragLeave}
        onDrop={handleDrop}
      >
        {historySearch.isOpen && (
          <div
            role="search"
            aria-label={strings.historySearchLabel}
            data-rfr-composer-history-search=""
            className={cn(
              composerMenuClass,
              // The rows scroll below the field, which stays.
              'absolute start-0 flex flex-col',
              menuSide === 'above' ? 'bottom-full mb-1 origin-bottom' : 'top-full mt-1 origin-top',
            )}
            style={{ maxHeight: menuMaxHeight !== undefined ? `min(${menuMaxHeight}px, 18rem)` : '18rem' }}
          >
            <input
              ref={historySearchRef}
              type="search"
              value={historySearch.query}
              placeholder={strings.historySearchPlaceholder}
              aria-label={strings.historySearchLabel}
              aria-controls={`${idBase}-history`}
              aria-activedescendant={
                historySearch.matches.length > 0 ? `${idBase}-history-${historySearch.activeIndex}` : undefined
              }
              className={composerHistoryFieldClass}
              onChange={(event) => api.setHistorySearchQuery(event.currentTarget.value)}
              onKeyDown={handleHistorySearchKeyDown}
              onBlur={() => api.closeHistorySearch()}
            />
            <div
              id={`${idBase}-history`}
              role="listbox"
              aria-label={strings.historySearchLabel}
              className="min-h-0 overflow-y-auto"
            >
              {historySearch.matches.length === 0 ? (
                <div className={composerMenuMessageVariants({ tone: 'neutral' })}>
                  {strings.historyNoMatchesLabel(historySearch.query)}
                </div>
              ) : (
                historySearch.matches.map((match, index) => {
                  const active = index === historySearch.activeIndex
                  const mode = prefixModes?.find((m) => m.id === match.prefixMode)
                  return (
                    <button
                      key={`${index}-${match.prefixMode ?? ''}-${match.text}`}
                      id={`${idBase}-history-${index}`}
                      type="button"
                      role="option"
                      aria-selected={active}
                      className={composerMenuItemVariants({ active: active ? 'true' : 'false' })}
                      onMouseDown={(event) => event.preventDefault()}
                      onClick={() => {
                        for (let i = historySearch.activeIndex; i !== index; ) {
                          api.moveHistorySearchNext()
                          i = (i + 1) % historySearch.matches.length
                        }
                        withValueChange(() => api.acceptHistorySearch())
                        focusField()
                      }}
                    >
                      <span className="min-w-0 flex-1 truncate">{match.text}</span>
                      {mode !== undefined && (
                        <span className={composerMenuHintVariants({ active: active ? 'true' : 'false' })}>{mode.label}</span>
                      )}
                    </button>
                  )
                })
              )}
            </div>
          </div>
        )}

        {menuOpen && (
          <div
            id={listId}
            role="listbox"
            aria-label={strings.suggestionsLabel}
            className={cn(
              composerMenuClass,
              'absolute start-0',
              // The rows scroll below the heading, which stays.
              heading && 'flex flex-col',
              menuSide === 'above' ? 'bottom-full mb-1 origin-bottom' : 'top-full mt-1 origin-top',
            )}
            style={
              listMaxHeight !== undefined
                ? { maxHeight: listMaxHeight, overflowY: 'auto' }
                : undefined
            }
          >
            {heading ? (
              <div role="group" aria-labelledby={headingId} className="flex min-h-0 flex-col">
                <div id={headingId} role="presentation" className={cn(composerMenuLabelClass, 'shrink-0')}>
                  {heading}
                </div>
                <div role="presentation" className="min-h-0 overflow-y-auto">
                  {menuBody()}
                </div>
              </div>
            ) : (
              menuBody()
            )}
          </div>
        )}

        <div
          data-dragover={dragActive ? '' : undefined}
          data-prefix-mode={state.prefixMode ?? undefined}
          data-readonly={state.readOnly ? '' : undefined}
          className={composerSurfaceVariants({
            surface,
            disabled: state.disabled ? 'true' : 'false',
            error: state.error !== null ? 'true' : 'false',
          })}
        >
          {state.error !== null && (
            <div role="alert" id={`${idBase}-error`} className={composerBannerVariants({ tone: 'error' })}>
              <span className="min-w-0 flex-1">{state.error}</span>
              {onRetry && (
                <button type="button" className={cn(composerTextButtonClass, '-me-2 -my-0.5')} onClick={() => onRetry()}>
                  {strings.retryLabel}
                </button>
              )}
            </div>
          )}

          {state.mode === 'edit' && (
            <div className={composerBannerVariants({ tone: 'neutral' })}>
              <span className="min-w-0 flex-1 truncate">{strings.editingLabel}</span>
              <button
                type="button"
                className={cn(composerTextButtonClass, '-me-2')}
                onClick={() => {
                  withValueChange(() => api.cancelEdit())
                  onEditCancelRef.current?.()
                }}
              >
                {strings.cancelEditLabel}
              </button>
            </div>
          )}

          {pasteFailed && (
            <div role="alert" className={composerNoticeVariants({ tone: 'error' })}>{strings.pasteFailedNotice}</div>
          )}

          {trimmedNoticeVisible && (
            <div role="status" className={composerNoticeVariants({ tone: 'neutral' })}>
              {strings.trimmedNotice}
            </div>
          )}

          {attachmentTray && state.attachments.length > 0 && (
            <div className={composerTrayClass}>
              {state.attachments.map((attachment) => (
                <span
                  key={attachment.id}
                  className={composerAttachmentChipVariants({
                    status: attachment.status,
                    exiting: exitingAttachments.has(attachment.id) ? 'true' : 'false',
                  })}
                >
                  <AttachmentIcon attachment={attachment} />
                  <span className={composerChipNameClass} title={attachment.errorMessage ?? attachment.name}>
                    {attachment.name}
                  </span>
                  {attachment.errorMessage !== undefined && (
                    <span className="sr-only">{attachment.errorMessage}</span>
                  )}
                  <button
                    type="button"
                    aria-label={strings.removeAttachmentLabel(attachment.name)}
                    className={cn(composerChipRemoveClass, composerChipIconVariants({ status: attachment.status }))}
                    onClick={() => removeAttachment(attachment.id, attachment.previewUrl)}
                  >
                    <IconRemove />
                  </button>
                </span>
              ))}
            </div>
          )}

          <div className={composerFieldBoxClass}>
            {/* Height driver + token highlight mirror: an in-flow copy of the
                value gives measure-free auto-grow (its height IS the content
                height between the min/max rails); token spans paint the pill
                background. When Unicode artwork is present this layer
                paints the text too, with the textarea remaining the editor.
                During IME composition the textarea paints native text. */}
            <div
              ref={highlightRef}
              data-rfr-composer-mirror
              aria-hidden="true"
              className={cn(
                composerFieldClass,
                'pointer-events-none overflow-hidden whitespace-pre-wrap break-words [scrollbar-gutter:stable]',
                !paintEmojiArtwork && 'text-transparent',
              )}
              style={{
                lineHeight: FIELD_LINE_HEIGHT,
                minHeight: fieldHeightFor(minLines),
                maxHeight: fieldHeightFor(maxLines),
              }}
            >
              {segments.map((segment) =>
                segment.isToken ? (
                  <span
                    key={segment.key}
                    data-token=""
                    className={composerTokenMarkClass}
                  >
                    <bdi>{segment.text}</bdi>
                  </span>
                ) : (
                  <span key={segment.key}>{paintEmojiArtwork ? <EmojiText text={segment.text} emojiArtwork twemojiBaseUrl={twemojiBaseUrl} /> : segment.text}</span>
                ),
              )}
              {state.hint !== null && (
                <span data-rfr-composer-hint="" className={composerHintClass}>
                  {`${state.value.endsWith(' ') ? '' : ' '}${state.hint}`}
                </span>
              )}
              {'\u200b'}
            </div>
            <textarea
              ref={mergedTextareaRef}
              id={`${idBase}-input`}
              rows={minLines}
              value={state.value}
              placeholder={effectivePlaceholder}
              disabled={state.disabled}
              readOnly={state.readOnly}
              autoFocus={autoFocus}
              aria-multiline="true"
              aria-label={strings.messageLabel}
              aria-invalid={state.error !== null ? true : undefined}
              aria-describedby={state.error !== null ? `${idBase}-error` : undefined}
              {...(hasTriggers
                ? {
                    'aria-autocomplete': 'list' as const,
                    'aria-expanded': menuOpen,
                    'aria-controls': listId,
                    'aria-activedescendant':
                      menuOpen && items.length > 0 ? optionId(activeIndex) : undefined,
                  }
                : {})}
              className={cn(
                composerFieldClass,
                'absolute inset-0 h-full overflow-y-auto [scrollbar-gutter:stable]',
              )}
              style={{ lineHeight: FIELD_LINE_HEIGHT, maxHeight: fieldHeightFor(maxLines), ...(paintEmojiArtwork ? { WebkitTextFillColor: 'transparent' } : {}) }}
              onChange={handleChange}
              onSelect={handleSelect}
              onKeyDown={handleKeyDown}
              onCompositionStart={handleCompositionStart}
              onCompositionEnd={handleCompositionEnd}
              onCopy={handleCopy}
              onCut={handleCut}
              onPaste={handlePaste}
              onBlur={handleBlur}
              onScroll={handleScroll}
            />
          </div>

          <div className={composerActionsClass}>
            {accessoryPanel !== undefined && (
              <button
                type="button"
                aria-label={strings.accessoryPanelLabel}
                aria-expanded={panelOpen}
                aria-controls={`${idBase}-accessory`}
                className={composerAccessoryToggleVariants({ active: panelOpen ? 'true' : 'false' })}
                onMouseDown={(event) => event.preventDefault()}
                onClick={togglePanel}
              >
                <IconSmiley />
              </button>
            )}
            {activePrefixMode !== undefined && (
              <span
                data-rfr-composer-prefix-mode={activePrefixMode.id}
                className={composerAttachmentChipVariants({ status: 'ready', exiting: 'false' })}
              >
                <span aria-hidden="true" className={composerChipIconVariants({ status: 'ready' })}>
                  {activePrefixMode.symbol}
                </span>
                <span className={composerChipNameClass}>{activePrefixMode.label}</span>
                <button
                  type="button"
                  aria-label={strings.leavePrefixModeLabel(activePrefixMode.label)}
                  className={cn(composerChipRemoveClass, composerChipIconVariants({ status: 'ready' }))}
                  onMouseDown={(event) => event.preventDefault()}
                  onClick={() => api.setPrefixMode(null)}
                >
                  <IconRemove />
                </button>
              </span>
            )}
            {leading}
            <div className="flex-1" />
            {state.counter.visible && state.counter.remaining !== null && (
              <div
                aria-live={state.counter.overLimit ? 'polite' : undefined}
                className={cn(
                  composerCounterVariants({
                    overLimit: state.counter.overLimit ? 'true' : 'false',
                  }),
                  'px-2',
                )}
              >
                {strings.counterLabel(state.counter.remaining)}
              </div>
            )}
            {trailing}
            {primaryAction ? primaryAction(primaryContext) : defaultPrimaryAction}
          </div>

          {/* Inline expression panel — docked in the composer's own stack so the
              field and the message in progress stay fully visible. Never a
              floating portal over the text. */}
          {accessoryPanel !== undefined && panelOpen && (
            <div id={`${idBase}-accessory`} className={composerAccessoryPanelClass}>
              {accessoryPanel}
            </div>
          )}
        </div>

        <div aria-live="polite" className="sr-only">
          {!menuOpen
            ? ''
            : state.suggestion.loading && items.length === 0
              ? strings.loadingLabel
              : state.suggestion.error !== null
                ? strings.errorLabel
                : items.length === 0
                  ? strings.noMatchesLabel(state.activeTrigger?.query ?? '')
                  : strings.resultsAnnouncement(items.length)}
        </div>
      </div>
    )
  },
)
