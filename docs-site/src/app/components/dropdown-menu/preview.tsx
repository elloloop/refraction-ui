import {
  DropdownMenu,
  DropdownMenuItem,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
  menuContentVariants,
  menuShortcutClass,
} from '@refraction-ui/react-dropdown-menu'
import { Button } from '@refraction-ui/react-button'
import { ArchiveIcon, ChevronDownIcon, CopyIcon, PencilIcon } from './icons'

/** What the components page shows for DropdownMenu: its surface drawn in place, open. */
export default function Preview() {
  return (
    <DropdownMenu>
      <div className="flex w-52 flex-col items-start gap-1">
        <DropdownMenuTrigger asChild>
          <Button variant="outline" size="sm">
            Actions
            <ChevronDownIcon className="size-4" />
          </Button>
        </DropdownMenuTrigger>
        <div role="menu" aria-label="Actions" className={`${menuContentVariants()} w-full`}>
          <DropdownMenuItem>
            <PencilIcon />
            Rename
            <span className={menuShortcutClass}>⌘R</span>
          </DropdownMenuItem>
          <DropdownMenuItem data-highlighted="">
            <CopyIcon />
            Duplicate
            <span className={menuShortcutClass}>⌘D</span>
          </DropdownMenuItem>
          <DropdownMenuSeparator />
          <DropdownMenuItem>
            <ArchiveIcon />
            Archive
          </DropdownMenuItem>
        </div>
      </div>
    </DropdownMenu>
  )
}
