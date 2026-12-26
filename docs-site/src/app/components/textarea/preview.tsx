import { Textarea } from '@refraction-ui/react-textarea'

/** What the components page shows for Textarea. */
export default function Preview() {
  return (
    <div className="w-60 space-y-1.5">
      <label htmlFor="textarea-preview" className="block text-sm font-medium text-foreground">Release notes</label>
      <Textarea
        id="textarea-preview"
        rows={4}
        defaultValue="Filters now keep their state, and exports are twice as fast."
      />
      <p className="text-xs text-muted-foreground">Shown to everyone in the workspace.</p>
    </div>
  )
}
