/** Whose keyboard: Apple's (⌥ ⌘) or any other (Alt, Ctrl). */
export type ShortcutPlatform = 'apple' | 'other'

export interface ShortcutProps {
  /** Key combination, as in `['Mod', 'K']`. `Mod` is ⌘ on a Mac and Ctrl elsewhere. */
  keys: string[]
  /** Callback when the shortcut is triggered */
  onTrigger: () => void
  /** Whether the shortcut is enabled */
  enabled?: boolean
  /** Asked when the keys are pressed: with `false` they are left to whoever else listens. */
  isReady?: () => boolean
  /** Prevent default browser behavior */
  preventDefault?: boolean
}

export interface KeyboardShortcutAPI {
  /** Handle a keyboard event (returns true if it matched) */
  handler(event: KeyboardEvent): boolean
  /** Human-readable display of the shortcut */
  display: string
  /** Platform-aware display (uses command symbol on Mac) */
  platformDisplay: string
  /** Whether the shortcut is currently enabled */
  enabled: boolean
  /** The key combination */
  keys: string[]
  /** ARIA props for a visual shortcut badge */
  badgeAriaProps: Record<string, unknown>
}

const MODIFIER_KEYS = new Set(['Ctrl', 'Alt', 'Shift', 'Meta'])

/** Non-Apple key legends (words such as `Ctrl`/`Alt`, a few glyphs). Exported for Keycap reuse. */
export const KEY_DISPLAY: Readonly<Record<string, string>> = {
  'Ctrl': 'Ctrl',
  'Control': 'Ctrl',
  'Alt': 'Alt',
  'Shift': 'Shift',
  'Meta': 'Win',
  'Cmd': 'Win',
  'Command': 'Win',
  'Enter': '\u21B5',
  'Backspace': '\u232B',
  'Delete': 'Del',
  'Escape': 'Esc',
  'ArrowUp': '\u2191',
  'ArrowDown': '\u2193',
  'ArrowLeft': '\u2190',
  'ArrowRight': '\u2192',
  'Tab': 'Tab',
  ' ': 'Space',
}

/** macOS key glyphs (⌘ ⌥ ⌃ ⇧ …). Exported for Keycap reuse. */
export const MAC_KEY_DISPLAY: Readonly<Record<string, string>> = {
  'Ctrl': '\u2303',
  'Control': '\u2303',
  'Alt': '\u2325',
  'Shift': '\u21E7',
  'Meta': '\u2318',
  'Cmd': '\u2318',
  'Command': '\u2318',
  'Enter': '\u21B5',
  'Backspace': '\u232B',
  'Delete': '\u2326',
  'Escape': '\u238B',
  'ArrowUp': '\u2191',
  'ArrowDown': '\u2193',
  'ArrowLeft': '\u2190',
  'ArrowRight': '\u2192',
  'Tab': '\u21E5',
  ' ': '\u2423',
}

/** Other ways to write a key, in lower case. */
const KEY_ALIASES: Readonly<Record<string, string>> = {
  cmd: 'Meta',
  command: 'Meta',
  meta: 'Meta',
  ctrl: 'Ctrl',
  control: 'Ctrl',
  alt: 'Alt',
  option: 'Alt',
  opt: 'Alt',
  shift: 'Shift',
  enter: 'Enter',
  return: 'Enter',
  backspace: 'Backspace',
  delete: 'Delete',
  del: 'Delete',
  escape: 'Escape',
  esc: 'Escape',
  tab: 'Tab',
  space: ' ',
  arrowup: 'ArrowUp',
  arrowdown: 'ArrowDown',
  arrowleft: 'ArrowLeft',
  arrowright: 'ArrowRight',
}

/**
 * The key that `word` writes. `Cmd` is `Meta` and `Option` is `Alt`; `Mod` is the
 * main modifier of the keyboard, ⌘ on a Mac and Ctrl elsewhere. A letter is its
 * capital, and any other word, such as `Fn`, stays as it is.
 */
export function resolveShortcutKey(word: string, mac: boolean): string {
  if (word === ' ') return ' '
  const trimmed = word.trim()
  const lower = trimmed.toLowerCase()
  if (lower === 'mod') return mac ? 'Meta' : 'Ctrl'
  return KEY_ALIASES[lower] ?? (trimmed.length === 1 ? trimmed.toUpperCase() : trimmed)
}

