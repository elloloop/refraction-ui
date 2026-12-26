import { describe, expect, it } from 'vitest'
import * as styles from '../src/chat-bubble.styles.js'

const classes = [
  ...Object.values(styles).filter((value) => typeof value === 'string'),
  ...(['true', 'false'] as const).flatMap((outgoing) => [
    styles.chatBubbleVariants({ outgoing }),
    styles.chatBubbleAuthorVariants({ outgoing }),
    styles.chatBubbleFooterVariants({ outgoing }),
    styles.chatBubbleStatusVariants({ outgoing, status: 'read' }),
    styles.chatBubbleStatusVariants({ outgoing, status: 'failed' }),
  ]),
  ...(['true', 'false'] as const).flatMap((filled) => [
    styles.chatAttachmentOpenVariants({ filled }),
    styles.chatAttachmentPlaceholderVariants({ filled }),
    styles.chatAttachmentFileVariants({ filled }),
    styles.chatAttachmentOpenFileVariants({ filled }),
    styles.chatAttachmentIconVariants({ filled }),
    styles.chatAttachmentDetailVariants({ filled }),
    styles.chatAttachmentPlayVariants({ filled }),
  ]),
  styles.chatBubbleEmojiVariants({ count: 1 }),
  styles.chatAttachmentMediaVariants(),
].join(' ')

describe('chatBubbleTokens', () => {
  it.each(Object.entries(styles.chatBubbleTokens.tokens))('%s is read with the fallback it declares', (name, token) => {
    expect(token.variable).toBe(`--rfr-chat-bubble-${name}`)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replace(/ /g, '_')})`)
  })

  it('has the colours of the side it is on', () => {
    expect(styles.chatBubbleVariants({ outgoing: 'true' })).toContain('bg-[var(--rfr-chat-bubble-bg,hsl(var(--primary)))]')
    expect(styles.chatBubbleVariants({ outgoing: 'false' })).toContain('bg-[var(--rfr-chat-bubble-bg,hsl(var(--muted)))]')
  })

  it("has its narrow corner on the writer's side", () => {
    expect(styles.chatBubbleVariants({ outgoing: 'true' })).toContain('rounded-ee-[var(--rfr-chat-bubble-radius-tail,')
    expect(styles.chatBubbleVariants({ outgoing: 'false' })).toContain('rounded-es-[var(--rfr-chat-bubble-radius-tail,')
  })
})
