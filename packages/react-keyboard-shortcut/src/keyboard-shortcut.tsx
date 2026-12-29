import * as React from 'react'
import {
  createKeyboardShortcut,
  formatShortcut,
  getAriaKeyShortcuts,
  getShortcutKeys,
  isMacPlatform,
  isBehindDialog,
  openModalDialogs,
  shortcutBadgeStyles,
  shortcutComboStyles,
  shortcutKeyStyles,
  shortcutSeparatorStyles,
  altHintState,
  globalShortcutRegistry,
  SANE_DEFAULT_SHORTCUT_INFO,
  type ShortcutPlatform,
  type ShortcutRegistrationInfo,
} from '@refraction-ui/keyboard-shortcut'
import { cn } from '@refraction-ui/shared'

export const ShortcutContext = React.createContext<boolean>(false)

export function ShortcutProvider({ children }: { children: React.ReactNode }) {
  const [showHints, setShowHints] = React.useState(altHintState.snapshot)

  React.useEffect(() => {
    altHintState.init()
    return altHintState.subscribe(setShowHints)
  }, [])

  return (
    <ShortcutContext.Provider value={showHints}>
      {children}
    </ShortcutContext.Provider>
  )
}

interface PageShortcut {
  keys: string[]
  onTrigger: () => void
  enabled: boolean
  isReady?: () => boolean
  preventDefault: boolean
}

/**
 * Calls `onTrigger` whenever the keys are pressed together, anywhere on the page.
 * While a modal dialog is open, only what came with that dialog or after it listens.
 */
function usePageShortcut({ keys, onTrigger, enabled, isReady, preventDefault }: PageShortcut) {
  const apiRef = React.useRef(createKeyboardShortcut({ keys, onTrigger, enabled, isReady, preventDefault }))

  // Keep the handler in sync with the latest props
  React.useEffect(() => {
    apiRef.current = createKeyboardShortcut({ keys, onTrigger, enabled, isReady, preventDefault })
  }, [keys, onTrigger, enabled, isReady, preventDefault])

  const listens = enabled && keys.length > 0
  React.useEffect(() => {
    if (!listens) return

    // The dialogs that were there when this began to listen: it is in one of them, or above them all.
    const around = new Set(openModalDialogs(document))
    const handleKeyDown = (e: KeyboardEvent) => {
      if (isBehindDialog(document, around)) return
      apiRef.current.handler(e)
    }

    document.addEventListener('keydown', handleKeyDown)
    return () => document.removeEventListener('keydown', handleKeyDown)
  }, [listens])
}

/**
 * Lists a shortcut in the registry while it is listened for. Apart from the
 * listener, so that a new description lists it again and leaves the listener alone.
 */
function useListedShortcut(
  { keys, onTrigger, enabled }: Pick<PageShortcut, 'keys' | 'onTrigger' | 'enabled'>,
  { description, group }: ShortcutRegistrationInfo,
) {
  const onTriggerRef = React.useRef(onTrigger)
  React.useEffect(() => {
    onTriggerRef.current = onTrigger
  }, [onTrigger])

  const listed = enabled && keys.length > 0
  // The keys by their content: an array written in the markup is a new one on every render.
  const written = JSON.stringify(keys)
  React.useEffect(() => {
    if (!listed) return

    const listedKeys: string[] = JSON.parse(written)
    // What is asked for by name was not typed, so there are no keys to compare.
    const handler = () => onTriggerRef.current()
    globalShortcutRegistry.register(listedKeys, handler, { description, group })
    return () => globalShortcutRegistry.unregister(listedKeys, handler)
  }, [listed, written, description, group])
}

export interface UseShortcutOptions {
  /** The keys in one string, as in `Alt+N`. `Mod` is ⌘ on a Mac and Ctrl elsewhere. */
  shortcut?: string;
  /** In place of `shortcut`: a common action, such as `save`, with its usual keys. */
  action?: string;
  onTrigger: () => void;
  enabled?: boolean;
  /** Asked when the keys are pressed: with `false` they are left to whoever else listens. */
  isReady?: () => boolean;
  preventDefault?: boolean;
  /**
   * What the shortcut does, listed by help screens such as ShortcutsDialog.
   * Defaults to the SANE_DEFAULTS action's description when `action` is set.
   */
  description?: string;
  /** Section the shortcut is listed under. Defaults to the action's group when `action` is set. */
  group?: string;
}

export function useShortcut({
  shortcut,
  action,
  onTrigger,
  enabled = true,
  isReady,
  preventDefault = true,
  description,
  group,
}: UseShortcutOptions) {
  const showHints = React.useContext(ShortcutContext);
  const keys = React.useMemo(() => getShortcutKeys({ shortcut, action }), [shortcut, action]);
  const actionInfo = action ? SANE_DEFAULT_SHORTCUT_INFO[action] : undefined;

  usePageShortcut({ keys, onTrigger, enabled, isReady, preventDefault });
  useListedShortcut(
    { keys, onTrigger, enabled },
    { description: description ?? actionInfo?.description, group: group ?? actionInfo?.group },
  );

  return { keys, showHints };
}

