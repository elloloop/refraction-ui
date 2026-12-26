import { Button } from '@refraction-ui/react-button'
import { LinkIcon } from '../dropdown-menu/icons'

interface ShareContentProps {
  action?: React.ReactNode
  copied?: boolean
  onCopy?: () => void
}

/** What a popover typically holds: a few lines and one thing to do. */
export function ShareContent({ action, copied = false, onCopy }: ShareContentProps) {
  return (
    <div className="space-y-3">
      <div className="space-y-1">
        <p className="text-sm font-medium leading-5">Share this document</p>
        <p className="text-sm leading-5 text-muted-foreground">Anyone with the link can read it.</p>
      </div>
      <div className="flex gap-2">
        <Button size="sm" onClick={onCopy}>
          <LinkIcon className="size-4" />
          {copied ? 'Link copied' : 'Copy link'}
        </Button>
        {action}
      </div>
    </div>
  )
}
