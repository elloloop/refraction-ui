import * as React from 'react'
import { StickyNote } from '@refraction-ui/react-sticky-note'
import type { Examples } from '../main'

const row = 'flex flex-wrap items-start gap-4'

function Editable({ start }: { start: string }) {
  const [text, setText] = React.useState(start)
  return <StickyNote text={text} onTextChange={setText} author="Ada Lovelace" />
}

function Board() {
  const [at, setAt] = React.useState({ x: 16, y: 16 })
  return (
    <div className="relative h-80">
      <StickyNote x={at.x} y={at.y} draggable onMove={setAt} color="blue" text="Drag me" author="Grace Hopper" />
      <StickyNote x={200} y={100} color="pink" text="A note placed on a board stops at a width of its own, however long the line in it is." />
    </div>
  )
}

const examples: Examples = {
  colors: () => (
    <div className={row}>
      {(['yellow', 'pink', 'blue', 'green', 'purple', 'orange'] as const).map((color) => (
        <StickyNote key={color} color={color} text={`A ${color} note`} author="Ada Lovelace" />
      ))}
    </div>
  ),
  content: () => (
    <div className={row}>
      <StickyNote text={'Two lines,\none note.'} />
      <StickyNote color="green" text="A long note that runs on for a while, so that it has to wrap onto several lines within the width it is given and grow taller than the shortest note there is." author="A very long name of an author that cannot fit at the foot of a narrow note and has to be cut" />
      <StickyNote color="orange" text="Averylongwordwithoutasinglespaceinitthatcannotbreakanywhereatallandrunsonandonuntilitends" />
    </div>
  ),
  editable: () => <Editable start="Call Grace about the demo." />,
  empty: () => (
    <div className={row}>
      <StickyNote text="" onTextChange={() => {}} />
      <StickyNote color="purple" />
    </div>
  ),
  board: () => <Board />,
  rtl: () => (
    <div dir="rtl" className={row}>
      <StickyNote text="The first note" author="Ada Lovelace" />
      <StickyNote color="blue" text="The second note" author="Grace Hopper" />
    </div>
  ),
}
export default examples
