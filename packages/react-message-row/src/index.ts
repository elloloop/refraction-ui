export { MessageRow, type MessageRowProps, type MessageRowAction } from './message-row.js'

// Headless constants consumers may want to align with (e.g. their own long-press UI).
export {
  MESSAGE_ROW_LONG_PRESS_DELAY_MS,
  MESSAGE_ROW_DEFAULT_MAX_INLINE_ACTIONS,
  MESSAGE_ROW_DEFAULT_TOMBSTONE_TEXT,
  messageRowTokens,
  messageRowVariants,
  messageRowHighlightVariants,
  messageRowGutterTimeVariants,
  messageRowMenuItemVariants,
  messageRowToolbarVariants,
} from '@refraction-ui/message-row'
