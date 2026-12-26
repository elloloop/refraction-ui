export { default as ShortcutListener } from './ShortcutListener.astro'
export { default as ShortcutBadge } from './ShortcutBadge.astro'

/** @deprecated Use `ShortcutListener`, the same component by the name of what it does. */
export { default as KeyboardShortcut } from './ShortcutListener.astro'

export {
  formatShortcut,
  getAriaKeyShortcuts,
  getShortcutKeys,
  resolveShortcutKey,
  type ShortcutPlatform,
  keyboardShortcutTokens,
  shortcutBadgeStyles,
  shortcutComboStyles,
  shortcutKeyStyles,
  shortcutSeparatorStyles,
} from '@refraction-ui/keyboard-shortcut'