/** Best-effort Apple-platform detection from `navigator`; `false` when there is no navigator (SSR). */
export function isMac(): boolean {
  if (typeof navigator !== 'undefined') {
    return navigator.platform?.includes('Mac') || navigator.userAgent?.includes('Mac')
  }
  return false
}

/** The keys in one string: `⌘K` with the signs of a Mac, `Ctrl+K` without. */
export function formatShortcut(keys: string[], mac = false): string {
  const displayMap = mac ? MAC_KEY_DISPLAY : KEY_DISPLAY
  return keys
    .map((word) => {
      const key = resolveShortcutKey(word, mac)
      return displayMap[key] ?? key
    })
    .join(mac ? '' : '+')
}

/** What `aria-keyshortcuts` calls a key, where that is not its name here. */
const ARIA_KEYS: Record<string, string> = { Ctrl: 'Control', ' ': 'Space', '+': 'Plus' }

/** The keys as `aria-keyshortcuts` writes them: `['Mod', 'K']` is `Control+K`, and `Meta+K` on a Mac. */
export function getAriaKeyShortcuts(keys: string[], mac = false): string {
  return keys
    .map((word) => {
      const key = resolveShortcutKey(word, mac)
      return ARIA_KEYS[key] ?? key
    })
    .join('+')
}

/** A character without upper and lower case, such as `?`. Where Shift is needed to type it, `event.key` already says so. */
function isSymbol(key: string | undefined): boolean {
  return key?.length === 1 && key !== ' ' && key.toLowerCase() === key.toUpperCase()
}

/** The keys that write, move or take away text in a field, when pressed without Ctrl, Alt or Meta. */
const TEXT_KEYS = new Set(['Enter', 'Tab', 'Backspace', 'Delete', 'Home', 'End', 'ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight'])

/** The presses that one of these listeners has acted on: of two for the same keys the older one acts. */
const handledEvents = new WeakSet<object>()

/**
 * The modal dialogs that are open now. A shortcut of the page is not for what
 * lies behind one of them.
 */
export function openModalDialogs(page: Document): Element[] {
  return Array.from(page.querySelectorAll('[aria-modal="true"]')).filter(
    (dialog) => !dialog.closest('[hidden],[inert],[aria-hidden="true"]'),
  )
}

/**
 * Whether an open modal dialog lies above a listener that began to listen while
 * the dialogs in `around` were open. A listener that stands at `own`, inside a
 * dialog, is not behind that one, also when the dialog was closed then.
 */
export function isBehindDialog(page: Document, around: ReadonlySet<Element>, own?: Node): boolean {
  return openModalDialogs(page).some((dialog) => !around.has(dialog) && !(own && dialog.contains(own)))
}

/** Whether a key pressed on `target` types into it. */
function isTextField(target: EventTarget | null | undefined): boolean {
  const element = target as Partial<HTMLInputElement> | null | undefined
  if (element?.isContentEditable) return true
  if (element?.tagName === 'INPUT') return !/^(button|checkbox|color|file|image|radio|range|reset|submit)$/.test(element.type ?? 'text')
  return element?.tagName === 'TEXTAREA' || element?.tagName === 'SELECT'
}

