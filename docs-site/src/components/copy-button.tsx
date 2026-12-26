'use client'

import { useCopy } from '@/lib/use-copy'
import { Icon } from './icons'

export function CopyButton({ text, label }: { text: string; label: string }) {
  const [copied, copy] = useCopy(text)

  return (
    <button
      type="button"
      onClick={copy}
      aria-label={label}
      className={`relative inline-flex size-8 shrink-0 items-center justify-center rounded-[calc(var(--radius)-2px)] transition-colors before:absolute before:-inset-1.5 hover:bg-muted ${
        copied ? 'text-success-text' : 'text-muted-foreground hover:text-foreground'
      }`}
    >
      <Icon name={copied ? 'check' : 'copy'} />
      <span role="status" className="sr-only">
        {copied ? 'Copied' : ''}
      </span>
    </button>
  )
}
