import { Button } from '@refraction-ui/react-button'
import { Separator } from '@refraction-ui/react-separator'

/** What the components page shows for Separator. */
export default function Preview() {
  return (
    <div className="w-full max-w-[16rem] space-y-4">
      <Button className="w-full">Continue with email</Button>
      <Separator label="or" />
      <Button variant="outline" className="w-full">Use a passkey</Button>
      <div className="flex items-center justify-center gap-3 pt-1 text-xs text-muted-foreground">
        <span>Privacy</span>
        <Separator orientation="vertical" />
        <span>Terms</span>
        <Separator orientation="vertical" />
        <span>Help</span>
      </div>
    </div>
  )
}