export interface ShortcutHintProps extends Omit<ShortcutBadgeProps, 'keys'> {
  /** The keys in one string, as in `Alt+N`. */
  shortcut?: string;
  /** In place of `shortcut`: a common action, such as `save`, with its usual keys. */
  action?: string;
}

/** The keys at the end of the nearest positioned element, shown inside a `ShortcutProvider` while Alt is held. */
export const ShortcutHint = React.forwardRef<HTMLDivElement, ShortcutHintProps>(
  function ShortcutHint({ shortcut, action, className, platform = true, ...props }, ref) {
  const showHints = React.useContext(ShortcutContext);
  const keys = getShortcutKeys({ shortcut, action });

  if (!showHints || keys.length === 0) return null;

  return (
    <div ref={ref} className={cn("absolute end-2 top-1/2 -translate-y-1/2 pointer-events-none z-10", className)}>
      <ShortcutBadge keys={keys} platform={platform} {...props} />
    </div>
  );
  },
)

export interface ShortcutListenerProps extends ShortcutRegistrationInfo {
  /** Key combination, as in `['Mod', 'K']`. `Mod` is ⌘ on a Mac and Ctrl elsewhere. */
  keys: string[]
  /** Callback when triggered */
  onTrigger: () => void
  /** Whether enabled */
  enabled?: boolean
  /** Prevent default browser behavior */
  preventDefault?: boolean
}

/**
 * Listens for the keys on the whole page and calls `onTrigger` when they are
 * pressed together. It draws nothing. With a `description`, help screens such as
 * ShortcutsDialog list it.
 */
export function ShortcutListener({
  keys,
  onTrigger,
  enabled = true,
  preventDefault = true,
  description,
  group,
}: ShortcutListenerProps) {
  usePageShortcut({ keys, onTrigger, enabled, preventDefault })
  useListedShortcut({ keys, onTrigger, enabled: enabled && !!description }, { description, group })
  return null
}

/** @deprecated Use `ShortcutListenerProps`. */
export type KeyboardShortcutProps = ShortcutListenerProps

/** @deprecated Use `ShortcutListener`, the same component by the name of what it does. */
export const KeyboardShortcut = ShortcutListener

// ---------------------------------------------------------------------------
// ShortcutBadge — visual display of a keyboard shortcut (e.g., Ctrl+K)
// ---------------------------------------------------------------------------

export interface ShortcutBadgeProps {
  /** Key combination to display, as in `['Mod', 'K']` */
  keys: string[]
  /** Whose keyboard: `apple` writes ⌘K, `other` Ctrl+K. The reader's own by default; `false` is `other`. */
  platform?: boolean | ShortcutPlatform
  /**
   * What a screen reader says, such as `Command K`. Without it the badge is a
   * picture beside words that already say it, and a screen reader passes it by.
   */
  semanticLabel?: string
  className?: string
}

/** The platform never changes while the page is open. */
const subscribeToNothing = () => () => {}

/**
 * Whether the reader is at a Mac. No on the server and while React takes over its
 * markup, so the two agree; a Mac gets its own signs right after.
 */
const useIsMac = () => React.useSyncExternalStore(subscribeToNothing, isMacPlatform, () => false)

/** The value of `aria-keyshortcuts` for the control that these keys act on; nothing without keys. */
export function useAriaKeyShortcuts(keys: string[]): string | undefined {
  const mac = useIsMac()
  return keys.length > 0 ? getAriaKeyShortcuts(keys, mac) : undefined
}

/** The keys of a shortcut, as the reader's own keyboard writes them. */
export function ShortcutBadge({ keys, platform = true, semanticLabel, className }: ShortcutBadgeProps) {
  const mac = useIsMac()
  const { badgeAriaProps } = createKeyboardShortcut({ keys, onTrigger: () => {}, enabled: false })

  // A Mac writes a shortcut as one word; elsewhere each key has its own badge.
  const macDisplay = formatShortcut(keys, true)
  const isApple = platform === 'apple' || (platform === true && mac)
  const isMacDisplay = isApple && macDisplay !== formatShortcut(keys, false)

  return React.createElement(
    'kbd',
    {
      ...(semanticLabel ? { role: 'img', 'aria-label': semanticLabel } : badgeAriaProps),
      className: cn(isMacDisplay ? shortcutBadgeStyles : shortcutComboStyles, className),
    },
    isMacDisplay
      ? React.createElement('span', null, macDisplay)
      : keys.map((key, i) =>
          React.createElement(
            React.Fragment,
            { key: i },
            i > 0 && React.createElement('span', { className: shortcutSeparatorStyles }, '+'),
            React.createElement(
              'span',
              { className: shortcutKeyStyles },
              formatShortcut([key], false),
            ),
          ),
        ),
  )
}
