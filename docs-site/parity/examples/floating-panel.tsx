import * as React from 'react'
import { FloatingPanel } from '@refraction-ui/react-floating-panel'
import type { Examples } from '../main'

type Props = Partial<React.ComponentProps<typeof FloatingPanel>> & { lines?: number }

const Example = ({ lines = 3, header = 'Build log', ...props }: Props) => (
  <FloatingPanel label="Build log" header={header} {...props}>
    <div style={{ padding: 12 }}>
      {Array.from({ length: lines }, (_, i) => (
        <div key={i}>{`Step ${i + 1} finished.`}</div>
      ))}
    </div>
  </FloatingPanel>
)

const Rtl = () => {
  React.useEffect(() => {
    document.documentElement.dir = 'rtl'
    return () => document.documentElement.removeAttribute('dir')
  }, [])
  return <Example />
}

const examples: Examples = {
  default: () => <Example />,
  collapsed: () => <Example defaultCollapsed />,
  'top-left': () => <Example defaultCorner="top-left" />,
  'no-header': () => <Example header={null} />,
  'long-header': () => <Example header="Build log of the quarterly planning documents for every workspace" />,
  scrolling: () => <Example lines={60} />,
  rtl: () => <Rtl />,
}
export default examples
