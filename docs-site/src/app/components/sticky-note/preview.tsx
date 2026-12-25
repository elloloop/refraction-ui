import { StickyNote } from '@refraction-ui/react-sticky-note'

/** What the components page shows for Sticky Note. */
export default function Preview() {
  return (
    <div className="relative h-44 w-64">
      <StickyNote color="yellow" text="Ask five customers first" author="Maya" x={0} y={0} />
      <StickyNote color="blue" text="Ship the small one" author="Alex" x={92} y={52} />
    </div>
  )
}
