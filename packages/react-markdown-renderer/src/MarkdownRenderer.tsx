import * as React from 'react'
import { enhanceUnicodeEmojiDisplay } from '@refraction-ui/emoji-picker'
import {
  createMarkdownRenderer,
  sanitizeMarkdownHtml,
  proseVariants,
  type MarkdownRendererProps as CoreProps,
  type ComponentDef,
} from '@refraction-ui/markdown-renderer'
import { cn } from '@refraction-ui/shared'

export type { ComponentDef }

export interface MarkdownRendererProps
  extends Omit<React.HTMLAttributes<HTMLDivElement>, 'content' | 'children' | 'dangerouslySetInnerHTML'> {
  /** The Markdown. HTML in it is shown as it was written. */
  content: string
  components?: Record<string, ComponentDef>
  /** Changes the address of each link, for example to a page of your own site. */
  linkResolver?: (url: string) => string
  /** Gives each heading an id made of its text, so that links and a `TableOfContents` can lead to it. */
  headingIds?: boolean
  /**
   * Starts a new line for each one in the text, as in a chat message. Without
   * it, lines that follow each other are one paragraph.
   */
  lineBreaks?: boolean
  /** Whether pictures are shown. Else each is a link of its description. */
  images?: boolean
  /**
   * Says which pictures are shown, by their address as it was written, which may
   * be relative. Any other is a link of its description, and is not loaded.
   */
  allowImage?: (url: string) => boolean
  /** The size of the text, and of everything that follows it. */
  size?: 'sm' | 'default' | 'lg'
  /** Draws emoji as pictures, the same on every device. */
  emojiArtwork?: boolean
  /** The folder the pictures of emoji come from. */
  twemojiBaseUrl?: string
}

/**
 * MarkdownRenderer component — renders markdown content as sanitized HTML.
 *
 * Uses the headless @refraction-ui/markdown-renderer core for parsing, which
 * also colours blocks of code in the common languages.
 * XSS sanitization is applied before rendering via dangerouslySetInnerHTML.
 */
export const MarkdownRenderer = React.forwardRef<HTMLDivElement, MarkdownRendererProps>(
  function MarkdownRenderer(
    {
      content,
      components,
      linkResolver,
      headingIds,
      lineBreaks,
      images = true,
      allowImage,
      className,
      size,
      emojiArtwork = false,
      twemojiBaseUrl,
      ...props
    },
    ref,
  ) {
    const coreProps: CoreProps = { content, components, linkResolver, headingIds, lineBreaks, images, allowImage, highlight: true }
    const api = createMarkdownRenderer(coreProps)
    const classes = cn(proseVariants({ size }), className)
    // A block of code scrolls sideways, so the keyboard has to reach it.
    const sanitizedHtml = sanitizeMarkdownHtml(api.html).replaceAll('<pre>', '<pre tabindex="0">')
    // React writes the content again for a new object, even with the same text:
    // that would take away the artwork and what the reader has selected.
    const html = React.useMemo(() => ({ __html: sanitizedHtml }), [sanitizedHtml])

    const ownRef = React.useRef<HTMLDivElement>(null)
    const setRef = React.useCallback((node: HTMLDivElement | null) => {
      ownRef.current = node
      if (typeof ref === 'function') ref(node)
      else if (ref) ref.current = node
    }, [ref])
    React.useEffect(() => {
      const node = ownRef.current
      if (!node) return
      // Reset from sanitized canonical HTML when content/options change.
      node.innerHTML = sanitizedHtml
      if (emojiArtwork) enhanceUnicodeEmojiDisplay(node, twemojiBaseUrl)
    }, [sanitizedHtml, emojiArtwork, twemojiBaseUrl])

    return (
      <div
        ref={setRef}
        className={classes}
        {...api.ariaProps}
        {...props}
        dangerouslySetInnerHTML={html}
      />
    )
  },
)
