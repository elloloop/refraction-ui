import { SkipToContent } from '@refraction-ui/react-skip-to-content'

/** What the components page shows for Skip to content: the link as it looks once it has the focus. */
export default function Preview() {
  return (
    <div className="relative h-40 w-full max-w-72 overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-background">
      <SkipToContent targetId="preview-skip-target" className="absolute! translate-y-0!" />
      <div className="flex h-12 items-center justify-end gap-4 border-b border-border bg-muted/50 px-4 text-xs text-muted-foreground" aria-hidden="true">
        <span>News</span>
        <span>Help</span>
      </div>
      <div id="preview-skip-target" className="px-4 pt-7" aria-hidden="true">
        <p className="text-sm font-semibold text-foreground">The ferry leaves earlier in May</p>
        <p className="mt-1 text-xs leading-5 text-muted-foreground">From the first of the month at 7:40, and again at noon.</p>
      </div>
    </div>
  )
}
