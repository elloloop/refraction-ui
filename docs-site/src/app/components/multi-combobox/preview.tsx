import { MultiCombobox } from '@refraction-ui/react-multi-combobox'
import { OpenList } from './open-list'

const labels = ['Design', 'Research', 'Writing']

/** What the components page shows for MultiCombobox: its list drawn in place, open. */
export default function Preview() {
  return (
    <div className="flex w-60 flex-col gap-1">
      <MultiCombobox
        aria-label="Labels"
        options={labels.map((label) => ({ value: label, label }))}
        defaultValue={[{ value: 'Design', label: 'Design' }, { value: 'Research', label: 'Research' }]}
      />
      <OpenList label="Labels" options={labels} chosen={['Design', 'Research']} highlighted="Writing" />
    </div>
  )
}
