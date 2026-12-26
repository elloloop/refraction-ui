export { useConversation, type UseConversationResult } from './use-conversation.js'
export { Chat, type ChatProps } from './chat.js'
export { MessageList, type MessageListItem, type MessageListProps } from './message-list.js'
export { Composer, type ComposerProps, type SlashCommand, type Mention } from './composer.js'

// Re-export core store, selectors, and types for convenience
export {
  createConversation,
  findMessage,
  rootIdOf,
  selectRoots,
  selectReplies,
  selectThreadMessages,
  getReplyCount,
  selectMainTimeline,
  selectTimelineFromState,
  getQuoteSnippet,
  conversationTokens,
  type ChatAuthor,
  type ChatRole,
  type MessageStatus,
  type ThreadingMode,
  // MessageReaction / MessageAttachment are surfaced by react-thread-view in the
  // meta; re-exporting them here too would collide on `export *`.
  type ChatMessage,
  type Conversation,
  type SendContext,
  type TransportChunk,
  type ChatTransport,
  type ConversationState,
  type ConversationConfig,
  type SendOptions,
  type ConversationAPI,
  conversationActionVariants,
  conversationActionsVariants,
  conversationButtonVariants,
  conversationEntryButtonVariants,
  conversationIconButtonVariants,
  conversationLineAvatarVariants,
  conversationLinePartVariants,
  conversationLineVariants,
  conversationMenuHintVariants,
  conversationMenuIconVariants,
  conversationMenuItemVariants,
  conversationMessageHeaderVariants,
  conversationMessageVariants,
  conversationModeOptionVariants,
  conversationOwnColumnVariants,
} from '@refraction-ui/conversation'
