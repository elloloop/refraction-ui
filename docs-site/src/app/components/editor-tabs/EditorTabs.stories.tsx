import * as React from 'react'
import { EditorTabs, type EditorTabItem } from '@refraction-ui/react-editor-tabs'
import { CodeFileIcon, EditorTabsExample, EditorWindow, TestFileIcon, TextFileIcon } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Editors & IDE/EditorTabs' }
export default meta

export const Default = { render: () => <EditorTabsExample /> }

const files: EditorTabItem[] = [
  { id: 'solution', label: 'solution.py', icon: <CodeFileIcon />, closable: true },
  { id: 'tests', label: 'tests.py', icon: <TestFileIcon />, closable: true, dirty: true },
  { id: 'notes', label: 'notes.md', icon: <TextFileIcon />, closable: true },
  { id: 'readme', label: 'README.md', icon: <TextFileIcon />, dirty: true },
]

function Files({ open }: { open: string }) {
  const [left, setLeft] = React.useState(files)
  const [activeId, setActiveId] = React.useState(open)
  const close = (id: string) => {
    setLeft((all) => all.filter((each) => each.id !== id))
    // The last one cannot be closed, so there is always one to go on with.
    if (id === activeId) setActiveId('readme')
  }
  return (
    <EditorWindow
      open={activeId}
      tabs={<EditorTabs aria-label="Open files" tabs={left} activeId={activeId} onSelect={setActiveId} onClose={close} />}
    >
      <pre className="font-mono text-sm text-muted-foreground">{'def solve(items):\n    return sorted(items)'}</pre>
    </EditorWindow>
  )
}

const plain: EditorTabItem[] = [
  { id: 'solution', label: 'solution.py' },
  { id: 'tests', label: 'tests.py' },
  { id: 'notes', label: 'notes.md' },
]

function Plain() {
  const [activeId, setActiveId] = React.useState('solution')
  return (
    <EditorWindow
      open={activeId}
      tabs={<EditorTabs aria-label="Open files" tabs={plain} activeId={activeId} onSelect={setActiveId} />}
    >
      <p className="text-sm text-muted-foreground">Names alone.</p>
    </EditorWindow>
  )
}

/** The open tab at the start and in the middle, saved and with changes, with and without a close button, in a narrow place and on a page from right to left. */
export const Everything = {
  render: () => (
    <div className="grid gap-8">
      <Files open="solution" />
      <Files open="tests" />
      <Files open="readme" />
      <Plain />
      <div className="w-72">
        <Files open="tests" />
      </div>
      <div dir="rtl">
        <Files open="solution" />
      </div>
    </div>
  ),
}

/** Another look, from custom properties alone: round tabs without lines, and compact ones underlined in the brand's color. */
export const Branded = {
  render: () => (
    <div className="grid gap-8">
      <div
        style={
          {
            '--rfr-editor-tabs-height': '2.75rem',
            '--rfr-editor-tabs-border': 'transparent',
            '--rfr-editor-tabs-tab-radius': '0.75rem',
            '--rfr-editor-tabs-tab-line-width': '0px',
            '--rfr-editor-tabs-tab-padding-x': '1rem',
            '--rfr-editor-tabs-close-radius': '9999px',
            '--rfr-editor-tabs-dot-bg': 'hsl(var(--primary))',
          } as React.CSSProperties
        }
      >
        <Files open="tests" />
      </div>
      <div
        style={
          {
            '--rfr-editor-tabs-height': '1.875rem',
            '--rfr-editor-tabs-bg': 'hsl(var(--background))',
            '--rfr-editor-tabs-tab-font-size': '0.75rem',
            '--rfr-editor-tabs-tab-line-width': '-2px',
            '--rfr-editor-tabs-tab-bg-hover': 'hsl(var(--muted))',
          } as React.CSSProperties
        }
      >
        <Files open="solution" />
      </div>
    </div>
  ),
}
