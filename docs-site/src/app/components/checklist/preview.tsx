import { Checklist } from '@refraction-ui/react-checklist'

const items = [
  { id: 'agenda', label: 'Prepare the agenda', checked: true },
  { id: 'invite', label: 'Invite the team', checked: true },
  { id: 'notes', label: 'Share the notes' },
]

/** What the components page shows for Checklist. */
export default function Preview() {
  return <Checklist defaultItems={items} showProgress className="w-60" />
}
