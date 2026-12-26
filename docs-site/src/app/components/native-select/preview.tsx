import { NativeSelect } from '@refraction-ui/react-native-select'

/** What the components page shows for NativeSelect. Its list is the platform's own. */
export default function Preview() {
  return (
    <div className="w-60 space-y-4">
      <div className="space-y-1.5">
        <label htmlFor="native-select-preview-status" className="block text-sm font-medium text-foreground">Status</label>
        <NativeSelect id="native-select-preview-status" defaultValue="open" containerClassName="w-full">
          <option value="open">In progress</option>
          <option value="review">In review</option>
          <option value="done">Done</option>
        </NativeSelect>
      </div>
      <div className="space-y-1.5">
        <label htmlFor="native-select-preview-zone" className="block text-sm font-medium text-foreground">Time zone</label>
        <NativeSelect id="native-select-preview-zone" defaultValue="lisbon" containerClassName="w-full">
          <option value="lisbon">Lisbon (UTC)</option>
          <option value="berlin">Berlin (UTC+1)</option>
          <option value="tokyo">Tokyo (UTC+9)</option>
        </NativeSelect>
      </div>
    </div>
  )
}