export function createKeyboardShortcut(props: ShortcutProps): KeyboardShortcutAPI {
  const {
    keys,
    onTrigger,
    enabled: enabledProp = true,
    isReady,
    preventDefault: preventDefaultProp = true,
  } = props

  const mac = isMac()
  const normalizedKeys = keys.map((key) => resolveShortcutKey(key, mac))
  const modifiers = normalizedKeys.filter((k) => MODIFIER_KEYS.has(k))
  const regularKeys = normalizedKeys.filter((k) => !MODIFIER_KEYS.has(k))

  function handler(event: KeyboardEvent): boolean {
    // What a menu, a dialog or an editor has already acted on is not for the page as well
    if (!enabledProp || event.defaultPrevented || handledEvents.has(event)) return false

    // Check modifiers
    const ctrlRequired = modifiers.includes('Ctrl')
    const altRequired = modifiers.includes('Alt')
    const shiftRequired = modifiers.includes('Shift')
    const metaRequired = modifiers.includes('Meta')

    const ctrlMatch = ctrlRequired ? event.ctrlKey : !event.ctrlKey
    const altMatch = altRequired ? event.altKey : !event.altKey
    const shiftMatch = shiftRequired ? event.shiftKey : !event.shiftKey || isSymbol(regularKeys[0])
    const metaMatch = metaRequired ? event.metaKey : !event.metaKey

    if (!ctrlMatch || !altMatch || !shiftMatch || !metaMatch) return false

    // What writes or moves in a text belongs to the field it is pressed in
    const forText = regularKeys[0]?.length === 1 || TEXT_KEYS.has(regularKeys[0])
    if (forText && !ctrlRequired && !altRequired && !metaRequired && isTextField(event.target)) return false

    // Check regular key
    if (regularKeys.length > 0) {
      const eventKey = event.key.length === 1 ? event.key.toUpperCase() : event.key
      const targetKey = regularKeys[0]
      // Option writes another character on a Mac (⌥N is ˜), so the key itself counts there too
      const isPlace = altRequired && (event.code === `Key${targetKey}` || event.code === `Digit${targetKey}`)
      if (eventKey !== targetKey && !isPlace) return false
    }

    if (isReady && !isReady()) return false

    handledEvents.add(event)
    if (preventDefaultProp) {
      event.preventDefault()
    }
    onTrigger()
    return true
  }

  const display = formatShortcut(keys, false)
  const platformDisplay = formatShortcut(keys, mac)

  const badgeAriaProps: Record<string, unknown> = {
    'aria-hidden': true,
    role: 'presentation',
  }

  return {
    handler,
    display,
    platformDisplay,
    enabled: enabledProp,
    keys,
    badgeAriaProps,
  }
}

/** The usual keys of common actions, by the name of the action. */
export const SANE_DEFAULTS: Record<string, string[]> = {
  save: ['Mod', 's'],
  search: ['Mod', 'k'],
  close: ['Escape'],
  submit: ['Mod', 'Enter'],
  undo: ['Mod', 'z'],
  redo: ['Mod', 'Shift', 'z'],
  copy: ['Mod', 'c'],
  paste: ['Mod', 'v'],
  cut: ['Mod', 'x'],
  new: ['Mod', 'n'],
  print: ['Mod', 'p'],
  help: ['?'],
};

/** The keys of a `shortcut` in one string, as in `Alt+N`, or else of a common `action`. None where neither names any. */
export function getShortcutKeys({ shortcut, action }: { shortcut?: string; action?: string }): string[] {
  if (shortcut) return shortcut.split('+').map((key) => key.trim())
  return (action ? SANE_DEFAULTS[action] : undefined) ?? []
}

/** What a registered shortcut does, for help screens such as ShortcutsDialog. */
export interface ShortcutRegistrationInfo {
  /** What the shortcut does ("Save the document"). */
  description?: string
  /** Section the shortcut is listed under ("Editing"). */
  group?: string
}

/** Group names used by SANE_DEFAULT_SHORTCUT_INFO. */
const SANE_DEFAULT_GROUPS = {
  general: 'General',
  editing: 'Editing',
  clipboard: 'Clipboard',
} as const

/** Descriptions and groups for every SANE_DEFAULTS action, keyed by action name. */
export const SANE_DEFAULT_SHORTCUT_INFO: Readonly<Record<string, Required<ShortcutRegistrationInfo>>> = {
  save: { description: 'Save', group: SANE_DEFAULT_GROUPS.general },
  search: { description: 'Search', group: SANE_DEFAULT_GROUPS.general },
  close: { description: 'Close', group: SANE_DEFAULT_GROUPS.general },
  submit: { description: 'Submit', group: SANE_DEFAULT_GROUPS.general },
  new: { description: 'New', group: SANE_DEFAULT_GROUPS.general },
  print: { description: 'Print', group: SANE_DEFAULT_GROUPS.general },
  help: { description: 'Show keyboard shortcuts', group: SANE_DEFAULT_GROUPS.general },
  undo: { description: 'Undo', group: SANE_DEFAULT_GROUPS.editing },
  redo: { description: 'Redo', group: SANE_DEFAULT_GROUPS.editing },
  copy: { description: 'Copy', group: SANE_DEFAULT_GROUPS.clipboard },
  paste: { description: 'Paste', group: SANE_DEFAULT_GROUPS.clipboard },
  cut: { description: 'Cut', group: SANE_DEFAULT_GROUPS.clipboard },
};

