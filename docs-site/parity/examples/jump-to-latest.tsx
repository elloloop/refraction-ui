import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { JumpToLatest, useJumpToLatest } from '@refraction-ui/react-jump-to-latest'
import type { Examples } from '../main'

interface Shown {
  latestLabel?: string
  atEnd?: boolean
  receive?: boolean
  dir?: 'rtl'
}

const Example = ({ latestLabel, atEnd = false, receive = false, dir }: Shown) => {
  const scrollRef = React.useRef<HTMLDivElement>(null)
  const [count, setCount] = React.useState(20)
  React.useLayoutEffect(() => {
    const el = scrollRef.current
    if (atEnd && el) el.scrollTop = el.scrollHeight
  }, [atEnd])
  const latest = useJumpToLatest({ scrollRef, count })
  return (
    <div dir={dir}>
      {receive && (
        <div style={{ display: 'flex', gap: 8, marginBottom: 12 }}>
          <Button variant="outline" onClick={() => setCount((n) => n + 1)}>Receive one</Button>
          <Button variant="outline" onClick={() => setCount((n) => n + 3)}>Receive three</Button>
        </div>
      )}
      <div style={{ position: 'relative', height: 320, border: '1px solid hsl(var(--border))' }}>
        <div ref={scrollRef} tabIndex={-1} style={{ height: '100%', overflowY: 'auto' }}>
          {Array.from({ length: count }, (_, i) => (
            <div key={i} style={{ height: 40, padding: '8px 16px', boxSizing: 'border-box' }}>{`Message ${i + 1}`}</div>
          ))}
        </div>
        <div style={{ position: 'absolute', left: 0, right: 0, bottom: 12, display: 'flex', justifyContent: 'center' }}>
          <JumpToLatest controller={latest} latestLabel={latestLabel} />
        </div>
      </div>
    </div>
  )
}

const examples: Examples = {
  states: () => <Example />,
  arrivals: () => <Example receive />,
  labels: () => <Example latestLabel="Go back down to the newest message in this very long conversation about the engine" />,
  'at-end': () => <Example atEnd />,
  rtl: () => <Example dir="rtl" />,
}
export default examples
