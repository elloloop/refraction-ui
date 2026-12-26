import { popoverContentVariants } from '@refraction-ui/react-popover'
import { Button } from '@refraction-ui/react-button'
import { ShareContent } from './share'

/** What the components page shows for Popover: its surface drawn in place, open. */
export default function Preview() {
  return (
    <div className="flex w-60 flex-col items-center gap-2">
      <Button variant="outline" size="sm">
        Share
      </Button>
      <div className={`${popoverContentVariants()} w-full`}>
        <ShareContent />
      </div>
    </div>
  )
}
