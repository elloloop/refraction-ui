import { VersionSelector } from '@refraction-ui/react-version-selector'

const versions = [
  { value: '2', label: 'v2', isLatest: true },
  { value: '1', label: 'v1' },
]

export default function Example() {
  return (
    <div>
      <VersionSelector size="sm" defaultValue="1" versions={versions} />
      <VersionSelector size="lg" defaultValue="2" latestLabel="Newest" versions={versions} />
      <VersionSelector disabled defaultValue="1" versions={versions} />
      <VersionSelector aria-invalid="true" aria-describedby="version-error" versions={versions} />
    </div>
  )
}
