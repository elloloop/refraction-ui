import type * as React from 'react'
import { Terminal } from '@refraction-ui/react-terminal'

/** What the components page shows for Terminal: a run from the command to the result. */
export default function Preview() {
  return (
    <div className="w-full" style={{ '--rfr-terminal-font-size': '0.8125rem' } as React.CSSProperties}>
      <Terminal
        maxHeight="none"
        tabIndex={-1}
        aria-label="Example run"
        className="stage-lift"
        lines={[
          { kind: 'command', text: 'tide build --year 2027' },
          { kind: 'stdout', text: 'Reading 214 stations' },
          { kind: 'stderr', text: '2 stations have no clock, skipped' },
          { kind: 'success', text: 'Built 212 tables' },
          { kind: 'info', text: 'Done in 2.4 s' },
          { kind: 'command', text: 'tide open brest' },
        ]}
      />
    </div>
  )
}
