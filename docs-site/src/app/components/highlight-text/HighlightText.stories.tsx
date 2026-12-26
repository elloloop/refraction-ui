import type * as React from 'react'
import { HighlightText } from '@refraction-ui/react-highlight-text'
import { HighlightTextExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Data Display/HighlightText' }
export default meta

export const Search = { render: () => <HighlightTextExamples section="search" /> }
export const Diacritics = { render: () => <HighlightTextExamples section="diacritics" /> }
export const WholeWord = { render: () => <HighlightTextExamples section="whole-word" /> }
export const Ranges = { render: () => <HighlightTextExamples section="ranges" /> }

const sentence =
  'The harbour opens at dawn, and the harbour master counts the boats that leave the harbour before the harbour bell.'

/** On every surface a match lies on, in every size, across lines, and with nothing to mark. */
export const Everything = {
  render: () => (
    <div className="grid gap-6 text-sm text-foreground sm:grid-cols-2">
      <ul className="overflow-hidden rounded-lg border border-border bg-popover text-popover-foreground">
        <li className="px-3 py-2"><HighlightText text="Open recent project" query="re" /></li>
        <li className="bg-accent px-3 py-2 text-accent-foreground"><HighlightText text="Reopen closed editor" query="re" /></li>
        <li className="bg-muted px-3 py-2 text-muted-foreground"><HighlightText text="Create new file" query="re" /></li>
        <li className="bg-primary px-3 py-2 text-primary-foreground"><HighlightText text="Restart the server" query="re" /></li>
        <li className="px-3 py-2"><HighlightText text="Close window" query="re" /></li>
      </ul>
      <div className="grid content-start gap-3">
        <p className="text-2xl font-semibold tracking-tight"><HighlightText text="Harbour lights" query="harbour" /></p>
        <p className="text-xs text-muted-foreground"><HighlightText text="Last seen in the harbour" query="harbour" /></p>
        <p className="max-w-48"><HighlightText text={sentence} query={['harbour master counts', 'before']} /></p>
      </div>
    </div>
  ),
}

/** A brand's own matches, from custom properties alone. */
export const Branded = {
  render: () => (
    <div className="grid max-w-lg gap-3 text-sm text-foreground">
      <p
        style={{
          '--rfr-highlight-text-bg': 'hsl(var(--warning) / 0.35)',
          '--rfr-highlight-text-fg': 'hsl(var(--foreground))',
          '--rfr-highlight-text-radius': '0.25em',
        } as React.CSSProperties}
      >
        <HighlightText text={sentence} query="harbour" />
      </p>
      <p
        style={{
          '--rfr-highlight-text-bg': 'transparent',
          '--rfr-highlight-text-fg': 'hsl(var(--primary-text))',
          '--rfr-highlight-text-font-weight': '700',
        } as React.CSSProperties}
      >
        <HighlightText text={sentence} query="harbour" />
      </p>
      <p
        style={{
          '--rfr-highlight-text-bg': 'hsl(var(--foreground))',
          '--rfr-highlight-text-fg': 'hsl(var(--background))',
          '--rfr-highlight-text-font-weight': 'inherit',
          '--rfr-highlight-text-radius': '0px',
          '--rfr-highlight-text-spread': '2px',
        } as React.CSSProperties}
      >
        <HighlightText text={sentence} query="harbour" />
      </p>
    </div>
  ),
}
