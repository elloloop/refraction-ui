import { CopyButton } from '../copy-button'

/** A line for a terminal, to copy. */
export function Command({ text }: { text: string }) {
  return (
    <div className="flex min-h-12 items-center gap-3 rounded-[var(--card-radius,var(--radius))] border border-border bg-card py-1.5 pl-4 pr-2 text-sm">
      <span aria-hidden="true" className="select-none font-mono text-muted-foreground">
        $
      </span>
      <code className="min-w-0 flex-1 overflow-x-auto whitespace-nowrap py-1 text-foreground [scrollbar-width:none]">{text}</code>
      <CopyButton text={text} label="Copy the command" />
    </div>
  )
}
