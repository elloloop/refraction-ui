import { EditorStatusBar } from '@refraction-ui/react-editor-status-bar'

/** What the components page shows for Editor Status Bar: the foot of an editor. */
export default function Preview() {
  return (
    <div className="w-64 overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-background">
      <pre className="p-4 font-mono text-xs leading-relaxed text-muted-foreground">
        {'def greet(name):\n    return f"Hello, {name}"'}
      </pre>
      <EditorStatusBar line={2} col={27} language="Python" encoding="UTF-8" />
    </div>
  )
}
