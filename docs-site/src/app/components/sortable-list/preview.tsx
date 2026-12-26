'use client'

import { SortableList } from '@refraction-ui/react-sortable-list'

/** What the components page shows for Sortable List. */
export default function Preview() {
  return (
    <div className="w-full max-w-60">
      <SortableList
        items={['First call', 'Technical interview', 'Final interview']}
        getKey={(item) => item}
        renderItem={(item) => item}
      />
    </div>
  )
}
