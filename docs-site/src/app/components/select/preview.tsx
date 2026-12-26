import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@refraction-ui/react-select'
import { OpenList } from './open-list'

const roles = ['Viewer', 'Commenter', 'Editor', 'Owner']

/** What the components page shows for Select: its list drawn in place, open. */
export default function Preview() {
  return (
    <div className="flex w-56 flex-col gap-1">
      <Select defaultValue="Editor">
        <SelectTrigger aria-label="Role">
          <SelectValue placeholder="Editor" />
        </SelectTrigger>
        <SelectContent>
          {roles.map((role) => (
            <SelectItem key={role} value={role}>{role}</SelectItem>
          ))}
        </SelectContent>
      </Select>
      <OpenList label="Roles" options={roles} chosen="Editor" highlighted="Commenter" />
    </div>
  )
}
