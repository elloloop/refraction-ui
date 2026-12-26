import { ResizableDivider, ResizableLayout, ResizablePane } from '@refraction-ui/react-resizable-layout'
import { Glyph } from '../cast'
import { Scenery } from '../scenery'

const frame = 'overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-background'

const files = ['Welcome', 'The long way', 'Packing list', 'Tides']

function Files() {
  return (
    <ul className="h-full space-y-0.5 bg-muted/40 p-2 text-xs">
      {files.map((name, index) => (
        <li
          key={name}
          className={`flex items-center gap-1.5 whitespace-nowrap rounded-[calc(var(--radius)-4px)] px-2 py-1.5 ${index === 1 ? 'bg-accent font-medium text-accent-foreground' : 'text-muted-foreground'}`}
        >
          <Glyph name="file" className="size-3.5 shrink-0" />
          {name}
        </li>
      ))}
    </ul>
  )
}

function Text() {
  return (
    <div className="p-4">
      <p className="text-sm font-semibold text-foreground">The long way</p>
      <p className="mt-1.5 text-xs leading-5 text-muted-foreground">
        Leave the road at the lighthouse and follow the wall down to the water. At low tide the sand carries you all
        the way to the harbour.
      </p>
    </div>
  )
}

function Picture() {
  return (
    <div className="h-full p-3">
      <div className="h-24 overflow-hidden rounded-[calc(var(--radius)-2px)]">
        <Scenery scene="sea" />
      </div>
      <p className="mt-2 text-xs font-medium text-foreground">The bay at noon</p>
      <p className="text-xs text-muted-foreground">Low tide 12:40</p>
    </div>
  )
}

/** What the components page shows for Resizable layout: a list, a text and a picture in one window. */
export default function Preview() {
  return (
    <div className="w-full" aria-hidden="true">
      <ResizableLayout defaultSizes={[25, 43, 32]} className={`${frame} hidden h-44 @md:flex`}>
        <ResizablePane index={0}>
          <Files />
        </ResizablePane>
        <ResizableDivider index={0} />
        <ResizablePane index={1}>
          <Text />
        </ResizablePane>
        <ResizableDivider index={1} />
        <ResizablePane index={2}>
          <Picture />
        </ResizablePane>
      </ResizableLayout>
      <ResizableLayout defaultSizes={[42, 58]} className={`${frame} h-44 @md:hidden`}>
        <ResizablePane index={0}>
          <Files />
        </ResizablePane>
        <ResizableDivider index={0} />
        <ResizablePane index={1}>
          <Picture />
        </ResizablePane>
      </ResizableLayout>
    </div>
  )
}
