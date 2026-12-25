import { Badge } from '@refraction-ui/react-badge'
import { ListItem, ListItemGroup } from '@refraction-ui/react-list-item'
import { Face } from '../cast'

/** What the components page shows for List Item. */
export default function Preview() {
  return (
    <div className="w-full rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-1.5">
      <ListItemGroup context="navigation" aria-label="Conversations">
        <ListItem leading={<Face who="barbara" size="md" />} title="Barbara" subtitle="The notes are ready" meta="09:41" selected />
        <ListItem
          leading={<Face who="edsger" size="md" />}
          title="Edsger"
          subtitle="New icons to look at"
          meta="Mon"
          trailing={<Badge>2</Badge>}
          emphasized
        />
        <ListItem leading={<Face who="margaret" size="md" />} title="Margaret" subtitle="See you at the launch" meta="Sun" />
      </ListItemGroup>
    </div>
  )
}
