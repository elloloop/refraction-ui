import * as React from 'react'
import { SortableList } from '@refraction-ui/react-sortable-list'
import type { Examples } from '../main'

const tasks = ['Write the outline', 'Draft the first part', 'Ask Grace Hopper to read it', 'Publish']

const Tasks = ({ start = tasks, disabled }: { start?: string[]; disabled?: boolean }) => {
  const [items, setItems] = React.useState(start)
  return (
    <SortableList
      aria-label="Tasks"
      items={items}
      getKey={(task) => task}
      onReorder={setItems}
      disabled={disabled}
      renderItem={(task) => <span>{task}</span>}
    />
  )
}

const Rich = () => (
  <SortableList
    aria-label="People"
    items={[
      ['Ada Lovelace', 'Owner'],
      ['Grace Hopper', 'Editor'],
      ['Alan Turing', 'Viewer'],
    ]}
    getKey={([name]) => name}
    renderItem={([name, role]) => (
      <div className="flex items-center justify-between gap-3">
        <div>
          <div className="font-medium">{name}</div>
          <div className="text-xs text-muted-foreground">Joined this year</div>
        </div>
        <span className="text-muted-foreground">{role}</span>
      </div>
    )}
  />
)

const examples: Examples = {
  basic: () => <Tasks />,
  rich: () => <Rich />,
  disabled: () => <Tasks disabled />,
  long: () => (
    <Tasks start={['Collect every note that anybody has written about the engine since the start of the year', 'Averyveryveryveryveryveryveryveryveryveryveryveryveryverylongsinglewordindeed']} />
  ),
  rtl: () => (
    <div dir="rtl">
      <Tasks />
    </div>
  ),
}
export default examples
