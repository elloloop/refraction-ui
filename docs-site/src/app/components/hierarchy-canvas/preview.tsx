import { Card } from '@refraction-ui/react-card'
import { HierarchyCanvas } from '@refraction-ui/react-hierarchy-canvas'

const items = [
  { id: 'Product' },
  { id: 'Design', parentId: 'Product' },
  { id: 'Code', parentId: 'Product' },
  { id: 'Research', parentId: 'Product' },
]

/** What the components page shows for Hierarchy Canvas. */
export default function Preview() {
  return (
    <HierarchyCanvas
      role="group"
      aria-label="Teams"
      tabIndex={-1}
      className="h-40 min-h-0 max-w-68"
      orientation="vertical"
      items={items}
      geometry={{ width: 76, height: 40, siblingGap: 12, levelGap: 40, padding: 8 }}
      renderItem={(id) => (
        <Card className="flex h-full items-center justify-center text-xs font-medium">{id}</Card>
      )}
    />
  )
}
