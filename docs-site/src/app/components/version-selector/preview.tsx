import { VersionSelector } from '@refraction-ui/react-version-selector'
import { OpenList } from './open-list'

const versions = [
  { value: '4.2', label: 'v4.2', isLatest: true },
  { value: '4.1', label: 'v4.1' },
  { value: '4.0', label: 'v4.0' },
  { value: '3.9', label: 'v3.9' },
]

/** What the components page shows for VersionSelector: its list drawn in place, open. */
export default function Preview() {
  return (
    <div className="flex w-56 flex-col gap-1">
      <VersionSelector value="4.2" versions={versions} className="w-full" />
      <OpenList label="Versions" versions={versions} chosen="4.2" highlighted="4.1" />
    </div>
  )
}
