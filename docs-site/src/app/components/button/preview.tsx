import type { ReactNode } from 'react'
import { Button } from '@refraction-ui/react-button'
import { Glyph } from '../cast'

/** What the components page shows for Button: its weights, sizes and states, with icons and without. */
export default function Preview() {
  return (
    <div className="flex w-full flex-col items-center gap-3.5 @md:gap-5">
      <div className="flex flex-wrap justify-center gap-2.5 @md:gap-3">
        <Button className="@md:hidden">Save changes</Button>
        <Button variant="outline" className="@md:hidden">
          <Glyph name="download" />
          Export
        </Button>
        <Wide>
          <Button size="lg">
            Get started
            <Glyph name="arrow" />
          </Button>
          <Button size="lg" variant="outline">
            <Glyph name="download" />
            Download
          </Button>
          <Button size="lg" variant="secondary">
            Read the guide
          </Button>
        </Wide>
      </div>
      <div className="flex flex-wrap justify-center gap-2.5 @md:gap-3">
        <Button loading loadingLabel="Saving">
          Save
        </Button>
        <Button variant="secondary">
          <Glyph name="star" />
          Follow
        </Button>
        <Button variant="destructive">
          <Glyph name="trash" />
          Delete
        </Button>
        <Wide>
          <Button variant="ghost">Not now</Button>
        </Wide>
      </div>
      <div className="hidden w-full items-center justify-center gap-2.5 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 stage-lift @md:flex">
        <span className="me-auto">
          <span className="block text-sm font-semibold text-card-foreground">Invite the whole team</span>
          <span className="block text-xs text-muted-foreground">Everyone gets their own link.</span>
        </span>
        <Button size="sm" variant="outline">
          Copy link
        </Button>
        <Button size="sm">
          <Glyph name="plus" className="size-3.5" />
          Invite
        </Button>
      </div>
      <div className="flex items-center justify-center gap-2.5 @md:gap-3">
        {(['bell', 'heart', 'search', 'settings'] as const).map((name, i) => (
          <Button key={name} size="icon" variant={(['default', 'outline', 'secondary', 'ghost'] as const)[i]} aria-label={name}>
            <Glyph name={name} />
          </Button>
        ))}
        <Wide>
          <Button variant="outline" disabled>
            Sold out
          </Button>
          <Button variant="link">See all plans</Button>
        </Wide>
      </div>
      <div className="hidden items-center gap-3 @md:flex">
        <Button size="xs">Extra small</Button>
        <Button size="sm">Small</Button>
        <Button>Default</Button>
        <Button size="lg">Large</Button>
      </div>
    </div>
  )
}

/** Only where there is room. A button's own display would win over `hidden` on the button itself. */
function Wide({ children }: { children: ReactNode }) {
  return <span className="hidden @md:contents">{children}</span>
}
