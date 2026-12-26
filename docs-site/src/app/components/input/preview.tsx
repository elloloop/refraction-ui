import { Input } from '@refraction-ui/react-input'

/** What the components page shows for Input. */
export default function Preview() {
  return (
    <div className="w-60 space-y-4">
      <div className="space-y-1.5">
        <label htmlFor="input-preview-name" className="block text-sm font-medium text-foreground">Workspace name</label>
        <Input id="input-preview-name" defaultValue="Northwind Studio" />
      </div>
      <div className="space-y-1.5">
        <label htmlFor="input-preview-email" className="block text-sm font-medium text-foreground">Billing email</label>
        <Input id="input-preview-email" type="email" placeholder="you@example.com" />
      </div>
    </div>
  )
}
