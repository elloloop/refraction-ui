import type * as React from 'react'
import { Terminal, type TerminalLine } from '@refraction-ui/react-terminal'
import { TerminalExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Editors & IDE/Terminal' }
export default meta

export const BasicRunOutput = {
  render: () => <TerminalExamples section="basic" />,
}

export const ErrorOutput = {
  render: () => <TerminalExamples section="error" />,
}

export const MixedOutput = {
  render: () => <TerminalExamples section="mixed" />,
}

const run: TerminalLine[] = [
  { kind: 'command', text: 'tide build --season=winter --out=./almanac' },
  { kind: 'stdout', text: 'Reading 214 stations' },
  { kind: 'stdout', text: '' },
  { kind: 'stdout', text: '  station      high    low' },
  { kind: 'stdout', text: '  Oban         05:41   11:58' },
  { kind: 'stdout', text: '  Stornoway    06:20   12:33' },
  { kind: 'stderr', text: 'Lerwick: no reading since 04:10' },
  { kind: 'success', text: 'Built 213 of 214 tables' },
  { kind: 'command', text: 'tide check' },
  { kind: 'info', text: 'Done in 2.4 s' },
]

/** Every kind of line, a command that wraps, one that scrolls, an empty panel, and the dark one on any page. */
export const Everything = {
  render: () => (
    <div className="grid items-start gap-6 lg:grid-cols-2">
      <Terminal lines={run} aria-label="Build" />
      <div className="space-y-6">
        <Terminal
          lines={[
            {
              kind: 'command',
              text: 'tide publish --to=https://example.com/almanac/winter/2031?edition=pocket&paper=thin --quiet',
            },
            { kind: 'stderr', text: 'Refused: https://example.com/almanac/winter/2031?edition=pocket&paper=thin' },
          ]}
          promptSymbol="~/almanac ❯"
          aria-label="Publish"
        />
        <Terminal lines={[]} aria-label="Nothing yet" />
        <Terminal lines={[...run, ...run]} maxHeight="sm" aria-label="Two builds" />
      </div>
      {/* Its colours are those of the dark theme, not of the page. */}
      <div data-brand-colour className="lg:col-span-2">
        <Terminal lines={run.slice(-4)} className="dark" aria-label="Dark" />
      </div>
    </div>
  ),
}

/** A brand's own terminal, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="max-w-lg"
      style={{
        '--rfr-terminal-bg': 'hsl(var(--foreground))',
        '--rfr-terminal-fg': 'hsl(var(--background))',
        '--rfr-terminal-command': 'hsl(var(--background))',
        '--rfr-terminal-command-font-weight': '500',
        '--rfr-terminal-prompt': 'hsl(var(--background) / 0.7)',
        '--rfr-terminal-info': 'hsl(var(--background) / 0.7)',
        '--rfr-terminal-border-width': '0px',
        '--rfr-terminal-radius': '0px',
        '--rfr-terminal-padding-x': '1.5rem',
        '--rfr-terminal-padding-y': '1.25rem',
        '--rfr-terminal-font-size': '0.8125rem',
      } as React.CSSProperties}
    >
      <Terminal lines={run.filter(({ kind }) => kind !== 'stderr' && kind !== 'success')} aria-label="Branded" />
    </div>
  ),
}