/** A shortcut currently held by a ShortcutRegistry, as listed by `getSnapshot()`. */
export interface RegisteredShortcut extends ShortcutRegistrationInfo {
  /** Registry key: the lower-cased keys, sorted and joined with `+`. */
  id: string
  /** The keys as they were registered. */
  keys: readonly string[]
}

interface RegistryEntry {
  keys: readonly string[]
  handler: () => void
  info: ShortcutRegistrationInfo
}

const EMPTY_SNAPSHOT: readonly RegisteredShortcut[] = Object.freeze([])

function registryKey(keys: readonly string[]): string {
  return keys.map(k => k.toLowerCase()).sort().join('+');
}

export class ShortcutRegistry {
  /** By their keys, the oldest first: that one acts, and it is the one listed. */
  private shortcuts: Map<string, RegistryEntry[]> = new Map();
  private listeners: Set<() => void> = new Set();
  private snapshot: readonly RegisteredShortcut[] = EMPTY_SNAPSHOT;

  register(keys: string[], handler: () => void, info: ShortcutRegistrationInfo = {}) {
    const keyStr = registryKey(keys);
    const entries = this.shortcuts.get(keyStr) ?? [];
    if (entries.length > 0) {
      console.warn(`Shortcut ${keyStr} is already registered.`);
    }
    this.shortcuts.set(keyStr, [...entries, { keys: [...keys], handler, info: { ...info } }]);
    this.changed();
  }

  /**
   * Removes the shortcut for `keys` that has this `handler`, so a component
   * unmounting cannot drop the registration of another. Without a `handler`,
   * all of them for those keys go.
   */
  unregister(keys: string[], handler?: () => void) {
    const keyStr = registryKey(keys);
    const entries = this.shortcuts.get(keyStr);
    if (!entries) return;
    const rest = handler ? entries.filter((entry) => entry.handler !== handler) : [];
    if (rest.length === entries.length) return;
    if (rest.length > 0) this.shortcuts.set(keyStr, rest);
    else this.shortcuts.delete(keyStr);
    this.changed();
  }

  /** Calls `listener` whenever a shortcut is registered or unregistered. Returns an unsubscribe function. */
  subscribe = (listener: () => void): (() => void) => {
    this.listeners.add(listener);
    return () => {
      this.listeners.delete(listener);
    };
  };

  /**
   * The registered shortcuts in registration order. The array is immutable and
   * keeps its identity until the registry changes (safe for useSyncExternalStore).
   */
  getSnapshot = (): readonly RegisteredShortcut[] => this.snapshot;

  private changed() {
    this.snapshot = Object.freeze(
      Array.from(this.shortcuts, ([id, [first]]) => ({ id, keys: first.keys, ...first.info })),
    );
    this.listeners.forEach((listener) => listener());
  }
}

export const globalShortcutRegistry = new ShortcutRegistry();

export class AltHintState {
  private showHints = false;
  private listeners: Set<(show: boolean) => void> = new Set();
  private initialized = false;

  init() {
    if (this.initialized || typeof window === 'undefined') return;
    this.initialized = true;

    const handleKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Alt') {
        this.setShowHints(true);
      }
    };

    const handleKeyUp = (e: KeyboardEvent) => {
      if (e.key === 'Alt') {
        this.setShowHints(false);
      }
    };

    const handleBlur = () => {
      this.setShowHints(false);
    };

    window.addEventListener('keydown', handleKeyDown);
    window.addEventListener('keyup', handleKeyUp);
    window.addEventListener('blur', handleBlur);
  }

  private setShowHints(value: boolean) {
    if (this.showHints !== value) {
      this.showHints = value;
      this.listeners.forEach((listener) => listener(value));
    }
  }

  subscribe(listener: (show: boolean) => void) {
    this.listeners.add(listener);
    listener(this.showHints);
    return () => {
      this.listeners.delete(listener);
    };
  }

  get snapshot() {
    return this.showHints;
  }
}

export const altHintState = new AltHintState();

