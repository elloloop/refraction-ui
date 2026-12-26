import type { AccessibilityProps } from '@refraction-ui/shared'

export interface ComponentDef {
  type: string
  pattern: RegExp
  props: Record<string, string>
}

export interface MarkdownRendererProps {
  content: string
  components?: Record<string, ComponentDef>
  linkResolver?: (url: string) => string
  /** Gives each heading an id made of its text, so that links can lead to it. */
  headingIds?: boolean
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
 * Escape HTML entities to prevent injection in non-code contexts.
 */
function escapeHtml(text: string): string {
  return text
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;')
}

/** The text a reader sees in a piece of HTML made by `parseInline`. */
function textOf(html: string): string {
  return html
    .split(/<[^>]*>/)
    .join('')
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .replace(/&quot;/g, '"')
    .replace(/&#39;/g, "'")
    .replace(/&amp;/g, '&')
}

/**
 * Parse inline markdown elements: bold, italic, code, links.
 */
function parseInline(text: string, linkResolver?: (url: string) => string): string {
  let result = escapeHtml(text)

  // Inline code (backticks) — must come before bold/italic to avoid conflicts
  result = result.replace(/`([^`]+)`/g, '<code>$1</code>')

  // Bold (**text** or __text__)
  result = result.replace(/\*\*([^*]+)\*\*/g, '<strong>$1</strong>')
  result = result.replace(/__([^_]+)__/g, '<strong>$1</strong>')

  // Italic (*text* or _text_)
  result = result.replace(/\*([^*]+)\*/g, '<em>$1</em>')
  result = result.replace(/_([^_]+)_/g, '<em>$1</em>')

  // Links [text](url) — reject javascript: URLs for XSS safety
  result = result.replace(/\[([^\]]+)\]\(([^)]+)\)/g, (_match, text, url) => {
    if (/^\s*javascript\s*:/i.test(url)) {
      return text
    }
    const resolvedUrl = linkResolver ? linkResolver(url) : url
    return `<a href="${resolvedUrl}">${text}</a>`
  })

  return result
}

// Consume each whitespace run once; never split it between regex groups.
function markerBody(line: string, markerEnd: number): string | null {
  const separator = line[markerEnd]
  if (separator === undefined || separator.trim() !== '') return null
  const body = line.slice(markerEnd).trimStart()
  return body.length > 0 ? body : null
}

function heading(line: string): { level: number; text: string } | null {
  let level = 0
  while (level < line.length && line[level] === '#') level++
  if (level < 1 || level > 6) return null
  const text = markerBody(line, level)
  return text === null ? null : { level, text }
}

function unorderedItem(line: string): string | null {
  const trimmed = line.trimStart()
  if (!trimmed || !'-*+'.includes(trimmed[0])) return null
  return markerBody(trimmed, 1)
}

function orderedItem(line: string): string | null {
  const trimmed = line.trimStart()
  let digits = 0
  while (digits < trimmed.length && trimmed[digits] >= '0' && trimmed[digits] <= '9') digits++
  if (digits === 0 || trimmed[digits] !== '.') return null
  return markerBody(trimmed, digits + 1)
}

function horizontalRule(line: string): boolean {
  const markers = line.replace(/\s/g, '')
  return markers.length >= 3 && [...markers].every(character => '-*_'.includes(character))
}

/**
 * Parse a full markdown string into HTML.
 * Handles: headings, bold, italic, links, code (inline & block),
 * lists (unordered & ordered), blockquotes, horizontal rules.
 */
function parseMarkdown(content: string, linkResolver?: (url: string) => string, headingIds = false): string {
  const lines = content.split('\n')
  const outputLines: string[] = []
  let inCodeBlock = false
  let codeBlockContent: string[] = []
  let codeBlockLang = ''
  let inList: 'ul' | 'ol' | null = null
  let inBlockquote = false
  const usedIds = new Set<string>()

  /** The id `parseHeadings` of the table of contents makes too, with a number after it for a text that comes again. */
  function idAttribute(headingHtml: string): string {
    const slug = textOf(headingHtml).toLowerCase().replace(/\s+/g, '-')
    let id = slug
    for (let again = 1; usedIds.has(id); again++) id = `${slug}-${again}`
    usedIds.add(id)
    return ` id="${escapeHtml(id)}"`
  }

  function closeList() {
    if (inList) {
      outputLines.push(inList === 'ul' ? '</ul>' : '</ol>')
      inList = null
    }
  }

  function closeBlockquote() {
    if (inBlockquote) {
      outputLines.push('</blockquote>')
      inBlockquote = false
    }
  }

  for (let i = 0; i < lines.length; i++) {
    const line = lines[i]

    // Code blocks (fenced with ```)
    if (line.trimStart().startsWith('```')) {
      if (inCodeBlock) {
        // Closing code block
        outputLines.push(`<pre><code${codeBlockLang ? ` class="language-${escapeHtml(codeBlockLang)}"` : ''}>${escapeHtml(codeBlockContent.join('\n'))}</code></pre>`)
        codeBlockContent = []
        codeBlockLang = ''
        inCodeBlock = false
      } else {
        // Opening code block
        closeList()
        closeBlockquote()
        inCodeBlock = true
        codeBlockLang = line.trimStart().slice(3).trim()
      }
      continue
    }

