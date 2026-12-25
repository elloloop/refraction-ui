import { MarkdownRenderer } from '@refraction-ui/react-markdown-renderer'
import type { Pair } from '../to-astro'

const drawn = <MarkdownRenderer content="Shipped **🔥** with `code 🔥`" emojiArtwork twemojiBaseUrl="/emoji" />

/** A script puts the pictures in, which the sweep has none of for Astro. */
export const emoji: Pair = { react: drawn, astro: drawn, except: 'strong' }
