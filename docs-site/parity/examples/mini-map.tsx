import * as React from 'react'
import { MiniMap } from '@refraction-ui/react-mini-map'
import type { Examples } from '../main'

const items = [
  { id: 'a', x: 0, y: 0, width: 160, height: 80 },
  { id: 'b', x: 320, y: 120, width: 160, height: 80 },
  { id: 'c', x: 80, y: 320, width: 240, height: 80 },
  { id: 'd', x: 600, y: 360, width: 120, height: 120 },
]
const view = { x: 40, y: 40, width: 320, height: 240 }

function Movable() {
  const [viewport, setViewport] = React.useState(view)
  return (
    <MiniMap
      items={items}
      viewport={viewport}
      onViewportChange={({ x, y }) => setViewport((v) => ({ ...v, x: x - v.width / 2, y: y - v.height / 2 }))}
    />
  )
}

const examples: Examples = {
  basic: () => <MiniMap items={items} />,
  viewport: () => <MiniMap items={items} viewport={view} />,
  movable: () => <Movable />,
  sizes: () => (
    <div className="flex flex-col items-start gap-4">
      <MiniMap items={items} width={320} height={80} viewport={{ x: -200, y: -200, width: 1400, height: 1000 }} />
      <MiniMap items={items} width={100} height={200} padding={16} />
    </div>
  ),
  points: () => (
    <div className="flex flex-col items-start gap-4">
      <MiniMap items={[{ id: 'a', x: 0, y: 0 }, { id: 'b', x: 400, y: 100 }, { id: 'c', x: 200, y: 300 }]} />
      <MiniMap items={[{ id: 'only', x: 5, y: 5 }]} />
      <MiniMap items={[]} />
    </div>
  ),
  rtl: () => (
    <div dir="rtl">
      <MiniMap items={items} viewport={view} />
    </div>
  ),
}

export default examples