    if (inCodeBlock) {
      codeBlockContent.push(line)
      continue
    }

    // Horizontal rule (--- or ___ or ***)
    if (horizontalRule(line)) {
      closeList()
      closeBlockquote()
      outputLines.push('<hr />')
      continue
    }

    // Headings (# through ######)
    const headingMatch = heading(line)
    if (headingMatch) {
      closeList()
      closeBlockquote()
      const level = headingMatch.level
      const text = parseInline(headingMatch.text, linkResolver)
      outputLines.push(`<h${level}${headingIds ? idAttribute(text) : ''}>${text}</h${level}>`)
      continue
    }

    // Blockquotes (> text)
    const blockquoteMatch = line.match(/^>\s?(.*)$/)
    if (blockquoteMatch) {
      closeList()
      if (!inBlockquote) {
        inBlockquote = true
        outputLines.push('<blockquote>')
      }
      const text = blockquoteMatch[1].trim()
      if (text) {
        outputLines.push(`<p>${parseInline(text, linkResolver)}</p>`)
      }
      continue
    } else if (inBlockquote) {
      closeBlockquote()
    }

    // Unordered list items (- or * at start)
    const ulMatch = unorderedItem(line)
    if (ulMatch) {
      closeBlockquote()
      if (inList !== 'ul') {
        closeList()
        inList = 'ul'
        outputLines.push('<ul>')
      }
      outputLines.push(`<li>${parseInline(ulMatch, linkResolver)}</li>`)
      continue
    }

    // Ordered list items (1. 2. etc.)
    const olMatch = orderedItem(line)
    if (olMatch) {
      closeBlockquote()
      if (inList !== 'ol') {
        closeList()
        inList = 'ol'
        outputLines.push('<ol>')
      }
      outputLines.push(`<li>${parseInline(olMatch, linkResolver)}</li>`)
      continue
    }

    // If we were in a list and hit a non-list line, close the list
    if (inList) {
      closeList()
    }

    // Empty line
    if (line.trim() === '') {
      continue
    }

    // Regular paragraph
    outputLines.push(`<p>${parseInline(line, linkResolver)}</p>`)
  }

  // Close any open blocks
  if (inCodeBlock) {
    outputLines.push(`<pre><code${codeBlockLang ? ` class="language-${escapeHtml(codeBlockLang)}"` : ''}>${escapeHtml(codeBlockContent.join('\n'))}</code></pre>`)
  }
  closeList()
  closeBlockquote()

  return outputLines.join('\n')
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
  const { content, components, linkResolver, headingIds } = props

  const html = parseMarkdown(content, linkResolver, headingIds)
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
function strip(html: string, pattern: RegExp): string {
  let before: string
  do {
    before = html
    html = html.replace(pattern, '')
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
    // on* event handler attributes. One space in front is enough to find one, and
    // keeps a long run of spaces from being read again from each of them.
    sanitized = strip(sanitized, /\son\w+\s*=\s*(?:"[^"]*"|'[^']*'|[^\s>]+)/gi)
    // javascript: URLs in href and src attributes
    sanitized = sanitized.replace(/(href|src)\s*=\s*(?:["']\s*)?javascript\s*:[^"'>]*/gi, '$1=""')
  } while (sanitized !== before)

  return sanitized
}
