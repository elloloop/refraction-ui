import { EditorStatusBar } from '@refraction-ui/react-editor-status-bar'
import type { Examples } from '../main'

const all = (
  <EditorStatusBar line={17} col={4} indentation="Spaces: 4" language="Python 3.14" encoding="UTF-8" eol="LF" status="Saved" />
)

const examples: Examples = {
  values: () => all,
  segments: () => (
    <EditorStatusBar
      segments={[
        { id: 'branch', label: 'main', tone: 'accent' },
        { id: 'problems', label: '2 problems' },
        { id: 'tests', label: '12 tests passed', tone: 'muted' },
        { id: 'zoom', label: '125%', align: 'right' },
        { id: 'mode', label: 'Read only', align: 'right', tone: 'muted' },
      ]}
    />
  ),
  narrow: () => <div style={{ width: 240 }}>{all}</div>,
  long: () => (
    <EditorStatusBar
      segments={[
        { id: 'path', label: 'services/orders/northern_warehouse/inventory_of_every_shelf_and_box.py' },
        { id: 'language', label: 'Python', align: 'right', tone: 'accent' },
      ]}
    />
  ),
  some: () => <EditorStatusBar line={1} col={1} language="TypeScript" />,
  empty: () => <EditorStatusBar />,
  rtl: () => <div dir="rtl">{all}</div>,
}
export default examples
