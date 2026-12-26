'use client'

import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { ShortcutProvider } from '@refraction-ui/react-keyboard-shortcut'
import { Glyph } from '../cast'

interface ButtonExamplesProps {
  section: 'variants' | 'sizes' | 'states' | 'shortcut' | 'touch-target'
}

const card = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 sm:p-8'

/** A button above the value it was given. */
function Labelled({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <div className="flex flex-col items-center gap-3">
      <div className="flex h-11 items-center">{children}</div>
      <code className="font-mono text-xs text-muted-foreground">{label}</code>
    </div>
  )
}

const VARIANTS = [
  { variant: 'default', words: 'Save changes' },
  { variant: 'secondary', words: 'Read the guide' },
  { variant: 'outline', words: 'Export' },
  { variant: 'ghost', words: 'Not now' },
  { variant: 'soft', words: 'Add a note' },
  { variant: 'tertiary', words: 'Upgrade' },
  { variant: 'destructive', words: 'Delete project' },
  { variant: 'link', words: 'See all plans' },
] as const

function Invitations() {
  const [sent, setSent] = React.useState(0)
  return (
    <div className="flex flex-wrap items-center gap-4">
      <Button shortcut="Alt+N" onClick={() => setSent(sent + 1)}>
        New invitation
      </Button>
      <span role="status" className="text-sm text-muted-foreground">
        {sent === 1 ? '1 invitation' : `${sent} invitations`}
      </span>
    </div>
  )
}

// For illustration only: outlines the otherwise invisible extended hit area.
const showHitArea = 'after:outline-dashed after:outline-1 after:outline-primary/60'

export function ButtonExamples({ section }: ButtonExamplesProps) {
  if (section === 'variants') {
    return (
      <div className={card}>
        <div className="grid grid-cols-2 gap-x-4 gap-y-8 sm:grid-cols-4">
          {VARIANTS.map(({ variant, words }) => (
            <Labelled key={variant} label={variant}>
              <Button variant={variant}>{words}</Button>
            </Labelled>
          ))}
        </div>
      </div>
    )
  }

  if (section === 'sizes') {
    return (
      <div className={card}>
        <div className="flex flex-wrap items-end justify-center gap-x-6 gap-y-8 sm:justify-start">
          <Labelled label="xs">
            <Button size="xs">Reply</Button>
          </Labelled>
          <Labelled label="sm">
            <Button size="sm">Invite</Button>
          </Labelled>
          <Labelled label="default">
            <Button>Save changes</Button>
          </Labelled>
          <Labelled label="lg">
            <Button size="lg">Get started</Button>
          </Labelled>
          <Labelled label="icon">
            <Button size="icon" aria-label="Search">
              <Glyph name="search" />
            </Button>
          </Labelled>
          <Labelled label="icon-sm">
            <Button size="icon-sm" aria-label="Search">
              <Glyph name="search" />
            </Button>
          </Labelled>
          <Labelled label="icon-xs">
            <Button size="icon-xs" aria-label="Search">
              <Glyph name="search" className="size-3.5" />
            </Button>
          </Labelled>
        </div>
      </div>
    )
  }

  if (section === 'states') {
    return (
      <div className={card}>
        <div className="flex flex-wrap items-center gap-4">
          <Button loading>Save changes</Button>
          <Button variant="destructive" loading loadingLabel="Deleting…">
            Delete project
          </Button>
          <Button variant="outline" size="icon" loading loadingLabel="Downloading…" aria-label="Download">
            <Glyph name="download" />
          </Button>
          <Button disabled>Save changes</Button>
          <Button variant="outline" disabled>
            Sold out
          </Button>
        </div>
      </div>
    )
  }

  if (section === 'shortcut') {
    return (
      <div className={card}>
        <ShortcutProvider>
          <Invitations />
        </ShortcutProvider>
      </div>
    )
  }

  // `touchTarget` grows the clickable area to 44×44 CSS px; the buttons keep
  // their visual size and their place in the layout.
  if (section === 'touch-target') {
    return (
      <figure className={card}>
        <div className="flex flex-wrap items-center gap-10">
          <Labelled label="icon · 40px">
            <Button size="icon" variant="outline" touchTarget aria-label="Favourite" className={showHitArea}>
              <Glyph name="star" />
            </Button>
          </Labelled>
          <Labelled label="icon-sm · 32px">
            <Button size="icon-sm" variant="outline" touchTarget aria-label="Favourite" className={showHitArea}>
              <Glyph name="star" />
            </Button>
          </Labelled>
          <Labelled label="icon-xs · 28px">
            <Button size="icon-xs" variant="outline" touchTarget aria-label="Favourite" className={showHitArea}>
              <Glyph name="star" className="size-3.5" />
            </Button>
          </Labelled>
        </div>
        <figcaption className="mt-6 text-xs text-muted-foreground">
          The dashed line marks the area that takes a tap. It is drawn for this page only.
        </figcaption>
      </figure>
    )
  }

  return null
}
