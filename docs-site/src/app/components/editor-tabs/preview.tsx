import { EditorTabs } from '@refraction-ui/react-editor-tabs'
import { CodeFileIcon, TextFileIcon } from './examples'

/** What the components page shows for Editor Tabs: the bar above the file that is open. */
export default function Preview() {
  return (
    <div className="w-64 overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-background">
      <EditorTabs
        aria-label="Open files"
        activeId="solution"
        onSelect={() => {}}
        tabs={[
          { id: 'solution', label: 'main.py', icon: <CodeFileIcon />, dirty: true },
          { id: 'notes', label: 'notes.md', icon: <TextFileIcon /> },
        ]}
      />
      <pre className="p-4 font-mono text-xs leading-relaxed text-muted-foreground">
        {'def greet(name):\n    return f"Hello, {name}"'}
      </pre>
    </div>
  )
}
