import { FloatingPanel } from '@refraction-ui/react-floating-panel'

/** What the components page shows for FloatingPanel: one panel in place instead of in a corner of the screen. */
export default function Preview() {
  return (
    <FloatingPanel
      label="Notes"
      header="Notes"
      className="relative! inset-auto! z-auto! w-64! max-w-full! transform-none!"
    >
      <p className="px-4 py-3 text-sm text-muted-foreground">Stays put while you work elsewhere on the page.</p>
    </FloatingPanel>
  )
}
