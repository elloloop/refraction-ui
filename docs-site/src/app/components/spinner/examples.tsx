'use client'

import { Spinner } from '@refraction-ui/react-spinner'

interface SpinnerExamplesProps {
  section: 'sizes' | 'words'
}

const caption = 'text-xs text-muted-foreground font-medium'

export function SpinnerExamples({ section }: SpinnerExamplesProps) {
  if (section === 'sizes') {
    return (
      <div className="flex flex-wrap items-end gap-10 rounded-xl border border-border bg-card p-8 text-card-foreground">
        {(['sm', 'md', 'lg'] as const).map((size) => (
          <div key={size} className="flex flex-col items-center gap-2.5">
            <Spinner size={size} />
            <span className={caption}>{size}</span>
          </div>
        ))}
      </div>
    )
  }

  return (
    <div className="rounded-xl border border-border bg-card p-8 text-card-foreground">
      <p role="status" className="inline-flex items-center gap-2 text-sm">
        <Spinner size="sm" label="" />
        Saving the plan
      </p>
    </div>
  )
}
