'use client'

import { useId, useState, type CSSProperties } from 'react'
import { VersionSelector } from '@refraction-ui/react-version-selector'
import { OpenList } from './open-list'

interface VersionSelectorExamplesProps {
  section: 'basic' | 'placeholder' | 'states' | 'branded'
}

const versions = [
  { value: '4.2', label: 'v4.2', isLatest: true },
  { value: '4.1', label: 'v4.1' },
  { value: '4.0', label: 'v4.0' },
  { value: '3.9', label: 'v3.9' },
]

const released: Record<string, string> = {
  '4.2': '12 March 2026',
  '4.1': '20 January 2026',
  '4.0': '4 November 2025',
  '3.9': '18 June 2025',
}

const brand = {
  '--rfr-version-selector-radius': '0px',
  '--rfr-version-selector-height': '3rem',
  '--rfr-version-selector-padding-x': '1rem',
  '--rfr-version-selector-border': 'hsl(var(--foreground))',
  '--rfr-version-selector-shadow': 'none',
  '--rfr-version-selector-badge-bg': 'hsl(var(--foreground))',
  '--rfr-version-selector-badge-fg': 'hsl(var(--background))',
  '--rfr-version-selector-badge-radius': '0px',
  '--rfr-menu-radius': '0px',
  '--rfr-menu-border': 'hsl(var(--foreground))',
  '--rfr-menu-shadow': 'none',
} as CSSProperties

const frame = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 sm:p-8'

/** The place it is made for: over the pages of a manual, with a word when they are not of the newest version. */
function Manual() {
  const label = useId()
  const [version, setVersion] = useState('4.2')
  return (
    <div className={frame}>
      <div className="mx-auto max-w-xl space-y-5">
        <div className="flex flex-wrap items-center justify-between gap-3 border-b border-border pb-5">
          <span className="text-base font-semibold text-foreground">Command line manual</span>
          <div className="flex items-center gap-2.5">
            <span id={label} className="text-sm text-muted-foreground">
              Version
            </span>
            <VersionSelector aria-labelledby={label} value={version} onValueChange={setVersion} versions={versions} />
          </div>
        </div>
        <p className="text-sm leading-relaxed text-muted-foreground" aria-live="polite">
          {version === '4.2'
            ? `You are reading about the newest version, released on ${released[version]}.`
            : `Released on ${released[version]}. Version 4.2 is newer, and some commands work differently there.`}
        </p>
      </div>
    </div>
  )
}

/** Every size, disabled, and with a choice missing. */
function States() {
  const error = useId()
  return (
    <div className={`${frame} flex flex-wrap items-start gap-4`}>
      {(['sm', 'default', 'lg'] as const).map((size) => (
        <VersionSelector key={size} size={size} defaultValue="4.2" versions={versions} />
      ))}
      <VersionSelector disabled defaultValue="4.2" versions={versions} />
      <div className="space-y-1.5">
        <VersionSelector aria-invalid aria-describedby={error} versions={versions} />
        <p id={error} className="text-xs text-destructive-text">
          Choose the version you have installed.
        </p>
      </div>
    </div>
  )
}

export function VersionSelectorExamples({ section }: VersionSelectorExamplesProps) {
  if (section === 'basic') return <Manual />

  if (section === 'states') return <States />

  if (section === 'placeholder') {
    return (
      <div className={frame}>
        <VersionSelector aria-label="Version to compare with" placeholder="Compare with…" versions={versions} />
      </div>
    )
  }

  if (section === 'branded') {
    return (
      // The open list is drawn in place, to be seen without a press.
      <div className={frame} style={brand}>
        <div className="flex max-w-56 flex-col gap-1">
          <VersionSelector value="4.2" versions={versions} className="w-full" />
          <OpenList label="Versions" versions={versions} chosen="4.2" highlighted="4.1" />
        </div>
      </div>
    )
  }

  return null
}
