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

export interface MarkdownRendererProps {
  content: string
  components?: Record<string, ComponentDef>
  linkResolver?: (url: string) => string
  /** Gives each heading an id made of its text, so that links and a `TableOfContents` can lead to it. */
  headingIds?: boolean
  className?: string
  size?: 'sm' | 'default' | 'lg'
  emojiArtwork?: boolean
  twemojiBaseUrl?: string
}

/**
 * MarkdownRenderer component — renders markdown content as sanitized HTML.
 *
 * Uses the headless @refraction-ui/markdown-renderer core for parsing.
 * XSS sanitization is applied before rendering via dangerouslySetInnerHTML.
 */
export const MarkdownRenderer = React.forwardRef<HTMLDivElement, MarkdownRendererProps>(
  function MarkdownRenderer({ content, components, linkResolver, headingIds, className, size, emojiArtwork = false, twemojiBaseUrl }, ref) {
    const coreProps: CoreProps = { content, components, linkResolver, headingIds }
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
        dangerouslySetInnerHTML={html}
      />
    )
  },
)
