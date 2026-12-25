'use client'

import * as React from 'react'
import { Terminal } from '@refraction-ui/react-terminal'
import type { TerminalLine } from '@refraction-ui/react-terminal'

interface TerminalExamplesProps {
  section: 'basic' | 'error' | 'mixed' | 'long' | 'dark'
}

const basicLines: TerminalLine[] = [
  { id: '1', kind: 'command', text: 'pnpm build' },
  { id: '2', kind: 'stdout', text: 'Reading 214 files' },
  { id: '3', kind: 'success', text: 'Built 12 pages' },
  { id: '4', kind: 'info', text: 'Done in 2.4 s' },
]

const errorLines: TerminalLine[] = [
  { id: '1', kind: 'command', text: 'python test_sort.py' },
  { id: '2', kind: 'stdout', text: 'Running 3 tests' },
  { id: '3', kind: 'stderr', text: 'FAIL  test_descending' },
  { id: '4', kind: 'stderr', text: 'AssertionError: expected [3, 2, 1] but got [1, 2, 3]' },
  { id: '5', kind: 'info', text: '2 of 3 tests passed' },
]

const mixedLines: TerminalLine[] = [
  { id: '1', kind: 'command', text: 'git pull' },
  { id: '2', kind: 'stdout', text: 'Already up to date.' },
  { id: '3', kind: 'command', text: 'pnpm test' },
  { id: '4', kind: 'success', text: 'PASS  order.test.ts' },
  { id: '5', kind: 'success', text: 'PASS  cart.test.ts' },
  { id: '6', kind: 'info', text: '42 tests in 1.8 s' },
]

const stations = ['Aberdeen', 'Brest', 'Cork', 'Dover', 'Galway', 'Holyhead', 'Kirkwall', 'Lerwick', 'Oban', 'Stornoway']

const longLines: TerminalLine[] = [
  { id: 'command', kind: 'command', text: 'tide build --year 2027' },
  ...stations.map((name): TerminalLine => ({ id: name, kind: 'stdout', text: `Built the table of ${name}` })),
  { id: 'success', kind: 'success', text: `Built ${stations.length} tables` },
]

export function TerminalExamples({ section }: TerminalExamplesProps) {
  if (section === 'basic') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <Terminal lines={basicLines} aria-label="Output of a build" />
      </div>
    )
  }

  if (section === 'error') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <Terminal lines={errorLines} aria-label="Output of a failed test" />
      </div>
    )
  }

  if (section === 'mixed') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <Terminal lines={mixedLines} aria-label="Output of two commands" promptSymbol="❯" />
      </div>
    )
  }

  if (section === 'long') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <Terminal lines={longLines} maxHeight="sm" aria-label="Output of a long build" />
      </div>
    )
  }

  if (section === 'dark') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <Terminal lines={basicLines} className="dark" aria-label="Output of a build, always dark" />
      </div>
    )
  }

  return null
}
