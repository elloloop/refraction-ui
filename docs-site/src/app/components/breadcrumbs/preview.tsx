import { Breadcrumbs } from '@refraction-ui/react-breadcrumbs'
import { Glyph } from '../cast'

/** What the components page shows for Breadcrumbs: over the page they lead to. */
export default function Preview() {
  return (
    <div className="w-full rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-5">
      <Breadcrumbs
        items={[
          { label: 'Home', href: '/' },
          { label: 'Projects', href: '/projects' },
          { label: 'Website' },
        ]}
      />
      <div className="mt-4 flex items-center gap-3">
        <span className="flex size-10 items-center justify-center rounded-[var(--radius)] bg-category-5-wash text-category-5-foreground">
          <Glyph name="folder" className="size-5" />
        </span>
        <span>
          <span className="block text-base font-semibold leading-5 text-foreground">Website</span>
          <span className="block text-xs leading-5 text-muted-foreground">24 files, 3 people</span>
        </span>
      </div>
    </div>
  )
}
