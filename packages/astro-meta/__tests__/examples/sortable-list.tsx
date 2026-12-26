import { SortableList } from '@refraction-ui/react-sortable-list'
import { astroOnly, type Pair } from '../to-astro'

const AstroSortableList = astroOnly('SortableList')
const stages = ['First call', 'Technical interview', 'Final interview']

const pair = (disabled: boolean): Pair => ({
  react: <SortableList items={stages} getKey={(item) => item} renderItem={(item) => item} disabled={disabled} />,
  astro: <AstroSortableList items={stages.map((label) => ({ id: label, label }))} disabled={disabled} />,
})

const words = { gripLabel: 'Zeile verschieben' }

export default pair(false)
export const fixed = pair(true)
export const inOtherWords: Pair = {
  react: <SortableList items={stages} getKey={(item) => item} renderItem={(item) => item} {...words} />,
  astro: (
    <AstroSortableList
      items={stages.map((label) => ({ id: label, label }))}
      movedLabel="Platz {position} von {count}"
      {...words}
    />
  ),
}
