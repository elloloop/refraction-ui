import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
  type SelectTriggerProps,
} from '@refraction-ui/react-select'
import type { Examples } from '../main'

const roles = [
  ['viewer', 'Viewer'],
  ['commenter', 'Commenter'],
  ['editor', 'Editor'],
  ['owner', 'Owner'],
] as const

const Role = ({ label, chosen, disabled, ...trigger }: { label: string; chosen?: string } & SelectTriggerProps) => (
  <Select defaultValue={chosen} placeholder="Choose a role" disabled={disabled}>
    <SelectTrigger aria-label={label} {...trigger}><SelectValue /></SelectTrigger>
    <SelectContent>
      {roles.map(([value, name]) => (
        <SelectItem key={value} value={value} disabled={value === 'owner'}>{name}</SelectItem>
      ))}
    </SelectContent>
  </Select>
)

const column = 'flex w-60 flex-col gap-4'
const rooms = Array.from({ length: 20 }, (_, index) => index + 1)

const examples: Examples = {
  states: () => (
    <div className={column}>
      <Role label="Role" />
      <Role label="Reviewer" chosen="editor" />
      <Role label="Invalid" aria-invalid />
      <Role label="Disabled" chosen="editor" disabled />
    </div>
  ),
  sizes: () => (
    <div className={column}>
      <Role label="Small" size="sm" chosen="viewer" />
      <Role label="Default" chosen="viewer" />
      <Role label="Large" size="lg" chosen="viewer" />
    </div>
  ),
  long: () => (
    <div className={column}>
      <Select defaultValue="long" placeholder="Choose a team">
        <SelectTrigger aria-label="Team"><SelectValue /></SelectTrigger>
        <SelectContent>
          <SelectItem value="long">The team that looks after quarterly planning documents</SelectItem>
          <SelectItem value="short">Design</SelectItem>
        </SelectContent>
      </Select>
      <Select defaultValue="14" placeholder="Choose a room">
        <SelectTrigger aria-label="Room"><SelectValue /></SelectTrigger>
        <SelectContent>
          {rooms.map((room) => (
            <SelectItem key={room} value={String(room)}>Room {room}</SelectItem>
          ))}
        </SelectContent>
      </Select>
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className={column}>
      <Role label="Role" />
      <Role label="Reviewer" chosen="editor" />
    </div>
  ),
}
export default examples
