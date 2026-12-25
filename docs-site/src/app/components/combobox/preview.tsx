import { Combobox, ComboboxContent, ComboboxTrigger } from '@refraction-ui/react-combobox'
import { OpenList } from './open-list'

const cities = ['Amsterdam', 'Barcelona', 'Copenhagen']

/** What the components page shows for Combobox: its panel drawn in place, open. */
export default function Preview() {
  return (
    <div className="flex w-56 flex-col gap-1">
      <Combobox options={cities.map((city) => ({ value: city, label: city }))} defaultValue="Barcelona">
        <ComboboxTrigger aria-label="City" />
        <ComboboxContent />
      </Combobox>
      <OpenList
        label="Cities"
        search={{ placeholder: 'Search cities…' }}
        options={cities}
        chosen="Barcelona"
        highlighted="Amsterdam"
      />
    </div>
  )
}
