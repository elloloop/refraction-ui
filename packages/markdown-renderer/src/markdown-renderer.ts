import type { AccessibilityProps } from '@refraction-ui/shared'
import { parseMarkdown } from './parse-blocks.js'

export interface ComponentDef {
  type: string
  pattern: RegExp
  props: Record<string, string>
}

export interface MarkdownRendererProps {
  content: string
  components?: Record<string, ComponentDef>
  /** Changes the address of each link. */
  linkResolver?: (url: string) => string
  /** Gives each heading an id made of its text, so that links can lead to it. */
  headingIds?: boolean
  /**
   * Starts a new line for each one in the text, as in a chat message. Without
   * it, lines that follow each other are one paragraph.
   */
  lineBreaks?: boolean
  /** Whether pictures are shown (default true). Else each is a link of its description. */
  images?: boolean
  /**
   * Says which pictures are shown, by their address as it was written, which may
   * be relative. Any other is a link of its description, and is not loaded.
   */
  allowImage?: (url: string) => boolean
  /** Marks up blocks of code in a language it knows, for the syntax colours. */
  highlight?: boolean
}

export interface MarkdownRendererAPI {
  /** Rendered HTML string */
  html: string
  /** Extracted component slots from custom component definitions */
  components: Array<{ name: string; props: Record<string, string> }>
  /** ARIA attributes for the rendered content container */
  ariaProps: Partial<AccessibilityProps>
}

/**
 * Extract custom component slots from content based on component definitions.
 */
function extractComponents(
  content: string,
  components?: Record<string, ComponentDef>,
): Array<{ name: string; props: Record<string, string> }> {
  if (!components) return []

  const extracted: Array<{ name: string; props: Record<string, string> }> = []

  for (const [name, def] of Object.entries(components)) {
    const matches = Array.from(content.matchAll(def.pattern))
    matches.forEach(() => {
      extracted.push({
        name,
        props: { ...def.props },
      })
    })
  }

  return extracted
}

/**
 * Create a headless markdown renderer.
 *
 * Uses the headless pattern — returns an API object with rendered HTML,
 * extracted component slots, and ARIA props for the container.
 */
export function createMarkdownRenderer(props: MarkdownRendererProps): MarkdownRendererAPI {
  const { content, components, ...options } = props

  const html = parseMarkdown(content, options)
  const extractedComponents = extractComponents(content, components)

  const ariaProps: Partial<AccessibilityProps> = {
    role: 'document',
    'aria-label': 'Rendered markdown content',
  }

  return {
    html,
    components: extractedComponents,
    ariaProps,
  }
}

/**
 * Takes out every match. What is left around one can join into a new one, as in
 * `<scr<script>ipt>`, so it goes on until there is nothing more to take out.
 */
function strip(html: string, pattern: RegExp, keep = ''): string {
  let before: string
  do {
    before = html
    html = html.replace(pattern, keep)
  } while (html !== before)
  return html
}

/**
 * Sanitize HTML to prevent XSS attacks.
 * Strips script tags, on* event attributes, and javascript: URLs.
 */
export function sanitizeMarkdownHtml(html: string): string {
  let sanitized = html
  let before: string

  // One rule can leave behind what another takes out, so they all go round
  // until none of them finds anything.
  do {
    before = sanitized
    // <script> tags and their contents. A browser ends one at `</script foo>` too.
    sanitized = strip(sanitized, /<script\b[^<]*(?:(?!<\/script\b)<[^<]*)*<\/script\b[^>]*>/gi)
    // A <script> tag without its other half
    sanitized = strip(sanitized, /<\/?script\b[^>]*>/gi)
    // on* event handler attributes. A browser starts one after a space, after a
    // slash as in `<svg/onload=…>`, and right after the quote that ends the value
    // before it. One such character in front is enough to find one, and keeps a
    // long run of spaces from being read again from each of them. The quote stays,
    // since it belongs to the value before.
    sanitized = strip(sanitized, /(?:[\s/]|(["']))on\w+\s*=\s*(?:"[^"]*"|'[^']*'|[^\s>]+)?/gi, '$1')
    // javascript: URLs in href and src attributes
    sanitized = sanitized.replace(/(href|src)\s*=\s*(?:["']\s*)?javascript\s*:[^"'>]*/gi, '$1=""')
  } while (sanitized !== before)

  return sanitized
}
