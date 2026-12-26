/**
 * The start of a message in plain words, for a quote of one line: marks of
 * markdown and line breaks would only be noise there.
 */
export function getQuoteSnippet(content: string, max = 80): string {
  const words = content
    .replace(/^ *(?:`{3,}|~{3,}).*$/gm, ' ')
    .replace(/!?\[([^\]]*)\]\([^)]*\)/g, '$1')
    .replace(/^\s*(?:#{1,6}|>|[-*+]|\d+\.)\s+/gm, '')
    .replace(/\*\*|~~|`/g, '')
    .replace(/\s+/g, ' ')
    .trim()
  // By character, so that an emoji at the end is not cut in half.
  const characters = Array.from(words)
  return characters.length > max ? `${characters.slice(0, max).join('').trimEnd()}…` : words
}
