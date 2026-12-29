import { NativeSelect, type NativeSelectProps } from '@refraction-ui/react-native-select'
import type { Examples } from '../main'

const roles = [
  ['viewer', 'Viewer'],
  ['commenter', 'Commenter'],
  ['editor', 'Editor'],
  ['owner', 'Owner'],
  ['long', 'Guest who may only read the parts shared with them by name'],
] as const

const Role = ({ label, chosen = '', ...select }: { label: string; chosen?: string } & Omit<NativeSelectProps, 'children'>) => (
  <NativeSelect aria-label={label} defaultValue={chosen} {...select}>
    <option value="" disabled>Choose a role</option>
    {roles.map(([value, name]) => (
      <option key={value} value={value} disabled={value === 'owner'}>{name}</option>
    ))}
  </NativeSelect>
)

const column = 'flex w-60 flex-col gap-4'

const examples: Examples = {
  states: () => (
    <div className={column}>
      <Role label="Role" />
      <Role label="Reviewer" chosen="editor" />
      <Role label="Invalid" aria-invalid />
      <Role label="Disabled" chosen="editor" disabled />
      <Role label="Long" chosen="long" />
    </div>
  ),
  sizes: () => (
    <div className={column}>
      <Role label="Small" size="sm" chosen="viewer" />
      <Role label="Default" chosen="viewer" />
      <Role label="Large" size="lg" chosen="viewer" />
    </div>
  ),
  rtl: () => (
    <div className={column} dir="rtl">
      <Role label="Role" />
      <Role label="Reviewer" chosen="editor" />
    </div>
  ),
}
export default examples
