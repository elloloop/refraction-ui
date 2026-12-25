import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@refraction-ui/react-select'

const items = (
  <SelectContent>
    <SelectItem value="viewer">Viewer</SelectItem>
    <SelectItem value="editor">
      Editor <em>of all pages</em>
    </SelectItem>
    <SelectItem value="owner" disabled>
      Owner
    </SelectItem>
  </SelectContent>
)

export const chosen = (
  <Select defaultValue="editor">
    <SelectTrigger aria-label="Role">
      <SelectValue />
    </SelectTrigger>
    {items}
  </Select>
)

export const placeholders = (
  <div>
    <Select placeholder="Pick a role">
      <SelectTrigger aria-label="Role">
        <SelectValue />
      </SelectTrigger>
      {items}
    </Select>
    <Select disabled>
      <SelectTrigger aria-label="Role" size="sm">
        <SelectValue placeholder="No roles yet" />
      </SelectTrigger>
      {items}
    </Select>
  </div>
)
