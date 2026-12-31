'use client'

import { useState, useCallback, useMemo } from 'react'
import Link from 'next/link'
import { Button } from '@refraction-ui/react-button'
import { Input } from '@refraction-ui/react-input'
import { ADVANCED_VARIABLE_COUNT, SIMPLE_VARIABLE_COUNT } from '../complete-template'
import { buildThemePrompt, type PromptMode } from '../theme-prompt'

// ---------------------------------------------------------------------------
// Mode Toggle component
// ---------------------------------------------------------------------------

function ModeToggle({ mode, onChange }: { mode: PromptMode; onChange: (m: PromptMode) => void }) {
  return (
    <div className="inline-flex rounded-lg border border-border bg-muted/50 p-0.5">
      <button
        onClick={() => onChange('simple')}
        className={`px-4 py-1.5 text-sm font-medium rounded-md transition-colors ${
          mode === 'simple'
            ? 'bg-background text-foreground shadow-sm'
            : 'text-muted-foreground hover:text-foreground'
        }`}
      >
        Simple
      </button>
      <button
        onClick={() => onChange('advanced')}
        className={`px-4 py-1.5 text-sm font-medium rounded-md transition-colors ${
          mode === 'advanced'
            ? 'bg-background text-foreground shadow-sm'
            : 'text-muted-foreground hover:text-foreground'
        }`}
      >
        Advanced
      </button>
    </div>
  )
}

// ---------------------------------------------------------------------------
// Page
// ---------------------------------------------------------------------------

export default function GenerateThemePage() {
  const [mode, setMode] = useState<PromptMode>('simple')
  const [brandDescription, setBrandDescription] = useState('')
  const [copied, setCopied] = useState(false)

  const fullPrompt = useMemo(() => buildThemePrompt(mode, brandDescription), [mode, brandDescription])

  const handleCopy = useCallback(() => {
    navigator.clipboard.writeText(fullPrompt).then(() => {
      setCopied(true)
      setTimeout(() => setCopied(false), 2000)
    })
  }, [fullPrompt])

  return (
    <div className="space-y-10">
      {/* Header */}
      <div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Generate Your Brand Theme</h1>
        <p className="mt-2 text-lg text-muted-foreground">
          Use an LLM to generate a complete theme config for your brand. Follow the steps below, then paste the
          result into the{' '}
          <Link href="/theme/editor" className="text-primary underline underline-offset-4 hover:text-primary/80">
            Config Editor
          </Link>{' '}
          to see it live.
        </p>
      </div>

      {/* Mode toggle */}
      <div className="flex items-center gap-4">
        <ModeToggle mode={mode} onChange={setMode} />
        <span className="text-sm text-muted-foreground">
          {mode === 'simple'
            ? `Colors, fonts and radius: ${SIMPLE_VARIABLE_COUNT} variables, with dark mode`
            : `Everything a theme can set: ${ADVANCED_VARIABLE_COUNT} variables, with dark mode`}
        </span>
      </div>

      {/* Workflow steps */}
      <div className="grid gap-4 sm:grid-cols-5">
        {[
          { step: '1', title: 'Describe', desc: 'Type your brand description below' },
          { step: '2', title: 'Copy', desc: 'Copy the complete prompt' },
          { step: '3', title: 'Paste', desc: 'Paste into ChatGPT or Claude' },
          { step: '4', title: 'Get CSS', desc: 'The LLM returns complete CSS' },
          { step: '5', title: 'Apply', desc: 'Paste CSS into Config Editor' },
        ].map((item) => (
          <div
            key={item.step}
            className="rounded-lg border border-border bg-card p-4 text-center space-y-1"
          >
            <div className="mx-auto h-8 w-8 rounded-full bg-primary flex items-center justify-center">
              <span className="text-primary-foreground text-sm font-bold">{item.step}</span>
            </div>
            <p className="text-sm font-semibold text-foreground">{item.title}</p>
            <p className="text-xs text-muted-foreground">{item.desc}</p>
          </div>
        ))}
      </div>

      {/* Brand description input */}
      <div className="space-y-3">
        <label className="text-sm font-medium text-foreground" htmlFor="brand-input">
          Your Brand Description
        </label>
        <Input
          id="brand-input"
          value={brandDescription}
          onChange={(e: React.ChangeEvent<HTMLInputElement>) => setBrandDescription(e.target.value)}
          placeholder='e.g., "a luxury hotel booking platform with warm, inviting aesthetics"'
          className="max-w-2xl"
        />
        <p className="text-xs text-muted-foreground">
          Type your brand description here and it will be automatically inserted into the prompt below.
          Leave blank to use the placeholder text.
        </p>
      </div>

      {/* The copyable prompt */}
      <div className="space-y-3">
        <div className="flex items-center justify-between">
          <h2 className="text-lg font-semibold text-foreground">Complete Prompt</h2>
          <Button onClick={handleCopy} variant={copied ? 'secondary' : 'default'}>
            {copied ? 'Copied!' : 'Copy Complete Prompt'}
          </Button>
        </div>

        <div className="rounded-lg border border-border bg-card overflow-hidden">
          <div className="flex items-center justify-between border-b border-border bg-muted/30 px-4 py-2">
            <span className="text-xs font-mono text-muted-foreground">prompt ({mode} mode)</span>
            <Button size="xs" variant="ghost" onClick={handleCopy}>
              {copied ? 'Copied!' : 'Copy'}
            </Button>
          </div>
          <pre className="overflow-x-auto p-4 max-h-[700px] overflow-y-auto">
            <code className="text-sm font-mono text-foreground leading-relaxed whitespace-pre-wrap break-words">
              {fullPrompt}
            </code>
          </pre>
        </div>
      </div>

      {/* Next step CTA */}
      <div className="rounded-lg border border-border bg-accent/30 p-6 flex flex-col sm:flex-row items-start sm:items-center gap-4">
        <div className="flex-1">
          <h3 className="font-semibold text-foreground">Got your CSS back?</h3>
          <p className="text-sm text-muted-foreground mt-1">
            Head to the Config Editor, paste the CSS output from the LLM, and click &quot;Apply&quot; to see
            your brand theme come to life on every component.
          </p>
        </div>
        <Link href="/theme/editor">
          <Button>Open Config Editor</Button>
        </Link>
      </div>
    </div>
  )
}
