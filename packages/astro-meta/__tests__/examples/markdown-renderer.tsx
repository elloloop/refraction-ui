import { MarkdownRenderer } from '@refraction-ui/react-markdown-renderer'
import type { Pair } from '../to-astro'

const drawn = <MarkdownRenderer content="Shipped **🔥** with `code 🔥`" emojiArtwork twemojiBaseUrl="/emoji" />

const everything = `Title
===

A paragraph over
two lines with [a link](/a), <https://example.com> and ~~struck~~ text.

1. One
   - [x] done
   - [ ] open

> A quote

| Place | Metres |
| --- | ---: |
| Oban | 4.2 |

![A boat](/boat.png)

\`\`\`js
return 1
\`\`\`
`

export const everyBlock = <MarkdownRenderer content={everything} headingIds />
export const asAMessage = <MarkdownRenderer content={'one\ntwo ![a boat](/boat.png)'} lineBreaks images={false} size="sm" />

/** A script puts the pictures in, which the sweep has none of for Astro. */
export const emoji: Pair = { react: drawn, astro: drawn, except: 'strong' }
