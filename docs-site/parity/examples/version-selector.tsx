import { VersionSelector, type VersionSelectorProps } from '@refraction-ui/react-version-selector'
import type { Examples } from '../main'

const versions = [
  { value: '3.0', label: 'v3.0.0', isLatest: true },
  { value: '2.4', label: 'v2.4.1' },
  { value: '2.0', label: 'v2.0.0' },
  { value: 'long', label: 'v1.0.0-beta.4 with the old storage format' },
]

const Pick = (props: Omit<VersionSelectorProps, 'versions'>) => <VersionSelector versions={versions} {...props} />

const column = 'flex w-60 flex-col items-start gap-4'

const examples: Examples = {
  states: () => (
    <div className={column}>
      <Pick aria-label="Version" />
      <Pick aria-label="Current" defaultValue="3.0" />
      <Pick aria-label="Invalid" aria-invalid />
      <Pick aria-label="Disabled" defaultValue="2.4" disabled />
      <Pick aria-label="Long" defaultValue="long" />
    </div>
  ),
  sizes: () => (
    <div className={column}>
      <Pick aria-label="Small" size="sm" defaultValue="3.0" />
      <Pick aria-label="Default" defaultValue="3.0" />
      <Pick aria-label="Large" size="lg" defaultValue="3.0" />
    </div>
  ),
  rtl: () => (
    <div className={column} dir="rtl">
      <Pick aria-label="Version" />
      <Pick aria-label="Current" defaultValue="3.0" />
    </div>
  ),
}
export default examples
