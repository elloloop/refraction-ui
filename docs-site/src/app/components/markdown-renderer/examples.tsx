'use client'
import { useEffect, useRef, useState } from 'react'
import { enhanceUnicodeEmojiDisplay } from '@refraction-ui/react-emoji-picker'
import { Button } from '@refraction-ui/react-button'
import { MarkdownRenderer } from '@refraction-ui/react-markdown-renderer'
import { siteFolder } from '../site-files'
interface MarkdownRendererExamplesProps { section: 'basic' | 'sizes' | 'message' | 'unicode' }
const sampleMarkdown = `# The night train to Lisbon

It leaves at 21:34 and arrives **after breakfast**. Between the two there are *eleven hours* with nothing to do, which is the point.

## What to pack

- A warm layer: the heating stops at midnight
- Something to read that you can finish in [one night](#sizes)
- Bread, cheese and a knife that folds

> The best seat is on the left. The sea comes into view a little after six.

## Before you book

1. Check that your cabin has a window.
2. Keep the code they send you, such as \`LX-2134\`.
3. Ask for what you need:
   - [x] a lower bed
   - [ ] breakfast before six

| Cabin | Beds | Price |
| :--- | :---: | ---: |
| Shared | 4 | 39 € |
| Own | 2 | 112 € |

\`\`\`sh
trains book lisbon --cabin=window --alarm=05:50
\`\`\`
`
const message = `The 21:34 is **late** again.
They say 22:10.
Here is the board: ![The board at platform 4](/board.png)`
const sizes = [
  { size: 'sm', name: 'Small' },
  { size: 'default', name: 'Default' },
  { size: 'lg', name: 'Large' },
] as const
const shortMarkdown = `### Change of platform

The 21:34 leaves from **platform 4** tonight. See [the station map](#sizes).`
export function MarkdownRendererExamples({ section }: MarkdownRendererExamplesProps) {
  const [updated, setUpdated] = useState(false)
  const [artwork, setArtwork] = useState(true)
  if (section === 'unicode') {
    const content = updated ? 'Updated 👩‍💻 🇯🇵 2️⃣ · `code 🔥`' : 'Message **🔥 ❤️‍🔥 👨‍👩‍👧‍👦 🇬🇧 1️⃣** · fallback 👍🏽 ✈︎\n\n[Link 🔥](https://example.com/path?emoji=🔥) and `code 🔥`\n\n```txt\nraw 🔥 👨‍👩‍👧‍👦\n```'
    return <div className="rounded-xl border border-border bg-card p-8 space-y-4">
      <div className="flex flex-wrap gap-3">
        <Button onClick={() => setUpdated(true)}>Update Unicode message</Button>
        <Button variant="outline" aria-pressed={artwork} onClick={() => setArtwork(value => !value)}>Toggle message artwork</Button>
      </div>
      <section className="space-y-3">
        <h3 className="text-sm font-medium text-muted-foreground">As your device draws them</h3>
        <div data-testid="unicode-message-before"><MarkdownRenderer content={content} emojiArtwork={false} /></div>
      </section>
      <section className="space-y-3">
        <h3 className="text-sm font-medium text-muted-foreground">{artwork ? 'As pictures' : 'As pictures, turned off'}</h3>
        <div data-testid="unicode-message-after"><MarkdownRenderer content={content} emojiArtwork={artwork} twemojiBaseUrl={siteFolder('emoji')} /></div>
      </section>
      <details className="rounded-lg border border-border p-4">
        <summary className="cursor-pointer font-medium focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-4">Advanced: code and editor compatibility</summary>
        <p className="my-3 text-sm text-muted-foreground">Only text that is read gets pictures. The address of a link, code, fields that can be edited and text in an SVG keep their characters.</p>
        <SharedDisplayExample />
      </details>
    </div>
  }
  if (section === 'basic') {
    return (
      <div className="rounded-xl border border-border bg-card p-6 sm:p-10">
        <div className="mx-auto max-w-lg">
          <MarkdownRenderer content={sampleMarkdown} />
        </div>
      </div>
    )
  }
  if (section === 'message') {
    return (
      <div className="rounded-xl border border-border bg-card p-6 sm:p-10">
        <div className="mx-auto max-w-lg">
          <MarkdownRenderer size="sm" content={message} lineBreaks images={false} />
        </div>
      </div>
    )
  }
  if (section === 'sizes') {
    return (
      <div className="divide-y divide-border rounded-xl border border-border bg-card px-6 sm:px-8">
        {sizes.map(({ size, name }) => (
          <div key={size} className="grid gap-2 py-6 sm:grid-cols-[6rem_minmax(0,1fr)]">
            <p className="text-sm text-muted-foreground">{name}</p>
            <MarkdownRenderer size={size} content={shortMarkdown} />
          </div>
        ))}
      </div>
    )
  }
  return null
}


function SharedDisplayExample() {
  const ref = useRef<HTMLDivElement>(null)
  useEffect(() => {
    if (!ref.current) return
    enhanceUnicodeEmojiDisplay(ref.current, siteFolder('emoji'))
    enhanceUnicodeEmojiDisplay(ref.current, siteFolder('emoji'))
  }, [])
  return <div ref={ref} data-testid="unicode-shared-display" className="space-y-3 text-sm">
    <p>Message 🔥 👨‍👩‍👧‍👦 🇬🇧 1️⃣ 👍🏽 ✈︎</p>
    <div className="flex flex-wrap items-center gap-4">
      <a href="https://example.com/🔥" className="text-primary-text underline underline-offset-4">Link 🔥</a>
      <code className="rounded-sm bg-muted px-1.5 py-0.5">code 🔥</code>
      <svg width="80" height="24" className="fill-current"><text y="18">SVG 🔥</text></svg>
    </div>
    <pre className="rounded-md bg-muted p-3">raw 🔥</pre>
    <div contentEditable suppressContentEditableWarning role="textbox" aria-label="Text that can be edited" className="rounded-md border border-input px-3 py-2">edit 🔥</div>
    <textarea defaultValue="draft 🔥" aria-label="Draft" className="block w-full rounded-md border border-input bg-background px-3 py-2" />
  </div>
}
